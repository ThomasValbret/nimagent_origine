# Examples

Le répertoire `examples/` contient des implémentations de référence claires et minimales démontrant l'usage du SDK via sa façade publique `import nimagent`.

Aucun de ces exemples n'importe de modules internes de `src/`, garantissant qu'ils respectent les règles de sécurité par défaut.

| Exemple | Nécessite LLM | Projet requis | Modifie des fichiers | Concept principal |
|---------|--------------|---------------|----------------------|-------------------|
| [`01_chat_basic.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/01_chat_basic.nim) | Oui | Non | Non | Assistant conversationnel basique |
| [`02_personal_memory.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/02_personal_memory.nim) | Oui | Non | Non | Mémoire personnelle et filtres de sécurité |
| [`03_project_attach_readonly.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/03_project_attach_readonly.nim) | Oui | Oui | Non | Attachement et lecture de projet local |
| [`04_project_rag_search.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/04_project_rag_search.nim) | Oui | Oui | Non | Indexation RAG et indices non canoniques |
| [`05_architecture_report.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/05_architecture_report.nim) | Oui | Oui | Non | Génération asynchrone de rapport structurel |
| [`06_debug_dryrun_sandbox.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/06_debug_dryrun_sandbox.nim) | Oui | Oui | Non | Proposition et test de correctifs en sandbox |
| [`07_mission_loop_safe_steps.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/07_mission_loop_safe_steps.nim) | Oui | Oui | Non (dry-run) | Boucle de mission pas-à-pas avec grilles de sécurité |
| [`08_background_jobs.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/08_background_jobs.nim) | Oui | Oui | Non | Planification et exécution de tâches asynchrones |
| [`09_provider_benchmark.nim`](file:///home/quentin/Work/nim/nimagent_lib/examples/09_provider_benchmark.nim) | Oui | Non | Non | Qualification de modèles et tests de capacités |

Pour exécuter un exemple :
```bash
nim c -r examples/01_chat_basic.nim
```

