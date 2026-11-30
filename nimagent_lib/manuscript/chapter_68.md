# Chapter 68 – Feuille de route et directions futures

## 🎓 Guide du débutant

Ce chapitre synthétise les **idées d'amélioration** mentionnées dans les 67 chapitres précédents et propose une feuille de route pour le développement futur de nimagent.

---

## Axes stratégiques

### 1. Apprentissage automatique

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Backpropagation dans M16 | Ch. 37 | Haute | Élevée |
| Entraînement HRR sur corpus | Ch. 37 | Haute | Élevée |
| Meta-learning du learning rate (M5) | Ch. 39, 51 | Moyenne | Moyenne |
| Curriculum learning (M5) | Ch. 51 | Moyenne | Moyenne |
| Replay buffer DQN (M5) | Ch. 51 | Moyenne | Moyenne |
| Double-learning Q-learning | Ch. 51 | Basse | Moyenne |
| Habituation M4 | Ch. 51 | Basse | Faible |
| Adaptive timeout (résilience) | Ch. 44 | Moyenne | Faible |
| Apprentissage des seuils safety | Ch. 57 | Moyenne | Moyenne |

**Pilote** : M5 et M16 sont les modules les plus matures pour l'apprentissage. M5 utilise déjà TD-learning ; l'ajout de backpropagation dans M16 transformerait les Semantic Pointers en un véritable modèle neuronal.

---

### 2. Swarm autonome

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Auto-topologie (small-world) | Ch. 32, 40 | Haute | Élevée |
| Heartbeat et détection de panne | Ch. 52 | Haute | Moyenne |
| PBFT consensus | Ch. 50 | Moyenne | Élevée |
| Réputation pondérée | Ch. 50 | Moyenne | Moyenne |
| Économie de tokens | Ch. 40, 50 | Basse | Moyenne |
| Swarm immunologique | Ch. 40 | Basse | Élevée |
| Évolution de swarm | Ch. 40 | Basse | Élevée |
| Fédération cross-organisation | Ch. 40 | Basse | Élevée |
| Multi-destination M14 | Ch. 49 | Basse | Faible |

**Pilote** : L'auto-topologie et le heartbeat sont les fondations d'un swarm robuste. Sans eux, le swarm reste un prototype.

---

### 3. Multi-modal et perception

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Vision (images) via providers | Ch. 13, 54 | Haute | Moyenne |
| Audio (speech-to-text) | Ch. 54 | Moyenne | Élevée |
| Capteurs physiques (IoT) | Ch. 39 | Basse | Élevée |
| Embodied active inference | Ch. 39 | Basse | Élevée |

**Pilote** : Les providers OpenAI et Gemini supportent déjà la vision. Il suffit d'étendre le type `Message` pour inclure des images (base64) et de modifier les providers pour les encoder.

---

### 4. Sécurité et cryptographie

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| HSM integration (Kyber) | Ch. 48, 53 | Moyenne | Élevée |
| Zero-knowledge proofs | Ch. 48 | Basse | Très élevée |
| QKD physique | Ch. 48 | Basse | Très élevée |
| Blockchain anchoring | Ch. 48 | Basse | Élevée |
| Side-channel resistance | Ch. 53 | Basse | Très élevée |
| TLS pour swarm TCP | Ch. 52 | Haute | Moyenne |
| Hardware AES-NI | Ch. 53 | Moyenne | Faible |
| Veto collaboratif (swarm) | Ch. 57 | Basse | Moyenne |

**Pilote** : Le TLS pour le swarm TCP est critique pour la sécurité en production. C'est un ajout relativement simple (OpenSSL via `asyncnet`).

---

### 5. Performance et scaling

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Streaming unifié | Ch. 54, 55 | Haute | Moyenne |
| Batching de requêtes | Ch. 54 | Moyenne | Moyenne |
| Connection pooling | Ch. 55 | Moyenne | Moyenne |
| Cache de réponse (local) | Ch. 54 | Moyenne | Faible |
| Compression protobuf | Ch. 46, 49 | Basse | Moyenne |
| WASM compilation | Ch. 66 | Basse | Élevée |
| Modèles quantifiés | Ch. 66 | Basse | Moyenne |
| Metrics compat layer | Ch. 58 | Basse | Faible |

**Pilote** : Le streaming est la fonctionnalité la plus demandée. Les LLM modernes supportent le streaming ; nimagent doit l'implémenter via `AsyncIterator`.

---

### 6. Observabilité

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Graphiques temporels dashboard | Ch. 56 | Moyenne | Moyenne |
| Alertes colorées dashboard | Ch. 56 | Basse | Faible |
| Export CSV historique | Ch. 56 | Basse | Faible |
| Stream processing M14 | Ch. 49 | Basse | Élevée |
| Machine learning sur M14 | Ch. 49 | Basse | Élevée |
| Store-and-forward M9 | Ch. 46 | Basse | Moyenne |
| Multi-destination M14 | Ch. 49 | Basse | Faible |

**Pilote** : Les graphiques temporels du dashboard sont visuellement impactants et relativement simples à implémenter (SVG côté client + endpoint `/api/history`).

---

### 7. Ergonomie développeur

| Idée | Source | Priorité | Complexité |
|---|---|---|---|
| Streaming unifié | Ch. 54 | Haute | Moyenne |
| AsyncToolRegistration | Ch. 24 | Basse | Moyenne |
| MCP (Memory Control Protocol) | Ch. 22 | Basse | Élevée |
| Middleware HTTP | Ch. 55 | Basse | Moyenne |
| File compat abstrait | Ch. 58 | Basse | Moyenne |

**Pilote** : Le streaming unifié apparaît dans plusieurs axes — c'est le consensus émergent.

---

## Feuille de route proposée

### Phase 1 — Fondations (3 mois)
- [ ] Streaming unifié pour tous les providers
- [ ] Heartbeat et détection de panne swarm
- [ ] TLS pour les connexions swarm TCP
- [ ] Graphiques temporels dashboard

### Phase 2 — Cognition (6 mois)
- [ ] Backpropagation dans M16 (Semantic Pointers)
- [ ] Auto-topologie small-world swarm
- [ ] Vision multi-modale (images via providers)
- [ ] HSM integration pour Kyber

### Phase 3 — Maturation (12 mois)
- [ ] Entraînement HRR sur corpus
- [ ] PBFT consensus swarm
- [ ] QKD / ZKP exploration
- [ ] WASM compilation edge

---

## Comment contribuer

Les idées marquées "Basse" priorité sont des **contributions ouvertes** idéales pour les nouveaux contributeurs. Celles marquées "Haute" priorité sont pilotées par les mainteneurs.

Pour proposer une fonctionnalité :
1. Ouvrez une issue décrivant l'idée
2. Référencez le chapitre correspondant de ce manuel
3. Discutez de l'approche avec les mainteneurs
4. Soumettez une pull request

---

*Ce chapitre synthétise les 68 chapitres précédents en une feuille de route actionnable. Chaque idée est tracée jusqu'à son chapitre d'origine pour le contexte technique.*

---

*Voir aussi : Chapitre 59 (Index des modules), Chapitre 64 (Vue architecturale), Chapitre 67 (Guide de test).*