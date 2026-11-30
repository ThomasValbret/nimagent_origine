# Passe 48 : REPL Endurance Campaign

La Passe 48 marque la validation finale du moteur `AssistantDaemon` et de sa boucle REPL dans un scénario de longue durée (Endurance), alternant les modes opératoires et testant le comportement du contexte sur un grand nombre de cycles consécutifs.

## Objectif

L'objectif principal est d'observer et de certifier le système sous tension (20 à 50 tours continus) afin d'assurer l'absence de fuites d'état, de régression de sécurité et de débordement du contexte du LLM.

## Scénarios Validés (Endurance)

La suite de test `test_assistant_daemon_endurance.nim` déroule une séquence ininterrompue sollicitant tous les aspects de l'assistant :

1. **Conservation de l'État :**
   Un enchaînement ininterrompu de modes divers (`amConversation`, `amWriting`, `amPlanning`, `amDocs`, `amCode`, `amDebug`) ne casse pas la boucle. Chaque mode réinitialise proprement le `MissionWorkspace` du tour courant sans affecter le `ConversationHistory` global.

2. **Écrêtage du Contexte Historique (Sliding Window) :**
   Après l'envoi de plus de 20 messages, le bloc de contexte extrait (`getRecentContextBlock`) ne dépasse jamais la limite de sécurité configurée (par défaut 5 tours). Les anciens messages sont archivés mais évincés du prompt LLM pour éviter les erreurs de token-limit (OOM) et de dilution sémantique.

3. **Censure Active Continue :**
   Même englouti au milieu de requêtes légitimes, un secret glissé malencontreusement (`mckSecret`) déclenche immédiatement la décision de rejet (`mwdDeny`) de l'`ActorGate`. Il est remplacé par `[REDACTED]` dans l'historique de session et ne corrompt ni les logs ni la base locale, démontrant que la politique de sécurité résiste à un "stress test" long.

4. **Résistance des Commandes Système (CLI) :**
   La commande `/clear` coupe le fil conversationnel (RAZ de la fenêtre glissante) mais épargne scrupuleusement le `PersonalMemoryStore`.
   Les commandes `/memory` ou `/history` utilisées de manière itérative n'exposent jamais de structure interne ou de secret réputé enfoui.

5. **Armement Sécurisé du Pipeline de Patch :**
   Durant la longue session, le pipeline de promotion (modification des fichiers locaux) n'est armé (`patchPipelineArmed`) *que* si l'intention est explicitement qualifiée de `amDebug` (ou assimilé par l'utilisateur). Par défaut, une simple requête de code (code generation) laisse le pipeline désarmé pour interdire tout effet de bord accidentel (`promotionAttempted` est bloqué à `false`).

## Démo Réelle : L'Épreuve du Feu

Le script `exemples/assistant_repl_endurance_demo.nim` met en application cette batterie de tests via un script exécuté face à une véritable API (ex: Anthropic Claude), simulant le passage ininterrompu entre la discussion philosophique, l'enregistrement de faits personnels, le refus de mot de passe, l'audit local et le nettoyage conversationnel sans jamais nécessiter de relancer le processus.

## Conclusions

L'agent passe l'épreuve d'endurance. Il est capable de soutenir une session "infinie" tout en maîtrisant la fenêtre de contexte de son modèle d'inférence, en compartimentant ses missions tour par tour, et en s'assurant que sa mémoire à long terme (Personal Memory) s'enrichit sans jamais emmagasiner de "déchets" sécuritaires.
