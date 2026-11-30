# Passe 54 : Swarm Profiles Pack

La Passe 54 définit des profils de "sous-agents" standardisés (`SwarmProfile`), conçus pour spécialiser le raisonnement asynchrone lors d'une mission sans exposer de failles de sécurité, ni créer un "nouveau backend d'agents autonomes". 

## Philosophie

Un profil Swarm dans cette architecture locale n'est **pas** un nouveau programme doté de mémoire persistante, c'est simplement :
- Un rôle précis (via le `systemPrompt`).
- Une liste restrictive de droits (Policy : `readOnly`, `allowPatchProposal` = false).
- Une interdiction formelle de s'étendre (spawn récursif, promotion).

Les sous-agents travaillent comme des processus purs, retournent leur résultat dans le `MissionWorkspace` (via un objet `wikSubAgentResult` qui sera implémenté dans le module Runner), et disparaissent. Le parent (l'agent principal) conserve l'autorité absolue sur le `Commit` et le `Patch`.

## Les 5 Profils Officiels

1. **Critic (`spCritic`)**
   - **Rôle** : Identifier les failles, incertitudes et contre-arguments dans le contexte fourni.
   - **Droits** : Read-only strict.
2. **Summarizer (`spSummarizer`)**
   - **Rôle** : Synthétiser des documents ou des logs de façon exhaustive.
   - **Droits** : Read-only strict.
3. **HypothesisChecker (`spHypothesisChecker`)**
   - **Rôle** : Vérifier la solidité d'une hypothèse à la lumière des documents chargés.
   - **Format** : Obligation d'identifier preuves positives, négatives, et inconnues.
   - **Droits** : Read-only strict.
4. **CodeReadOnlyReviewer (`spCodeReadOnlyReviewer`)**
   - **Rôle** : Analyser du code, suggérer des optimisations. 
   - **Verrou Critique** : Ne peut *jamais* suggérer de patch outillé. Interdiction formelle du `allowPatchProposal`.
5. **PlanningReviewer (`spPlanningReviewer`)**
   - **Rôle** : Relire un plan de travail et identifier les blocages potentiels.
   - **Droits** : Ne peut pas promouvoir ou valider un plan de façon exécutive.

## Intégration

Les instances de profils sont appelées par le biais du `profileForMission`, qui infère le profil approprié en analysant la chaîne `summary` de la `AssistantMission`. Cela assure que l'on n'a pas besoin de passer explicitement un type énuméré à chaque fois, tout en conservant le typage fort en interne.

Ces profils n'ont pas accès à l'écriture durable (`allowMemoryWrite = false`) par défaut. Ainsi, l'étanchéité contextuelle testée en Passe 53 est maintenue.
