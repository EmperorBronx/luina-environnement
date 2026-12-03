---
name: creating-notion-project-workspace
description: Creates the Notion workspace of a project once, through the Notion MCP server - a hub page, a "Tâches" database with a fixed schema (ID, status, agent, platform, lot, story, dependencies), board and table views when the server allows it - with duplicate checks before, verification after, and a JSON block the manager saves to .claude/project-tracking.json. Use when the manager asks the project-tracker agent to create or check the Notion space of a project.
---

# Creating the Notion project workspace

## Objectif principal
Créer une seule fois l'espace Notion d'un projet (page d'accueil et base « Tâches »), sans doublon, vérifier le résultat et renvoyer au manager les URL et identifiants à enregistrer.

## Déclencheurs
Activer cette skill lorsque :
- Le manager demande à l'agent `project-tracker` de créer l'espace Notion du projet.
- Il faut vérifier qu'un espace existant est conforme (page d'accueil, base, propriétés).
- D'utiliser `/notion-workspace`, commande proposée, à confirmer.

## Données d'entrée
- **Obligatoire :** le nom du projet et la date du jour (fournis par le brief).
- **Optionnel :** une description en une ou deux phrases, l'URL de la page Notion parente. Sans page parente, la page d'accueil est créée comme page privée à la racine de l'espace de travail.

