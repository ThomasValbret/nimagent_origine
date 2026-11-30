# Chapter 60 – Glossaire technique

## 🎓 Guide du débutant

Ce glossaire définit les termes techniques utilisés dans les 59 chapitres du manuel. Si vous rencontrez un mot que vous ne comprenez pas, cherchez-le ici.

---

### A

**Action** — Dans le contexte du harness, une action est une décision concrète prise par l'agent (appeler un outil, répondre à l'utilisateur, etc.). Voir chapitre 36.

**Agent** — Programme autonome qui perçoit son environnement, prend des décisions et agit. Dans nimagent, un agent = un cycle ReAct + mémoire + outils. Voir chapitre 10.

**AgentConfig** — Objet de configuration contenant la clé API, le modèle, le fournisseur, et les paramètres de l'agent. Voir chapitre 9.

**AgentId** — Identifiant unique d'un agent dans un swarm. Type `distinct string` en Nim. Voir chapitre 50.

**AppError** — Type d'erreur unifié utilisé dans nimagent pour remplacer les exceptions génériques. Contient un `ErrorKind`, un message, et des métadonnées. Voir chapitre 34.

**ARC** — Automatic Reference Counting. Mode de gestion mémoire de Nim qui compte les références aux objets et les libère automatiquement. Alternative au garbage collector classique. Voir chapitre 1.

**Async/await** — Paradigme de programmation asynchrone où une fonction marquée `async` peut être interrompue à un point `await` pour laisser d'autres tâches s'exécuter. Voir chapitre 5.

**AsyncSocket** — Socket réseau asynchrone (non-bloquant) qui permet de faire du networking sans bloquer le thread principal. Voir chapitre 52.

**Attention** — Dans le contexte de la mémoire de travail (chapitre 19), la capacité à se concentrer sur un sous-ensemble d'informations pertinentes. Miller : 7±2 objets.

---

### B

**Backpropagation** — Algorithme d'apprentissage qui calcule le gradient de l'erreur par rapport aux poids d'un réseau de neurones, en propagant l'erreur depuis la sortie vers l'entrée. Voir chapitre 37.

**Base64** — Encodage binaire en texte utilisant 64 caractères ASCII. Permet de transmettre des données binaires (comme des clés) via des canaux texte. Voir chapitre 48.

**Biais** — Dans un réseau de neurones, valeur ajoutée à la somme pondérée des entrées. Le biais décale la fonction d'activation. Voir chapitre 37.

**Big-endian** — Convention d'encodage où l'octet le plus significatif est stocké en premier. Utilisé dans les protocoles réseau. Voir chapitre 46.

**Binding** — En HRR (Holistic Recording Representation), opération qui combine deux vecteurs en un nouveau vecteur liant les deux concepts. Voir chapitre 37.

**Buffer circulaire** — Structure de données où les éléments les plus anciens sont écrasés quand le buffer est plein. Utilisé en M14 pour stocker les packets télémétrie. Voir chapitre 49.

**Byzantine Fault Tolerance (BFT)** — Propriété d'un système distribué qui continue à fonctionner même si certains nœuds sont malveillants. Voir chapitre 50.

---

### C

**Callback** — Fonction passée en argument à une autre fonction, qui sera appelée à un moment ultérieur. Ex: `on_stop` dans M4. Voir chapitre 51.

**CatchableError** — Type d'erreur en Nim qui peut être attrapée avec `try/except`. Distinct de `Defect` (erreur de programmation non récupérable). Voir chapitre 5.

**Chronos** — Bibliothèque async Nim alternative à `asyncdispatch`. Utilise un modèle sans garbage collector, plus prévisible. Voir chapitre 55.

**Circular convolution** — Opération mathématique qui combine deux vecteurs dans l'espace de Fourier. Utilisée dans les HRR pour le binding. Voir chapitre 37.

**Circuit breaker** — Pattern de résilience qui coupe temporairement les appels à un service défaillant pour éviter de l'overloader. Voir chapitre 44.

**Cleanup** — En HRR, opération qui récupère le vecteur original à partir d'un vecteur bruité. Voir chapitre 37.

**Closure** — Fonction qui capture son environnement lexical. En Nim, marquée `{.closure.}`. Voir chapitre 51.

**Cognitive Cycle** — Cycle M1→M7 du harness : percevoir, router, encoder, stopper, apprendre, mémoire, méta-contrôle. Voir chapitre 36.

**Consensus** — Accord entre plusieurs agents sur une décision commune. En M8, atteint par vote majoritaire à 66%. Voir chapitre 50.

