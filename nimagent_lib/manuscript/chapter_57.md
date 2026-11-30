# Chapter 57 – Invariants de sécurité : Veto adaptatif

## 🎓 Guide du débutant

**SafetyInvariant** est le garde-fou du harness. Avant chaque action, il vérifie que l'agent est en état de fonctionner sainement.

### 57.1. Trois niveaux de sécurité

| Niveau | Comportement | Usage |
|---|---|---|
| `slPermissive` | Passe tout sauf actions marquées "dangerous" | Développement rapide |
| `slStandard` | Bloque si fatigue > 95% ou stress > 90% | Production normale |
| `slParanoid` | Bloque si fatigue > 80%, menace, ou précision < 30% | Production critique |

### 57.2. Comment ça marche ?

```nim
import nimagent/harness/safety_invariants

var safety = initSafetyInvariant(level = slStandard)
let action = Action(...)  # Action proposée par M3

let (isSafe, reason) = safety.validateAction(action, stateVars)
if not isSafe:
  echo "VETO : ", reason
  echo "Taux de veto : ", safety.total_vetoes, " / ", safety.total_checks
```

Si `isSafe == false`, l'action est **refusée** et l'agent doit choisir une autre politique.

### 57.3. Audit

Tout veto est enregistré dans l'historique :

```nim
for veto in safety.veto_history:
  echo veto.timestamp, " : ", veto.reason
```

---

## 🔧 Guide du développeur

### Veto rapide inline

```nim
if checkVeto(stateVars, action):
  echo "Veto rapide déclenché"
```

`checkVeto` est une fonction statique (pas d'objet `SafetyInvariant`) qui vérifie uniquement le seuil critique double :
- Stress > 0.95 ET précision < 0.3

### Récupérer les statistiques

```nim
let stats = safety.getAuditStats()
echo stats["veto_rate"]       # Pourcentage de veto
```

### Configurer les seuils

```nim
safety.max_fatigue = 0.9   # Baisser le seuil de fatigue
safety.max_stress = 0.85   # Baisser le seuil de stress
```

---

## 🔬 Expert Corner

### Implémentation interne (`src/harness/safety_invariants.nim`)

#### Types principaux (lignes 12–45)

```nim
type
  SafetyLevel* = enum
    slPermissive   ## Tout passe sauf "dangerous"
    slStandard     ## Vérifie fatigue, stress, budgets
    slParanoid     ## Bloque au moindre doute

  VetoRecord* = object
    timestamp*: float
    reason*: string
    policy_type*: PolicyType
    safety_level*: SafetyLevel

  SafetyInvariant* = object
    level*: SafetyLevel
    enabled*: bool
    total_checks*: int
    total_vetoes*: int
    veto_history*: seq[VetoRecord]
    max_fatigue*: float      # Seuil par défaut : 0.95
    max_stress*: float       # Seuil par défaut : 0.9
    max_consecutive_acts*: int
```

**Pourquoi un historique de 200 entrées ?** Au-delà de 200 vetos, les plus anciens sont supprimés (`delete(0)`). Cela évite la fuite mémoire tout en conservant un historique récent pour l'audit.

#### Veto (`veto`, ligne 51)

```nim
proc veto(si: var SafetyInvariant, reason: string,
          ptype: PolicyType): (bool, string) =
  si.total_vetoes += 1
  si.veto_history.add(VetoRecord(
    timestamp: epochTime(),
    reason: reason,
    policy_type: ptype,
    safety_level: si.level
  ))
  if si.veto_history.len > 200:
    si.veto_history.delete(0)
  return (false, reason)
```

**FIFO circulaire** : Les anciens vetos sont poussés hors du buffer. C'est un compromis entre mémoire et auditabilité.

#### Validation (`validateAction`, ligne 66)

```nim
proc validateAction*(si: var SafetyInvariant, action: Action,
                     vars: StateVariables): (bool, string) =
  si.total_checks += 1
  if not si.enabled: return (true, "")

  if action.parameters.hasKey("dangerous"):
    if action.parameters["dangerous"].getBool:
      return si.veto("Action marquée dangereuse", action.policy_type)

  case si.level:
  of slPermissive:
    return (true, "")
  of slStandard:
    if vars.v3_fatigue_level > si.max_fatigue:
      return si.veto("Fatigue critique: " & $vars.v3_fatigue_level,
          action.policy_type)
    if vars.v4_stress_level > si.max_stress:
      return si.veto("Stress critique: " & $vars.v4_stress_level,
          action.policy_type)
    return (true, "")
  of slParanoid:
    if vars.v3_fatigue_level > si.max_fatigue * 0.8:
      return si.veto("Fatigue élevée (paranoid)", action.policy_type)
    if vars.v4_threat_imminent:
      return si.veto("Menace imminente", action.policy_type)
    if vars.v1_precision < 0.3:
      return si.veto("Précision insuffisante", action.policy_type)
    return (true, "")
```

**Cascade de sévérité** :
- `slPermissive` : Le plus laxiste — seulement les actions explicites `dangerous: true` sont bloquées.
- `slStandard` : Seuils de fatigue/stress configurables.
- `slParanoid` : Seuils plus bas (fatigue > 0.8 au lieu de 0.95), et vérifie la menace V4 ainsi que la précision V1.

**Pourquoi vérifier `dangerous` en premier ?** C'est un marqueur explicite mis par l'outil lui-même (ex: un outil de suppression de fichiers). Même en mode permissif, on bloque les actions marquées dangereuses.

#### Veto rapide (`checkVeto`, ligne 103)

```nim
proc checkVeto*(vars: StateVariables, action: Action): bool =
  if vars.v4_stress_level > 0.95 and vars.v1_precision < 0.3:
    return true
  return false
```

Ce veto double est un "circuit breaker" cognitif : quand l'agent est à la fois très stressé et très peu précis, il est probablement en train de faire une erreur grave. Ce veto est statique (pas d'état) pour minimiser la latence.

