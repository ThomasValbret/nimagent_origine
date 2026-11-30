# Modèles Ollama Cloud — Recommandations pour NimAgent

Le SDK `nimagent_lib` supporte pleinement l'API Ollama, ce qui signifie qu'il est 100% compatible avec le service **Ollama Cloud** de manière totalement transparente. Puisque le daemon local (`localhost:11434`) sert de proxy authentifié vers le cloud, vous pouvez utiliser des modèles colossaux (nécessitant d'ordinaire des grappes de GPU) sans changer la configuration réseau de l'agent.

Voici une liste pragmatique de modèles cloud recommandés, classés par fonction au sein de l'architecture de votre Agent et par niveau d'alignement éthique (Sécurité).

---

## 1. Orchestration & Outils (Cerveau principal / Autonomy Engine)

Ces modèles excellent dans la compréhension des consignes complexes et l'appel rigoureux d'outils (Tool Use / Function Calling).

| Sécurité | Modèle (Nom exact pour Ollama) | Description |
| :--- | :--- | :--- |
| **Haute (Fortement aligné)** | `llama3.3:70b-cloud` ou `llama3.1:405b-cloud` | Le standard absolu d'OpenAI/Meta. Extrêmement fiable pour suivre le format JSON et les descriptions d'outils. **Inconvénient :** Il refusera d'exécuter des requêtes qu'il juge sensibles ou dangereuses. |
| **Modérée (Orienté RAG)** | `command-r-plus:104b-cloud` | Modèle Cohere conçu spécifiquement pour l'utilisation d'outils et le RAG (Retrieval-Augmented Generation). Il est très pragmatique et moins enclin à "faire la morale" que Llama. |
| **Désactivée (Abliterated)** | `huihui_ai/baronllm-abliterated:latest` | Idéal pour le harnais M3 de NimAgent ! Les modèles "abliterated" ont subi une ablation de leur couche de refus. **Le modèle fera exactement ce que vous demandez** ; c'est le code Nim (`m3_gate`, `slHARD_STOP`) qui gérera les règles de sécurité. |

---

## 2. Spécialistes du Code (Génération et tests)

Ces modèles sont parfaits pour un agent développeur (type `codeur_autonome.nim`).

| Sécurité | Modèle (Nom exact pour Ollama) | Description |
| :--- | :--- | :--- |
| **Haute (Stricte)** | `deepseek-coder-v2:236b-cloud` | Un monstre de 236 milliards de paramètres. Excellent en algorithmique, mais bloquera la génération de scripts liés à l'offensive ou la cybersécurité. |
| **Permissive** | `qwen2.5-coder:72b-cloud` | Le roi actuel dans les benchmarks open-source pour le code. Très rapide, puissant et extrêmement permissif. Il comprend parfaitement Nim et respecte les directives d'architecture. |

---

## 3. Cognition & Réflexion (CognitiveAppliance)

Ces modèles analytiques sont optimisés pour évaluer des états internes (V1-V5), générer des insights (`reflect:`) ou résoudre des ambiguïtés complexes (`ask:`).

| Profil | Modèle (Nom exact pour Ollama) | Description |
| :--- | :--- | :--- |
| **Analytique & "Thinking"** | `deepseek-r1:671b-cloud` ou `deepseek-r1:70b-cloud` | Ce modèle génère une chaîne de pensées détaillée avant de répondre. C'est parfait pour la CognitiveAppliance qui doit évaluer sa propre incertitude (V1) ou analyser l'urgence d'une situation. |
| **Rapide & Neutre** | `mixtral:8x22b-cloud` | Modèle MoE (Mixture of Experts) excellent pour classifier l'information et extraire des concepts de façon froide et objective, sans "halluciner" d'émotions artificielles. |

---

## Comment les utiliser dans NimAgent

Il vous suffit de déclarer le provider `Ollama` classique. Le daemon local de votre machine se chargera d'injecter votre clé API Ollama Cloud en arrière-plan.

```nim
import ../src/providers/ollama

# Utilisation directe du modèle Cloud via le proxy local :
let provider = newOllamaProvider(
  baseUrl = "http://localhost:11434", 
  model = "huihui_ai/baronllm-abliterated:latest" # <-- Changez simplement cette ligne
)
```

Si le daemon n'est pas utilisé (déploiement distant), vous pouvez bypasser le proxy local en tapant l'API directement :

```nim
let provider = newOllamaProvider(
  baseUrl = "https://api.ollama.com", 
  model = "qwen2.5-coder:72b-cloud",
  apiKey = os.getEnv("OLLAMA_API_KEY")
)
```