**Context window** — Nombre maximum de tokens qu'un LLM peut traiter en une seule requête. Ex: 4096 pour GPT-3.5, 128K pour GPT-4o. Voir chapitre 15.

**Cosine similarity** — Mesure de similarité entre deux vecteurs. `cos(θ) = (A·B) / (||A|| × ||B||)`. Utilisée en RAG. Voir chapitre 16.

**CRDT** — Conflict-free Replicated Data Type. Structure de données répliquée sans conflit. Non implémentée dans nimagent. Voir chapitre 40.

**CSC** — Consumer Software Customization. Code régional du firmware Samsung (ex: DBT = Allemagne, XEU = UK). Détermine les fonctionnalités disponibles. Voir contexte externe.

---

### D

**Dashboard** — Interface web de monitoring affichant l'état d'un agent en temps réel. Voir chapitre 38 et 56.

**Decay** — Décroissance de la mémoire de travail au fil du temps. Modèle d'Ebbinghaus : rétention = 100% × e^(-t/τ). Voir chapitre 19.

**Defer** — En Nim, `defer` garantit qu'une instruction est exécutée à la fin du bloc courant, même si une exception est levée. Voir chapitre 54.

**Deduplication** — Élimination des requêtes redondantes. Le module `resilience` déduplique les appels HTTP identiques en cours. Voir chapitre 44.

**Distinct type** — Type Nim qui hérite d'un type existant mais est incompatible à la compilation. Ex: `AgentId = distinct string`. Voir chapitre 50.

**Divergence KL** — `D_KL(P||Q) = Σ P(x) log(P(x)/Q(x))`. Mesure de la différence entre deux distributions de probabilité. Utilisée dans l'inférence active. Voir chapitre 39.

**Download Mode** — Mode Samsung (ODIN) pour flasher le firmware. Écran bleu avec avertissement. S'active avec Vol+Vol-+USB. Voir contexte externe.

**Dropout** — Technique de régularisation en deep learning où des neurones sont aléatoirement désactivés pendant l'entraînement. Voir chapitre 37.

**Dual-process theory** — Théorie cognitive distinguant le système 1 (rapide, intuitif) et le système 2 (lent, analytique). Voir chapitre 39.

---

### E

**Echo State Network (ESN)** — Type de réseau récurrent où seuls les poids de sortie sont entraînés. Utilisé en M2. Voir chapitre 39.

**Embedding** — Représentation vectorielle d'un texte dans un espace sémantique. Deux textes similaires ont des embeddings proches. Voir chapitre 16.

**Encapsulation** — En cryptographie post-quantique (Kyber), génération d'un secret partagé chiffré avec la clé publique du destinataire. Voir chapitre 53.

**Episodic memory** — Mémoire des événements vécus ("où, quand, quoi"). Voir chapitre 17.

**Epoch time** — Nombre de secondes écoulées depuis le 1er janvier 1970. Utilisé pour les timestamps. Voir chapitre 16.

**ErrorKind** — Enumération des types d'erreurs dans nimagent : `ekTimeout`, `ekNetwork`, `ekProvider`, etc. Voir chapitre 34.

**ESN** — Voir Echo State Network.

**EventBus** — Système de publication/abonnement asynchrone pour la communication inter-agents. Voir chapitre 28.

**Expert Corner** — Section avancée à la fin de chaque chapitre, contenant le code source réel et le design rationale. Voir chapitre 0.

---

### F

**Fast Fourier Transform (FFT)** — Algorithme efficace (O(n log n)) pour calculer la transformée de Fourier discrète. Voir chapitre 37.

**Feature vector** — Vecteur numérique représentant les caractéristiques d'une observation. Utilisé en M1 pour le routing. Voir chapitre 39.

**FIFO** — First In First Out. Structure où le premier élément entré est le premier sorti. Le buffer circulaire de M14 est FIFO. Voir chapitre 49.

**Forward secrecy** — Propriété cryptographique où la compromission d'une clé ne compromet pas les communications passées. Voir chapitre 53.

**Free energy** — Dans l'inférence active, quantité que l'agent minimise pour aligner ses croyances sur la réalité. F = E[log q(s) - log p(o,s)]. Voir chapitre 39.

**Function calling** — Capacité d'un LLM à générer des appels de fonctions structurés (nom + arguments JSON) au lieu de réponses texte libres. Voir chapitre 24.

