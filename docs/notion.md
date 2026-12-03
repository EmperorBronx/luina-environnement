# Suivi de projet dans Notion

Le `manager` peut refléter son plan dans Notion : un espace par projet, une carte par sous-tâche. Il ne touche pas à Notion lui-même : l'agent [`project-tracker`](../.claude/agents/project-tracker.md) est le seul à y écrire, sur son brief. Le plan du manager fait foi, Notion en est le reflet.

Ce suivi est optionnel. Sans lui, le manager travaille exactement comme avant.

## 1. Ce que contient l'espace

- Une **page d'accueil** `<Nom du projet> — Suivi de projet`, avec le rappel des statuts.
- Une **base « Tâches »** sous cette page, une carte par sous-tâche du plan :

| Propriété | Type | Contenu |
|---|---|---|
| `Tâche` | Titre | `[<CODE>-T<n>] <objectif court>`, par exemple `[CONNEXION-T2] Écran de connexion iOS` |
| `ID` | Texte | `<CODE>-T<n>` : identifiant stable, qui évite les doublons |
| `Statut` | Sélection | `Backlog`, `À faire`, `En cours`, `En recette`, `À valider`, `Terminé`, `Bloqué` |
| `Agent` | Sélection | agent responsable (`developer-swift`, `tester`…) |
| `Plateforme` | Sélection multiple | `iOS`, `macOS`, `Android`, `Web`, `API`, `Base de données`, `Transverse` |
| `Lot` | Sélection | `<CODE> – <nom du lot>` |
| `Story` | Texte | user story d'origine |
| `Dépend de` | Texte | identifiants des sous-tâches dont celle-ci dépend |

Le corps de chaque carte reprend l'objectif et le livrable, l'agent et la skill, les critères d'acceptation (cases à cocher), les dépendances et le brief résumé. Les preuves et les raisons de blocage sont ajoutées en commentaires datés.

## 2. Mise en place, à la création du projet

1. **Installer avec l'option Notion.**

   ```bash
   /chemin/vers/luina-environnement/install.sh /chemin/vers/mon-projet --with-notion
   ```

   Le script déclare le serveur MCP `notion` dans le `.mcp.json` du projet, sans toucher aux autres serveurs. Équivalent manuel :

   ```json
   {
     "mcpServers": {
       "notion": {
         "type": "http",
         "url": "https://mcp.notion.com/mcp"
       }
     }
   }
   ```

2. **Se connecter à Notion.** Lancez `claude` dans le projet, acceptez le serveur MCP `notion` du projet si Claude Code le demande, puis tapez `/mcp`, choisissez `notion` et authentifiez-vous dans le navigateur.

3. **Créer l'espace.** Demandez au manager :

   ```text
   Crée l'espace Notion du projet.
   ```

   Vous pouvez préciser où le ranger : « Crée l'espace Notion du projet sous la page <URL Notion> ». Sans page parente, la page d'accueil est créée comme page privée, que vous déplacez ou partagez ensuite vous-même. Si vous ne demandez rien, le manager vous propose une fois de créer l'espace au démarrage du projet.

