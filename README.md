<p align="center">
  <img src="docs/assets/image.jpeg" alt="Luina — The Infinite AI Interaction Environment" width="100%">
</p>

<h1 align="center">luina-environnement</h1>

<p align="center"><em>Une équipe d'agents IA spécialisés pour concevoir, développer et tester des applications mobiles et web.</em></p>

---

## À quoi sert ce dépôt ?

luina-environnement rassemble tout ce qu'il faut pour transformer [Claude Code](https://claude.com/claude-code) en une équipe de delivery Web + Mobile :

- **Des skills** : des instructions réutilisables (objectif, déclencheurs, déroulé, format de sortie) qui couvrent Swift/iOS, Android/Kotlin, Node.js (back-end et front-end), les bases de données, la cybersécurité, le design, le management de projet et la QA.
- **Des agents** : un `manager` qui reçoit toutes les demandes et les route vers des spécialistes (`designer`, `developer-swift`, `developer-macos`, `developer-android`, `developer-nodejs-back`, `developer-nodejs-front`, `developer-database`, `security`, `tester`), qui chargent chacun les skills de leur famille.
- **Un suivi de projet dans Notion** (optionnel) : à la création du projet, le `manager` fait créer l'espace Notion (page d'accueil et base « Tâches »), puis y reporte son plan, une carte par sous-tâche, par l'agent `project-tracker`.
- **Des scripts** : `install.sh` pour installer l'ensemble dans n'importe quel projet, `check-env.sh` pour vérifier les prérequis de compilation et de test.

Le tout est rédigé en français et s'appuie sur une règle simple : aucun résultat de build, de test ou de mesure n'est annoncé sans avoir été observé.

## Démarrage rapide

```bash
# Installer skills, agents et manager comme point d'entrée dans un projet
/chemin/vers/luina-environnement/install.sh /chemin/vers/mon-projet

# Choisir les technologies sans question (swift, kotlin, nodejs-front, nodejs-back, database, all)
/chemin/vers/luina-environnement/install.sh /chemin/vers/mon-projet --stacks swift,nodejs-back,database

# Préparer aussi le suivi de projet dans Notion (serveur MCP déclaré dans .mcp.json)
/chemin/vers/luina-environnement/install.sh /chemin/vers/mon-projet --with-notion

# Vérifier les prérequis de compilation et de test (lecture seule)
./check-env.sh
```

Dans un terminal, sans `--stacks`, le script demande quelles technologies installer (Swift, Kotlin, Node.js front, Node.js back, base de données) ; les skills et agents des technologies écartées ne sont pas copiés. Sans terminal interactif, tout est installé.

Puis ouvrez Claude Code dans le projet : la session démarre en tant que `manager`.

### Installer avec un prompt Claude

Ouvrez `claude` **dans le dossier de votre projet** (pas dans ce dépôt), puis collez ce prompt tel quel :

```text
Installe l'environnement luina-environnement dans ce projet (le dossier courant).

1. Le dépôt source est https://github.com/EmperorBronx/luina-environnement.git
   Clone-le dans ~/luina-environnement s'il n'y est pas déjà (sinon, fais un git pull dedans).
2. Lance d'abord ~/luina-environnement/install.sh . --dry-run et résume-moi ce qui sera ajouté.
3. Si rien ne pose problème, lance ~/luina-environnement/install.sh . (sans --force).
4. Vérifie que .claude/skills/, .claude/agents/ et .claude/settings.json (clé "agent": "manager") existent,
   puis donne-moi le résultat du script tel quel, sans l'enjoliver.
5. Ne remplace aucun fichier existant et ne modifie rien d'autre.
```

Claude se contente de lancer `install.sh` : le résultat est le même qu'avec la commande ci-dessus. Relancez ensuite `claude` dans le projet pour que le `manager` soit actif. Claude n'ayant pas de terminal interactif, le script installe alors toutes les technologies : ajoutez `--stacks swift,database` (par exemple) à l'étape 3 pour en choisir. Les variantes (`--with-graphify`, `--with-notion`, `--global`, mise à jour) sont dans le [guide d'installation](docs/installation.md).

### Créer l'espace Notion du projet

Le suivi dans Notion est optionnel. Il se met en place à la création du projet, en trois étapes :

1. Installez avec `--with-notion` : le script déclare le serveur MCP de Notion dans le `.mcp.json` du projet.
2. Lancez `claude` dans le projet, tapez `/mcp`, choisissez `notion` et connectez-vous à votre compte Notion.
3. Demandez au manager :

   ```text
   Crée l'espace Notion du projet.
   ```

Le manager fait créer une page d'accueil et une base « Tâches », puis enregistre leurs adresses dans `.claude/project-tracking.json` (à committer). Sans demande de votre part, il vous propose une fois de créer l'espace au démarrage du projet.

Ensuite, à chaque plan, il fait créer **une carte par sous-tâche** (agent, plateforme, critères d'acceptation, dépendances) et met les statuts à jour à mesure que les agents rendent leurs rapports. Une carte ne passe à « À valider » qu'avec une preuve observée (build, test), et « Terminé » reste votre décision. Aucun secret ni donnée personnelle n'est envoyé à Notion.

Le détail (structure de l'espace, statuts, droits, dépannage) est dans le [guide Notion](docs/notion.md). Ce parcours n'a pas encore été observé de bout en bout : voir les limites connues du guide.

## Documentation

| Document | Contenu |
|---|---|
| [Installation](docs/installation.md) | Guide complet, à consulter si vous n'avez pas utilisé le prompt Claude ci-dessus : script, vérification, installation manuelle, graphify, évolution. |
| [Prérequis de compilation et de test](docs/prerequis.md) | Installer et vérifier Xcode, Android (JDK, SDK, émulateur) et Node.js, avec dépannage. |
| [Skills](docs/skills.md) | Catalogue complet des skills par métier, avec leurs commandes. |
| [Agents](docs/agents.md) | Les agents, leur rôle, leurs skills, le déclenchement et l'utilisation. |
| [Suivi de projet dans Notion](docs/notion.md) | Créer l'espace Notion du projet, une carte par sous-tâche : mise en place, statuts, droits, dépannage. |
| [Exécution sur un serveur distant (SSH)](docs/ssh-distant.md) | Faire travailler les agents database, back-end et front-end sur un serveur Linux via SSH : préparation du serveur et du poste, garde-fous, dépannage. |
| [Conventions](docs/conventions.md) | Règles de rédaction et convention de nommage `job-techno-xxx`. |

## Structure du dépôt

```text
.claude/
  agents/      agents (manager, designer, developer-*, tester, security, graphify, project-tracker)
  skills/      skills, un dossier par skill avec son SKILL.md
  settings.json  réglage : le manager est l'agent principal
.mcp.json      serveur MCP de Notion, pour le suivi de projet
docs/          documentation détaillée
install.sh     installation dans un projet ou globalement
check-env.sh   vérification des prérequis
```