#### Statistiques (`getAuditStats`, ligne 111)

```nim
proc getAuditStats*(si: SafetyInvariant): JsonNode =
  let vetoRate = if si.total_checks > 0:
    si.total_vetoes.float / si.total_checks.float else: 0.0
  %*{
    "enabled": si.enabled,
    "level": $si.level,
    "total_checks": si.total_checks,
    "total_vetoes": si.total_vetoes,
    "veto_rate": vetoRate,
    "recent_vetoes": si.veto_history.len
  }
```

**Métrique `veto_rate`** : Si le taux dépasse 20%, c'est un signal que l'agent est dans un environnement trop hostile ou que les seuils sont mal calibrés.

### Idées d'amélioration (non implémentées)

1. **Apprentissage des seuils** : Utiliser M5 pour apprendre dynamiquement le seuil optimal de fatigue pour chaque tâche (ex: un tâche complexe nécessite moins de fatigue qu'une tâche simple).
2. **Veto collaboratif** : Si plusieurs agents swarm votent pour bloquer une action, le veto est renforcé (démocratie de swarm).
3. **Veto avec alternatives** : Au lieu de juste dire "non", suggérer une politique alternative moins risquée (ex: "Action bloquée — essayer la politique SAFE_GROUND au lieu de EXPLORE").
4. **Audit externe** : Envoyer le taux de veto à un serveur d'audit (M14, Ch. 49) pour détecter les environnements hostiles à l'échelle de l'infrastructure.
5. **Veto temporel** : Bloquer une action si elle est la N-ième consécutive (`max_consecutive_acts`) — empêche les boucles infinies d'appels d'outils.

---

*Voir aussi : Chapitre 36 (Harness), Chapitre 45 (Action Validation), Chapitre 51 (M4/M5).*
---

*Voir aussi : Chapitre 36 (Harness), Chapitre 45 (Validation), Chapitre 51 (M4/M5).*