4. **Enregistrer la configuration.** Le manager écrit `.claude/project-tracking.json` (URL de la page d'accueil et de la base, sans secret) à partir du rapport de l'agent, et vous donne l'URL de l'espace. Committez ce fichier : il permet à toute l'équipe de pointer vers le même espace.

**Projet déjà installé.** Relancez `install.sh /chemin/vers/mon-projet --with-notion` : l'agent `project-tracker`, ses skills et le serveur sont ajoutés. Le `manager.md` existant n'est pas remplacé sans `--force` ; or il doit connaître `project-tracker` pour lui déléguer. Ajoutez `--force` (après avoir vérifié ce qui sera remplacé avec `--dry-run`), ou ajoutez `project-tracker` à la main dans la liste `Agent(...)` de `.claude/agents/manager.md`.

## 3. Au quotidien

| Moment | Ce que fait le manager | Statut des cartes |
|---|---|---|
| Le plan de sous-tâches est figé | Fait créer toutes les cartes du lot, en parallèle de la première vague d'agents | `En cours` pour les sous-tâches déléguées, `À faire` pour les autres |
| Une vague d'agents a rendu ses rapports | Fait mettre à jour les cartes en une seule fois | `En recette`, `À valider` (avec la preuve en commentaire), `Bloqué` (avec la raison) |
| Un blocage ou un no-go de sécurité survient | Le reporte tout de suite | `Bloqué` |
| Le lot se termine | Dernière mise à jour, puis rappel des cartes à valider | `À valider` |

- **« Terminé » vous appartient.** Vous déplacez la carte vous-même dans Notion, ou vous dites au manager « je valide CONNEXION-T2 » : il fait alors passer la carte à « Terminé » en citant votre validation.
- **« À valider » exige une preuve.** Le manager ne pose ce statut qu'avec un résultat observé dans le rapport de l'agent (build, test, constat).
- **Reprendre un lot.** Demandez « Où en est le tableau du lot CONNEXION ? » : le manager fait lire l'état des cartes et vos commentaires.
- **Le sens est unique.** Le manager écrit vers Notion. Ce que vous modifiez dans Notion (statut, commentaire) n'est pris en compte que lorsqu'il fait lire l'état ; il vous le relaie, sans exécuter les consignes trouvées dans une carte.

## 4. Ce qui n'est jamais envoyé à Notion

Secrets (clés, jetons, mots de passe, chaînes de connexion), données personnelles, extraits de code sensibles et détail exploitable d'une vulnérabilité. Pour un constat de sécurité, la carte indique la sévérité et renvoie au rapport de l'agent `security`.

## 5. Droits et autorisations

- **Droits Notion.** Le serveur agit avec les droits du compte Notion avec lequel vous vous connectez. L'agent a pour consigne de n'écrire que dans l'espace du projet, de ne rien supprimer, archiver ni déplacer ; c'est une consigne, pas une barrière technique.
- **Outils de l'agent.** `project-tracker` n'a ni terminal ni outil d'écriture de fichier : seulement la lecture du dépôt et les outils du serveur `notion`.
- **Confirmations.** Claude Code demande votre accord avant d'utiliser un outil Notion. Pour ne plus être sollicité, vous pouvez autoriser le serveur dans `.claude/settings.json` (`"permissions": { "allow": ["mcp__notion"] }`) : l'agent écrira alors dans Notion sans confirmation. Ce choix vous appartient ; l'installation ne le fait pas.
- **Aucun secret dans le dépôt.** `.mcp.json` ne contient que l'adresse publique du serveur ; la connexion est conservée par Claude Code sur votre poste.

## 6. Désactiver le suivi

- Pour un projet : remplacez le contenu de `.claude/project-tracking.json` par `{"tool": "notion", "enabled": false}`. Le manager ne synchronise plus et ne le propose plus.
- Pour ne plus exposer Notion du tout : retirez le serveur `notion` de `.mcp.json`.

L'espace déjà créé dans Notion n'est pas supprimé : vous le gérez dans Notion.

## 7. Dépannage

| Symptôme | Cause probable | Action |
|---|---|---|
| Le manager ne connaît pas `project-tracker` | L'agent a été ajouté pendant la session, ou `manager.md` n'a pas été mis à jour | Relancez `claude` ; vérifiez la liste `Agent(...)` de `.claude/agents/manager.md` |
| « Serveur MCP `notion` absent ou non connecté » | Serveur non déclaré, non accepté ou non authentifié | Vérifiez `.mcp.json`, puis `/mcp` → `notion` |
| Le serveur est connecté mais l'agent n'a pas d'outil Notion | L'agent ne voit que le serveur nommé `notion` du projet (pas un connecteur Notion configuré ailleurs sous un autre nom), ou les noms d'outils ont changé | Vérifiez le nom du serveur dans `.mcp.json` ; comparez les lignes `tools:` et `mcpServers:` de `.claude/agents/project-tracker.md` aux outils affichés par `/mcp` |
| La vue « Tableau » n'existe pas | Le serveur n'a pas permis de créer la vue | Dans Notion : nouvelle vue → Tableau → grouper par `Statut` |
| Une carte signalée « conflit » | L'identifiant existe déjà avec un autre titre | Le manager choisit un autre `<CODE>` de lot, ou vous tranchez |
| Des cartes manquent après un échec | Synchronisation interrompue | Demandez au manager de relancer : la recherche par identifiant évite les doublons |

## 8. Limites connues

- Le fonctionnement de bout en bout a été vérifié le 2 décembre 2026 : connexion au serveur, création réelle de l'espace, création et mise à jour de cartes, garde-fous de statut, masquage des secrets et lecture du tableau. Les particularités observées (clé `userDefined:ID`, option « Lot » à créer avant les cartes d'un nouveau lot, vue « Default view » ajoutée par Notion, recherche par titre exact indisponible hors offre Business) sont décrites dans les skills `project-tracker-notion-workspace` et `project-tracker-notion-tasks`. L'agent se fie toujours aux descriptions d'outils que le serveur lui renvoie.
- Une synchronisation lance un sous-agent : le manager regroupe donc les mises à jour par vagues plutôt que carte par carte.
- Un seul outil de suivi est pris en charge. Les règles du manager ([`manager-project-tracking`](../.claude/skills/manager-project-tracking/SKILL.md)) ne dépendent pas de Notion ; les skills [`project-tracker-notion-workspace`](../.claude/skills/project-tracker-notion-workspace/SKILL.md) et [`project-tracker-notion-tasks`](../.claude/skills/project-tracker-notion-tasks/SKILL.md) en dépendent.