**Future** — Type Nim représentant une valeur qui sera disponible plus tard (résultat d'une opération async). Voir chapitre 5.

---

### G

**Gain** — Dans M1, facteur multiplicatif qui modulerait la transmission d'un signal. Voir chapitre 39.

**Garbage Collector (GC)** — Système qui libère automatiquement la mémoire non utilisée. Nim permet de choisir entre GC classique, ARC, ou ORC. Voir chapitre 1.

**Gossip protocol** — Protocole de communication décentralisé où chaque nœud propage l'information à quelques voisins. Voir chapitre 31.

---

### H

**Harness** — Architecture cognitive artificielle M1–M17 qui contrôle le cycle de décision de l'agent. Voir chapitre 36.

**Heartbeat** — Message périodique (toutes les 5 secondes en M9) pour vérifier qu'un agent est encore en vie. Voir chapitre 46.

**Hierarchical Temporal Memory (HTM)** — Théorie de l'intelligence de Numenta basée sur le cortex. Voir chapitre 37.

**HRR** — Holistic Recording Representation. Modèle de mémoire vectorielle où les concepts sont des vecteurs et les relations sont des opérations vectorielles. Voir chapitre 37.

**HTTP compat** — Couche d'abstraction qui masque la différence entre Chronos et asyncdispatch pour les requêtes HTTP. Voir chapitre 55.

---

### I

**Idempotence** — Propriété d'une opération qui peut être appliquée plusieurs fois sans changer le résultat. Ex: `saveToDisk` en mode écrasement. Voir chapitre 16.

**Inference active** — Théorie du cerveau de Karl Friston : l'agent minimise l'énergie libre pour aligner ses croyances sur le monde. Voir chapitre 39.

**Involution** — En HRR, opération qui "délie" deux vecteurs liés. L'involution est son propre inverse. Voir chapitre 37.

---

### J

**Jitter** — Variation aléatoire ajoutée à un délai pour éviter la synchronisation de clients. Utilisé dans le retry exponentiel. Voir chapitre 44.

**JsonNode** — Type Nim représentant un nœud JSON (objet, tableau, string, number, bool, null). Voir chapitre 5.

**JSON Schema** — Spécification formelle de la structure d'un document JSON. Utilisé pour valider les arguments d'outils. Voir chapitre 43.

---

### K

**KEM** — Key Encapsulation Mechanism. Méthode post-quantique pour échanger une clé secrète. Kyber est un KEM. Voir chapitre 53.

**KNN** — K-Nearest Neighbors. Algorithme de classification qui trouve les k voisins les plus proches d'un point dans l'espace vectoriel. Voir chapitre 16.

**Knox** — Plateforme de sécurité Samsung. Le déverrouillage du bootloader déclenche le bit Knox (perte de garantie). Voir contexte externe.

**Kyber** — Algorithme post-quantique standardisé par le NIST pour l'échange de clés. Basé sur les réseaux euclidiens. Voir chapitre 53.

---

### L

**LSTM** — Long Short-Term Memory. Type de RNN avec des portes (forget, input, output) qui contrôlent le flux d'information. Utilisé en M17. Voir chapitre 47.

**Latent state** — État interne caché d'un modèle (M2) qui encode l'histoire des observations passées. Voir chapitre 39.

**Learning rate (α)** — Vitesse d'apprentissage en reinforcement learning. α = 0.1 signifie 10% de l'erreur est intégrée. Voir chapitre 51.

**llmTool** — Macro Nim qui génère automatiquement le schéma JSON d'un outil à partir de sa signature Nim. Voir chapitre 25.

---

### M

**M1–M17** — Modules du harness : M1 (Router), M2 (State), M3 (Gate), M4 (Stop), M5 (Learning), M6 (Memory), M7 (Meta), M8 (Swarm), M9 (Telemetry), M14 (Telemetry), M16 (Semantic Pointers), M17 (World State). Voir chapitre 36.

**Macro** — En Nim, code qui s'exécute à la compilation pour générer du code. `llmTool` est une macro. Voir chapitre 4.

**Message** — Objet fondamental de nimagent : `role` (System/User/Assistant/Tool), `content` (texte), et métadonnées. Voir chapitre 8.

**MessagePack** — Format de sérialisation binaire compact (comme JSON mais binaire). Non utilisé actuellement dans nimagent. Voir chapitre 40.

**Meta-control** — M7 : module qui décide quel mode cognitif adopter (explorer, exploiter, etc.). Voir chapitre 36.

**Miller's law** — Loi de Miller : la mémoire de travail humaine contient 7±2 objets. Voir chapitre 19.

---

### N

**Nim** — Langage de programmation compilé, typé statiquement, avec syntaxe Python-like et macros puissantes. Voir chapitres 1–5.

**NimAgent** — Bibliothèque Nim pour construire des agents LLM avec mémoire, outils, et swarm. Voir chapitre 6.

**Nonce** — Nombre utilisé une seule fois (Number used once). En AES-GCM, un nonce de 96 bits garantit l'unicité du chiffrement. Voir chapitre 53.

---

### O

**OEM Unlock** — Option dans les paramètres développeur qui permet de déverrouiller le bootloader. Voir contexte externe.

**Observation** — Entrée perçue par l'agent (texte, donnée sensorielle, résultat d'outil). Voir chapitre 36.

