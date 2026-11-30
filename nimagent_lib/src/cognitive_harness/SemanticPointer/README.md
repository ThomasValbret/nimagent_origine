# Semantic Pointer Motor (Nim + Arraymancer)

Moteur attentionnel bayésien pour agents autonomes, inspiré par les architectures cognitives (Active Inference).

## Installation

Nécessite Nim 2.0+ et Arraymancer.
```bash
nimble install arraymancer
```

## Compilation

### Mode CPU (Standard)
Optimisé avec les bibliothèques mathématiques locales :
```bash
nim c -d:release src/attention_motor.nim
```

### Mode GPU (CUDA pour NVIDIA RTX 4090)
Pour exploiter la puissance de calcul de ta carte graphique :
```bash
nim c -d:release -d:cuda src/attention_motor.nim
```
*Note : nécessite l'installation du CUDA Toolkit.*

## Concept
Ce moteur gère un **Pointeur Sémantique** qui évolue selon deux modes :
1. **Mode Réflexe** : Capture instantanée de l'attention en cas de stimulus dépassant le seuil de similitude.
2. **Mode Cortical** : Évolution lente via une couche neuronale (activation Sigmoid) pour une attention persistante et stable.
