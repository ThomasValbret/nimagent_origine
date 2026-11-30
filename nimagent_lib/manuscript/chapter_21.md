## Chapitre 21 — Mémoire prospective : Intentions futures

### 16.1. ProspectiveIntention, ProspectiveTrigger, ProspectiveStatus

La mémoire prospective gère les **intentions futures** — «souviens-toi de faire X quand Y arrive» :

```nim
type
  ProspectiveTrigger* = enum
    TimeBased        # Déclenché à un moment précis (ex: "dans 30 minutes")
    EventBased       # Déclenché par un événement (ex: "quand un fichier est modifié")
    ConditionBased   # Déclenché par une condition (ex: "si utilisation CPU > 90%")
    LocationBased     # Déclenché par un lieu (ex: "quand je suis au bureau")
    IntervalBased    # Déclenché périodiquement (ex: "toutes les 5 minutes")

  ProspectiveStatus* = enum
    Pending     # En attente
    Triggered   # Déclenché, en attente d'exécution
    Completed   # Terminé
    Expired     # Expiré (délai dépassé)
    Cancelled   # Annulé

  ProspectiveIntention* = object
    id*: string
    description*: string
    trigger_type*: ProspectiveTrigger
    trigger_condition*: string
    trigger_time*: float          # Pour TimeBased/IntervalBased
    status*: ProspectiveStatus
    priority*: float              # 0.0–1.0
    created_at*: float
    expires_at*: float
    actions*: seq[string]         # Que faire quand déclenché
```

### 16.2. addTimeBasedIntention(), addEventBasedIntention()

```nim
let prospMem = newProspectiveMemory()

# Intention temporelle : "dans 30 minutes, sauvegarder"
prospMem.addTimeBasedIntention(
  description = "Sauvegarder la conversation",
  delayMinutes = 30.0,
  actions = @["saveToDisk(conversation.json)"]
)

# Intention événementielle : "quand un test échoue, alerter"
prospMem.addEventBasedIntention(
  description = "Alerter si un test échoue",
  eventPattern = "test_failure",
  actions = @["notifier(utilisateur)", "logger(erreur)"]
)

# Intention conditionnelle : "si conversation > 100 messages, compacter"
prospMem.addIntention(ProspectiveIntention(
  id: "auto_compact",
  description: "Compacter automatiquement si la conversation est longue",
  trigger_type: ConditionBased,
  trigger_condition: "message_count > 100",
  priority: 0.5,
  actions = @["compactContext()"]
))
```

### 16.3. checkAndTrigger(), evaluateCondition()

```nim
# Vérifier et déclencher les intentions prêtes
prospMem.checkAndTrigger()
# Parcourt toutes les intentions Pending, évalue leurs conditions,
# et passe à Triggered celles qui doivent l'être.

# Évaluer manuellement une condition
let shouldTrigger = prospMem.evaluateCondition("message_count > 100", currentContext)
```

### 16.4. getUrgentIntentions(), getPendingCount()

```nim
# Nombre d'intentions en attente
echo "Intentions en attente: ", prospMem.getPendingCount()

# Obtenir les intentions urgentes (haute priorité)
let urgent = prospMem.getUrgentIntentions(threshold = 0.8)
for intent in urgent:
  echo "⚠️ URGENT: ", intent.description, " (priorité: ", intent.priority, ")"

# Marquer comme terminée
prospMem.markCompleted("auto_compact")

# Annuler
prospMem.cancelIntention("intention_id")
```

### 16.5. Exemple : Agent avec rappels et déclencheurs

```nim
import nimagent

proc main() {.async.} =
  let prospMem = newProspectiveMemory()

  # Planifier des rappels pour une session de travail
  prospMem.addTimeBasedIntention(
    description = "Pause café ! Tu travailles depuis 25 minutes",
    delayMinutes = 25.0,
    actions = @["Suggérer une pause à l'utilisateur"],
    priority = 0.7
  )

  prospMem.addEventBasedIntention(
    description = "Code modifié — relancer les tests",
    eventPattern = "file_changed",
    actions = @["Exécuter nim test"],
    priority = 0.9
  )

  # Boucle principale de l'agent
  var cycle = 0
  while true:
    # ... exécuter la tâche courante ...

    # Vérifier les intentions
    prospMem.checkAndTrigger()

    # Traiter les intentions déclenchées
    let urgent = prospMem.getUrgentIntentions()
    for intent in urgent:
      if intent.status == Triggered:
        echo "🔔 RAPPEL: ", intent.description
        for action in intent.actions:
          echo "  → Action: ", action
        prospMem.markCompleted(intent.id)

    inc cycle
    if cycle > 100: break

  # Statistiques
  let stats = prospMem.getStats()
  echo "Intentions créées: ", stats["created"]
  echo "Intentions terminées: ", stats["completed"]
  echo "Intentions expirées: ", stats["expired"]

  # Contexte pour l'agent
  echo prospMem.toContextString()  # Résumé des intentions actives

  # Persistance
  prospMem.saveToDisk("prospective_memory.json")

waitFor main()
```

### 16.6. Améliorations proposées

1. **Intention composée** : Une intention qui se décompose en sous-intentions (ex: «déployer» = «compiler» + «tester» + «uploader»).
2. **Répétition avancée** : `addRecurringIntention()` pour des tâches périodiques complexes (cron-like).
3. **Négociation de priorité** : Quand deux intentions sont en conflit, un mécanisme de résolution (priorité + urgence + contexte).
4. **Apprentissage de patterns** : Détecter automatiquement les patterns temporels (l'utilisateur sauvegarde toujours à 18h) et créer des intentions proactives.
5. **Intentions collaboratives** : Dans un swarm, une intention peut être assignée à un autre agent.

---

---

## 🧠 Expert Corner — Deep Dive

### Implémentation interne du Chapitre 16

*Cette section est destinée aux contributeurs et utilisateurs avancés.*


---

*Voir aussi : Chapitre 20 (Procédurale), Chapitre 22 (Letta), Chapitre 23 (M6).*