**ODIN** — Outil officiel Samsung pour flasher le firmware. Mode Download = écran bleu. Voir contexte externe.

**One UI** — Interface utilisateur Samsung basée sur Android. One UI 6 = Android 14. Voir contexte externe.

**OpenAI-compatible** — API qui suit le format de requête/réponse d'OpenAI. LM Studio et llama.cpp sont compatibles. Voir chapitre 54.

**ORC** — Oblivious Reference Counting. Mode GC Nim qui combine ARC avec un cycle collector. Voir chapitre 1.

---

### P

**Paranoid mode** — Niveau de sécurité `slParanoid` qui bloque les actions au moindre doute. Voir chapitre 57.

**Pattern** — Solution réutilisable à un problème récurrent. Les patterns d'essaim (pipeline, étoile, gossip) sont des patterns architecturaux. Voir chapitre 32.

**PE** — Prediction Error. Différence entre la prédiction et la réalité. M5 apprend de PE. Voir chapitre 51.

**Policy** — Stratégie de comportement (ex: "explorer", "exploiter", "sécuriser"). M3 choisit la politique à suivre. Voir chapitre 39.

**Post-quantique** — Cryptographie résistante aux attaques par ordinateur quantique. Kyber et Dilithium sont post-quantiques. Voir chapitre 53.

**Precision (V1)** — Variable cognitive du harness : confiance de l'agent dans ses perceptions. 0.0 = aveugle, 1.0 = parfait. Voir chapitre 36.

**Procedural memory** — Mémoire des savoir-faire et compétences (conduire, cuisiner). Voir chapitre 20.

**Prognostic coding** — Dans l'inférence active, génération de prédictions sur les conséquences sensorielles des actions. Voir chapitre 39.

**Prompt** — Texte donné au LLM pour générer une réponse. Le "system prompt" définit le rôle de l'agent. Voir chapitre 10.

---

### Q

**Q-learning** — Algorithme de reinforcement learning qui apprend la valeur Q(s,a) de chaque action dans chaque état. Voir chapitre 51.

**Quantum-safe** — Synonyme de post-quantique. Voir chapitre 53.

---

### R

**RAG** — Retrieval-Augmented Generation. Technique qui enrichit le prompt du LLM avec des documents pertinents récupérés d'une base vectorielle. Voir chapitre 16.

**ReAct** — Reason + Act. Pattern agent : l'agent raisonne (pense) puis agit (appelle un outil). Voir chapitre 10.

**Ref object** — En Nim, type référencé (pointeur) qui est alloué sur le tas. `Agent = ref object`. Voir chapitre 3.

**Rehearsal** — Technique de mémorisation qui consiste à répéter mentalement l'information pour la maintenir en mémoire de travail. Voir chapitre 19.

**Reinforcement learning (RL)** — Apprentissage par essai-erreur avec récompenses/pénalités. M5 utilise RL. Voir chapitre 51.

**Retry** — Nouvelle tentative après un échec. Le module `resilience` implémente le retry exponentiel. Voir chapitre 44.

**RNN** — Recurrent Neural Network. Réseau de neurones avec boucle de rétroaction (état caché). Utilisé en M17. Voir chapitre 47.

**Routing** — En M1, décision de quel module traiter l'observation en fonction de la précision. Voir chapitre 39.

---

### S

**Safety invariant** — Condition qui doit être vraie avant chaque action. Si fausse, l'action est bloquée (veto). Voir chapitre 57.

**Semantic memory** — Mémoire des concepts et faits généraux ("Paris est la capitale de la France"). Voir chapitre 18.

**Semantic pointer** — Vecteur dans un espace de grande dimension qui représente un concept. Utilisé en M16. Voir chapitre 37.

**Shim** — Couche de compatibilité minimale qui redirige vers un autre module. `utils/error_handling.nim` est un shim vers `runtime/errors.nim`. Voir chapitre 58.

**Sliding window** — Technique de gestion de la mémoire conversationnelle qui ne garde que les N messages les plus récents. Voir chapitre 15.

**Small-world network** — Réseau où la distance moyenne entre deux nœuds est faible malgré un faible degré de connexion. Voir chapitre 40.

