---
id: m16_spa
type: concept
last_updated: "2026-05-13"
---
# M16 — Semantic Pointer Architecture (SPA)

> Système d'encodage vectoriel holographique inspiré de Chris Eliasmith ("How to Build a Brain", 2013). Permet de représenter des structures symboliques dans des vecteurs continus de grande dimension.

## Principe
La Semantic Pointer Architecture encode des structures complexes (épisodes, règles, séquences) dans des vecteurs de grande dimension via trois opérations fondamentales:

1. **Superposition** (`+`) : `A + B` encode simultanément A et B
2. **Binding** (`⊛`, convolution circulaire) : `A ⊛ B` lie A et B (non commutatif, distributif)
3. **Déconvolution / Cleanup** (`involution` + dot product) : `involution(A) ⊛ (A ⊛ B) ≈ B` (association approximative)

## Opérations vectorielles
```nim
# Binding: convolution circulaire entre deux vecteurs 512D
circularConvolve(a, b) → seq[float]

# Involution: préparation au débinding
involution(v) → seq[float]

# Déconvolution: unbind A d'un binding A⊛B
unbind(binding, a) → seq[float]

# Superposition: somme pondérée
superpose(vectors, weights) → seq[float]

# Cleanup: trouve le symbole le plus proche
cleanup(query, symbolTable) → (symbolId: string, similarity: float)
```

## Encodage d'épisodes
```nim
encodeEpisode(
  who = "agent_Eve",
  what = "file_write",
  where = "/tmp",
  when = epochTime(),
  valence = 1.0   # positif = succès, négatif = échec
)
```

Produces a 512D vector: `S = who ⊛ V_who + what ⊛ V_what + where ⊛ V_where + when ⊛ V_when + valence ⊛ V_valence`

## Encodage des variables V1-V5
Les 5 variables d'état V1-V5 du harnais sont encodées collectivement en un vecteur sémantique unique, permettant de:
- Comparer deux états cognitifs (similarité cosinus)
- Prédire l'état suivant (via matrice de transition)
- Détecter des attracteurs dans l'espace vectoriel (états stables)

## Binding hiérarchique
```
rule = IF (condition) THEN (action) ELSE (alternative)

S_rule = IF ⊛ V_IF + condition ⊛ V_cond + THEN ⊛ V_THEN + action ⊛ V_act + ELSE ⊛ V_ELSE + alt ⊛ V_alt
```

## Intégration M6-M16
Les entrées épisodiques de M6, les concepts sémantiques de M6c, et les variables V1-V5 sont encodées dans M16. Lors de l'inférence, le harnais fait du "spreading activation" dans le graphe sémantique puis encode le résultat en SPA pour association structurelle.

⚠️ **Résultat ignoré**: dans `harness/integration.nim`, le résultat de `encodeEpisode` et `encodeStateVariables` est `discard`é. Les vecteurs SPA sont calculés mais pas stockés ni réinjectés dans le cycle ReAct. C'est un gaspillage computationnel.

## Théorie
La SPA est une alternative aux réseaux de neurones classiques pour la cognition symbolique. Au lieu d'apprendre des poids, on utilise des opérateis aléatoires (vecteurs unitaires aléatoires sont quasi-orthogonaux en grande dimension). Cela donne:
- **Robustesse**: tolérance au bruit (cleanup)
- **Compositionnalité**: structures arbitraires encodables
- **Biologiquement plausible**: l'hippocampe semble réaliser des opérations similaires (conjunctive coding)

*Concept page enrichie.*