## Instructions de fonctionnement
- **Outils du serveur MCP `notion`** (préfixe `mcp__notion__`, vérifiés à l'usage le 2026-12-02). La description réelle de chaque outil reste la référence sur le format des paramètres : lis-la avant l'appel. Si un outil cité n'existe pas, cherche l'équivalent dans ta liste ; s'il n'y en a pas, dis-le dans le rapport.

  | Intention | Outil |
  |---|---|
  | Chercher une page ou une base existante | `notion-search` |
  | Lire une page, une base, son schéma et son identifiant de source de données | `notion-fetch` |
  | Créer la page d'accueil | `notion-create-pages` |
  | Créer la base « Tâches » | `notion-create-database` |
  | Corriger le schéma (ajouter une propriété ou une option) | `notion-update-data-source` |
  | Créer une vue | `notion-create-view` |
  | Modifier une vue (propriétés affichées, groupement) | `notion-update-view` |

- **Comportements observés :**
  - La propriété « ID » est exposée par les outils sous la clé **`userDefined:ID`** (schéma, SQL, vues). Dans le DSL de `notion-update-view`, le nom affiché « ID » est accepté et résolu vers cette clé.
  - Sans offre Notion Business, `notion-search` ignore le filtre par titre exact : la recherche est floue, lis les titres des résultats un par un pour détecter un homonyme.
  - `notion-create-database` crée automatiquement une vue table « Default view ». Ne la supprime pas ; signale-la dans le rapport (l'utilisateur peut la retirer à la main).
  - La base est créée en pleine page (`inline="false"`) : sur la page d'accueil, elle apparaît comme un lien sous « Tâches ». C'est le comportement attendu.
  - Les URL de la sortie brute peuvent être entourées de `{{ }}` : rapporte l'URL nette.

- **Vérifications avant**
  1. `.claude/project-tracking.json` existe et contient `hub_url` : l'espace est déjà créé. Lis la page (`notion-fetch`) ; si elle existe, ne recrée rien et passe aux « Vérifications après ». Si elle n'existe plus, rends compte sans recréer.
  2. Sinon, cherche une page intitulée `<Nom du projet> — Suivi de projet` (`notion-search`). Si elle existe avec une base « Tâches », **ne crée rien** : renvoie ses URL au manager, qui demandera à l'utilisateur s'il faut la réutiliser.
  3. Si une page parente est donnée, vérifie qu'elle se lit (`notion-fetch`) ; sinon signale que l'accès manque et arrête-toi.
- **Page d'accueil**
  - Titre : `<Nom du projet> — Suivi de projet`.
  - Parent : la page donnée ; sinon page privée à la racine, créée avec `notion-create-pages` **sans `parent` et avec `creation_mode: "draft"`**.
  - Contenu (Markdown Notion) :
    ```markdown
    > Espace tenu à jour par le manager du projet (agent `project-tracker`) depuis le dépôt. Le plan du manager fait foi : une carte = une sous-tâche. Vous seul décidez qu'une carte est « Terminé ».

    <description du projet, si fournie>

    ## Statuts
    - **Backlog** : identifiée, hors du lot en cours.
    - **À faire** : planifiée dans le lot, pas encore déléguée.
    - **En cours** : déléguée à un agent.
    - **En recette** : livrée, en cours de vérification (tests, audit de sécurité).
    - **À valider** : preuve à l'appui, attend votre validation.
    - **Terminé** : validée par vous.
    - **Bloqué** : échec, dépendance ou décision en attente (raison en commentaire).

    ## Tâches
    ```
- **Base « Tâches »**
  - Parent : la page d'accueil (base enfant, affichée sous « Tâches »).
  - Schéma :

    | Propriété | Type | Valeurs |
    |---|---|---|
    | `Tâche` | Titre | `[<CODE>-T<n>] <objectif court>` |
    | `ID` (clé `userDefined:ID`) | Texte | `<CODE>-T<n>` |
    | `Statut` | Sélection | `Backlog`, `À faire`, `En cours`, `En recette`, `À valider`, `Terminé`, `Bloqué`, dans cet ordre |
    | `Agent` | Sélection | noms des agents installés (voir ci-dessous) |
    | `Plateforme` | Sélection multiple | `iOS`, `macOS`, `Android`, `Web`, `API`, `Base de données`, `Transverse` |
    | `Lot` | Sélection | aucune option à la création (une option par lot, ajoutée avec les cartes) |
    | `Story` | Texte | user story d'origine |
    | `Dépend de` | Texte | identifiants séparés par des virgules |

  - `Statut` est une **Sélection**, pas le type « État » natif de Notion : ses options doivent être exactement celles du tableau (vérifié : les 7 options et leur ordre sont conservés).
  - `Lot` est créée sans option (accepté par l'outil). Conséquence : avant de créer les cartes d'un nouveau lot, l'option du lot doit être ajoutée au schéma (voir `project-tracker-notion-tasks`).
  - Options de `Agent` : liste les fichiers de `.claude/agents/` (Glob) et retiens les noms d'agents, sauf `manager`, `graphify`, `project-tracker` et les bibliothécaires `developer-*-libs-*`.
  - Respecte exactement les noms de propriétés et d'options (accents compris) : les cartes s'y réfèrent.
- **Vues** (`notion-create-view`) :
  - « Tableau » : type **`board`** (kanban, et non `dashboard`), groupée par `Statut` (`GROUP BY "Statut"`), groupes vides affichés, cartes affichant `Tâche`, `ID`, `Agent` et `Plateforme` (`SHOW "Tâche", "ID", "Agent", "Plateforme"`).
  - « Toutes les tâches » : type `table`, les 8 propriétés affichées.
  - Si l'outil de vue est indisponible, n'improvise pas : indique dans le rapport que les vues restent à ajouter à la main (dans Notion : nouvelle vue → Tableau → grouper par `Statut`).
- **Vérifications après**
  1. Relis la page d'accueil (`notion-fetch`) : elle existe et contient la base.
  2. Relis la base : les 8 propriétés existent avec le bon type, `Statut` a ses 7 options, et la vue « Tableau » affiche bien `ID`, `Agent` et `Plateforme`.
  3. Relève l'URL de la page d'accueil, l'URL de la base et l'identifiant de sa source de données (souvent de la forme `collection://…`), tels que renvoyés par Notion.
  4. Si un élément manque, corrige-le une fois (`notion-update-data-source`) ; s'il manque encore, rends compte sans masquer l'écart.

## Déroulé
1. Lire le brief : nom du projet, description, page parente, date.
2. Vérifications avant (espace déjà configuré, espace homonyme, accès à la page parente).
3. Créer la page d'accueil, puis la base « Tâches » sous cette page, puis les vues si l'outil existe.
4. Vérifications après.
5. Rendre compte.

## Format de sortie
1. **Résultat** : espace créé, espace existant réutilisable (rien créé), ou échec (étape et message d'erreur observé).
2. **Éléments** : URL de la page d'accueil, URL de la base « Tâches », identifiant de la source de données, vues créées ou à ajouter à la main.
3. **Écarts** : propriété ou option manquante, outil indisponible, accès refusé.
4. **Bloc à enregistrer par le manager** dans `.claude/project-tracking.json`, uniquement avec des valeurs renvoyées par Notion :
   ```json
   {
     "tool": "notion",
     "enabled": true,
     "project": "<nom du projet>",
     "hub_url": "<URL de la page d'accueil>",
     "tasks_database_url": "<URL de la base Tâches>",
     "tasks_data_source": "<identifiant de la source de données>",
     "created_on": "<AAAA-MM-JJ>"
   }
   ```

## Règles de qualité
- Un seul espace par projet : toujours chercher l'existant avant de créer.
- Ne fournir le bloc JSON que si les deux URL ont été renvoyées par Notion ; sinon, écrire « non confirmé ».
- Ne rien créer en dehors de la page d'accueil et de sa base ; ne rien supprimer, archiver ni déplacer.
- Ne pas partager la page ni inviter de membres : c'est une décision de l'utilisateur.
- Aucun secret ni donnée personnelle dans la page d'accueil.

## Gestion des exceptions
- **Outils Notion absents ou authentification refusée :** s'arrêter et renvoyer la marche à suivre (serveur `notion` dans `.mcp.json`, puis `/mcp` pour se connecter ; voir `docs/notion.md`).
- **Création de la base refusée ou schéma partiel :** ne pas recommencer en boucle ; indiquer ce qui existe (URL) et ce qui manque.
- **Page parente illisible :** ne pas créer ailleurs à la place ; demander au manager une autre page ou l'accord pour une page privée.
- **Espace homonyme trouvé :** ne rien créer ; renvoyer ses URL pour décision.
- **Base créée hors de la page d'accueil** (limite de l'outil) : le signaler avec les deux URL, sans déplacer la base.

## Exemples pratiques
- `Opération : créer l'espace Notion du projet. Projet : Luina — application mobile de… Page parente : aucune. Date : 2026-12-02.`
- `Vérifie que l'espace de .claude/project-tracking.json est conforme au schéma.`

## Sources
- Règles du suivi : `.claude/skills/manager-project-tracking/SKILL.md` (ce dépôt).
- Serveur MCP hébergé de Notion (`https://mcp.notion.com/mcp`) : outils et comportements **vérifiés à l'usage le 2026-12-02** (création réelle de l'espace du projet luina-environnement, puis ajustement de la vue « Tableau ») ; les descriptions d'outils renvoyées par le serveur restent la référence.