**Softmax** — Fonction qui convertit un vecteur de scores en probabilités : `softmax(x_i) = e^{x_i} / Σ e^{x_j}`. Voir chapitre 39.

**Spectral radius** — Plus grande valeur propre (en module) d'une matrice. En ESN, doit être < 1 pour la stabilité. Voir chapitre 39.

**Spread activation** — Technique de recherche sémantique où l'activation se propage dans un graphe de concepts. Voir chapitre 18.

**StateVariables** — Objet contenant V1–V5 : précision, éveil, fatigue, menace, urgence. Voir chapitre 36.

**Superposition** — En HRR, addition de deux vecteurs pour représenter un concept composite. Voir chapitre 37.

**Swarm** — Ensemble d'agents autonomes qui collaborent via un bus d'événements. Voir chapitre 28.

---

### T

**Tanh** — Fonction d'activation hyperbolique : `tanh(x) = (e^x - e^{-x}) / (e^x + e^{-x})`. Écrase les valeurs entre -1 et 1. Voir chapitre 47.

**TD error** — Temporal Difference error : `δ = r + γV(s') - V(s)`. Utilisé par M5. Voir chapitre 51.

**Telemetry** — Collecte automatique de données de santé et de performance d'un agent. M9 et M14. Voir chapitres 46 et 49.

**Template** — En Nim, macro légère qui substitue du code à la compilation. Moins puissant qu'une macro mais plus rapide. Voir chapitre 4.

**Threshold** — Seuil de décision. En M3, une politique gagne si sa valeur dépasse le seuil. Voir chapitre 39.

**Time-to-live (TTL)** — Durée de vie d'un message. En M8, le TTL limite le nombre de hops (sauts) d'un message. Voir chapitre 50.

**Token** — Unité de texte pour un LLM (mot, sous-mot, ou caractère). 100 tokens ≈ 75 mots en anglais. Voir chapitre 15.

**ToolCall** — Objet représentant un appel d'outil : nom + arguments JSON. Voir chapitre 8.

**ToolRegistry** — Registre central qui stocke tous les outils disponibles et leurs schémas JSON. Voir chapitre 24.

**Topology** — Structure de connexion d'un réseau d'agents : étoile, maille, pipeline, etc. Voir chapitre 32.

**Trace** — Journal d'événements structurés de l'agent. Voir chapitre 34.

**Transformers** — Architecture de réseau de neurones utilisée par les LLM modernes. Basée sur l'attention multi-tête. Voir chapitre 37.

**Trust score** — Niveau de confiance entre deux agents dans un swarm. 0.5 = neutre. Voir chapitre 50.

---

### U

**UDP** — User Datagram Protocol. Protocole réseau rapide mais non fiable. Utilisé par M14. Voir chapitre 49.

**Unbinding** — En HRR, récupération d'un concept lié à partir d'un vecteur composé. Voir chapitre 37.

**Urgency (V5)** — Variable cognitive du harness : pression temporelle. Élevée = décision rapide, risque d'erreur. Voir chapitre 36.

---

### V

**V1–V5** — Variables cognitives du harness : V1 (Précision), V2 (Éveil/Arousal), V3 (Fatigue), V4 (Menace/Stress), V5 (Urgence). Voir chapitre 36.

**Valence** — Caractère positif/négatif d'une émotion ou récompense. `valPositive`, `valNegative`, `valNeutral`. Voir chapitre 51.

**Vector store** — Base de données de vecteurs pour la recherche sémantique. Voir chapitre 16.

**Veto** — Refus d'une action par le module de sécurité. Voir chapitre 57.

---

### W

**Winner-take-all** — Type de compétition où le candidat avec la valeur la plus haute gagne tout. Utilisé en M3. Voir chapitre 39.

**Working memory** — Mémoire de travail : stockage temporaire à court terme (7±2 items). Voir chapitre 19.

**World state** — Représentation interne de l'agent sur l'état du monde (entités, relations, prédiction). M17. Voir chapitre 47.

---

### X-Y-Z

**Zero-knowledge proof** — Preuve mathématique qu'une affirmation est vraie sans révéler la donnée sous-jacente. Idée future pour le crypto cognitif. Voir chapitre 48.

**Zero-trust** — Principe de sécurité où aucun agent n'est implicitement de confiance. Chaque message est vérifié. Voir chapitre 40.

---

*Ce glossaire est un point de départ. Pour approfondir chaque terme, consultez le chapitre référencé.*

---

*Voir aussi : Chapitre 0 (Table des matières), Chapitre 59 (Index des modules source).*