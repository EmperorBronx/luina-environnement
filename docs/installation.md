# Installation de l'environnement dans un projet

Cet environnement est composé de trois éléments, tous dans `.claude/` : les **skills** (`.claude/skills/`), les **agents** (`.claude/agents/`) et le **réglage** qui fait du `manager` le point d'entrée (`.claude/settings.json`). Un quatrième élément est optionnel : **graphify**, qui construit un graphe de connaissances du projet. Un cinquième l'est aussi : le **suivi de projet dans Notion**, qui s'appuie sur un serveur MCP déclaré dans `.mcp.json`. Le script [`install.sh`](../install.sh), à la racine de ce dépôt, met tout en place en une commande.

## 1. Prérequis

- [Claude Code](https://claude.com/claude-code) installé.
- `bash` et `python3` (pour fusionner le `settings.json`), présents par défaut sur macOS et Linux.
- Un dossier de projet existant (idéalement un dépôt git).
- Pour graphify uniquement : [`uv`](https://docs.astral.sh/uv/) ou Python 3.10 ou plus.
- Pour compiler et tester sur iOS, Android ou web : les outils de chaque plateforme, décrits dans le [guide des prérequis de compilation et de test](prerequis.md) (vérifiables avec `./check-env.sh`).

## 2. Installer avec le script (recommandé)

```bash
# Dans un projet : skills + agents + manager comme point d'entrée
/chemin/vers/luina-environnement/install.sh /chemin/vers/mon-projet

# Idem, depuis le dossier du projet
cd /chemin/vers/mon-projet && /chemin/vers/luina-environnement/install.sh

# Avec graphify
/chemin/vers/luina-environnement/install.sh /chemin/vers/mon-projet --with-graphify

# Avec le suivi de projet dans Notion
/chemin/vers/luina-environnement/install.sh /chemin/vers/mon-projet --with-notion

# Pour voir ce qui serait fait, sans rien modifier
/chemin/vers/luina-environnement/install.sh /chemin/vers/mon-projet --dry-run
```

| Option | Effet |
|---|---|
| `DOSSIER_PROJET` | Projet cible. Par défaut, le dossier courant. |
| `--stacks LISTE` | Choisit les technologies sans question : `swift`, `kotlin`, `nodejs-front`, `nodejs-back`, `database`, `all` (séparées par des virgules, ex. `--stacks swift,nodejs-back,database`). |
| `--with-graphify` | Installe aussi graphify dans le projet (voir l'étape 5). |
| `--with-notion` | Prépare le suivi de projet dans Notion : déclare le serveur MCP `notion` dans `.mcp.json` (voir l'étape 6). |
| `--global` | Installe skills et agents dans `~/.claude` pour tous les projets. Pas de réglage `manager`, pas de graphify, pas de Notion. |
| `--no-default-agent` | Ne fait pas du `manager` l'agent principal (n'écrit pas la clé `"agent"`). |
| `--force` | Remplace les skills et agents déjà présents, et remplace une clé `"agent"` différente. |
| `--dry-run` | Affiche les actions sans rien modifier. |
| `-h`, `--help` | Affiche l'aide. |

### Choix des technologies

Dans un terminal interactif, sans `--stacks`, le script demande quelles technologies inclure (Entrée = oui) :

```text
Technologies à installer (Entrée = oui) :
  Inclure Swift / iOS ? [O/n]
  Inclure Kotlin / Android ? [O/n]
  Inclure Node.js front (web) ? [O/n]
  Inclure Node.js back (API) ? [O/n]
  Inclure Base de données ? [O/n]
```

| Technologie | Agents installés | Skills installées |
|---|---|---|
| Swift | `developer-swift`, `developer-macos`, `developer-swift-libs-*` (7 agents par type) | `developer-swift-*`, `developer-macos-*` |
| Kotlin | `developer-android`, `developer-android-libs-*` (7 agents par type) | `developer-android-*` |
| Node.js front | `developer-nodejs-front` | `developer-nodejs-front-*` |
| Node.js back | `developer-nodejs-back` | `developer-nodejs-back-*` |
| Base de données | `developer-database` | `developer-database-*` |

- `developer-nodejs-manager` est installée si le front ou le back est retenu.
- Le design, les tests et les audits propres à une plateforme suivent aussi le choix :

  | Skill | Installée si |
  |---|---|
  | `designer-ios-design` | Swift |
  | `designer-android-design` | Kotlin |
  | `designer-html-web`, `tester-web-*`, `security-web-audit` | Node.js front |
  | `designer-mobile-*`, `designer-developer-qa`, `tester-mobile-*`, `security-mobile-audit` | Swift ou Kotlin |
  | `security-api-audit` | Node.js back |

- Les agents `manager`, `designer`, `tester`, `security`, `graphify`, `project-tracker` sont toujours installés, ainsi que les skills `manager-*`, `project-tracker-*`, `security-manager`, `security-threat-model`, `security-data-privacy`, `security-supply-chain`, `developer-front-cache`, `developer-mobile-env` et `developer-remote-ssh`.
- Le script retire les agents écartés de la liste `Agent(...)` du `manager` copié, pour qu'il ne leur délègue pas. Si `manager.md` existe déjà dans le projet, il n'est pas modifié sans `--force` : le script le signale.
- Sans terminal interactif (CI, pipe) et sans `--stacks`, toutes les technologies sont installées.
- Limite : les tables de routage du `manager` et le catalogue de `manager-functionnal-tasks` citent encore les skills et agents écartés. Le manager doit signaler à l'utilisateur qu'une technologie n'est pas installée plutôt que de forcer un routage.
- Pour ajouter une technologie plus tard, relancez le script avec `--stacks` incluant la nouvelle technologie (et `--force` si le `manager` doit être mis à jour).

Ce que fait le script :

1. Copie les skills dans `.claude/skills/` (toutes si aucune technologie n'est écartée ; la skill `graphify` n'est copiée qu'avec `--with-graphify`).
2. Copie les agents dans `.claude/agents/`.
3. Crée `.claude/settings.json` avec `"agent": "manager"`. S'il existe déjà, il y **ajoute** cette clé sans toucher au reste (permissions, hooks…). Si une autre valeur de `"agent"` existe, elle est conservée, sauf avec `--force`.
4. Avec `--with-graphify` : crée `.venv` (Python 3.12 via `uv`, ou Python 3.10+), installe `graphifyy`, copie la skill graphify, lance `graphify claude install` (règles dans `CLAUDE.md`, hooks dans `.claude/settings.json`), ajoute `.venv/` et `graphify-out/` au `.gitignore` et une note `.venv/bin/graphify` dans `CLAUDE.md`.
5. Avec `--with-notion` : crée `.mcp.json` avec le serveur MCP `notion` (`https://mcp.notion.com/mcp`). S'il existe déjà, il y **ajoute** ce serveur sans toucher aux autres ; un serveur `notion` déjà présent est conservé tel quel. Un `.mcp.json` illisible ou de forme inattendue n'est pas modifié : le script le signale et la dernière étape indique d'y ajouter le serveur à la main.

Le script est **idempotent** : relancé, il ne modifie pas ce qui existe déjà (il l'indique) et ne remplace rien sans `--force`. Il refuse de s'installer dans le dépôt source lui-même.

### Variante : installer avec un prompt Claude

Si vous préférez ne pas lancer le script vous-même, demandez-le à Claude Code. Ouvrez `claude` **dans le dossier de votre projet** (pas dans le dépôt `luina-environnement`, que le script refuse comme cible) et collez ce prompt tel quel :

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

Variantes à ajouter à l'étape 3 selon le besoin :

| Besoin | À demander à Claude |
|---|---|
| Choisir les technologies | « Lance le script avec `--stacks swift,nodejs-back,database`. » (sans terminal interactif, le script ne pose pas les questions et installe tout) |
| Avec graphify | « Lance le script avec `--with-graphify`. » |
| Avec le suivi Notion | « Lance le script avec `--with-notion`. » (la connexion à Notion et la création de l'espace se font ensuite, voir l'étape 6) |
| Pour tous vos projets | « Lance le script avec `--global`. » (pas de réglage `manager`, pas de graphify) |
| Mettre à jour un projet déjà installé | « Relance le script avec `--force`, après m'avoir listé ce qui sera remplacé. » |

À savoir :

- Claude exécute le script par l'outil Bash : Claude Code vous demandera d'autoriser la commande, à moins que vous ne l'ayez déjà autorisée.
- C'est le script qui fait l'installation, Claude ne fait que le lancer : le résultat est identique à la méthode précédente, et le script reste idempotent.
- Le `manager` n'est actif qu'au démarrage d'une nouvelle session : une fois l'installation terminée, quittez et relancez `claude` dans le projet (voir l'étape 3).

## 3. Vérifier

1. Lancez `claude` dans le projet (relancez-le s'il était déjà ouvert).
2. Les skills apparaissent dans la liste des skills disponibles et les agents dans `/agents`.
3. Posez une demande simple, par exemple « Décompose la création d'un écran de connexion sur iOS et Android » : la session doit répondre en tant que `manager`, charger `manager-functionnal-tasks`, puis déléguer à `designer`, `developer-swift`, `developer-android` et `tester`.

Pourquoi la session démarre en `manager` : la clé `"agent": "manager"` de `.claude/settings.json` en fait l'agent principal du projet. Cela fonctionne parce que seul un agent principal peut en lancer d'autres : le `manager` ne pourrait pas déléguer s'il était appelé lui-même comme sous-agent. Pour revenir à la session standard, supprimez cette clé.

Avec `--global`, skills et agents sont disponibles partout, mais le `manager` ne reçoit pas automatiquement les demandes : ajoutez `"agent": "manager"` au `.claude/settings.json` du projet voulu, ou lancez le script sur ce projet sans `--global`.

## 4. Installation manuelle (alternative au script)

Depuis la racine du nouveau projet (adaptez `SRC` au chemin de ce dépôt) :

```bash
SRC="/chemin/vers/luina-environnement"

mkdir -p .claude
cp -R "$SRC/.claude/skills" .claude/skills
cp -R "$SRC/.claude/agents" .claude/agents
cp "$SRC/.claude/settings.json" .claude/settings.json   # uniquement si le projet n'en a pas déjà un
```

Si le projet a déjà un `.claude/settings.json`, n'écrasez pas : ajoutez-y seulement la clé `"agent": "manager"`. Supprimez ensuite `.claude/skills/graphify/` si vous ne voulez pas graphify. Pour le suivi Notion, déclarez le serveur `notion` dans `.mcp.json` (voir l'étape 6). Pour une installation globale, copiez dans `~/.claude/skills/` et `~/.claude/agents/` à la place.

**Copier seulement une partie.** Le script copie tout, ce qui est le plus simple. Pour ne garder qu'une partie (par exemple iOS seul), copiez à la main en respectant ces dépendances :

| Pour garder | Il faut aussi |
|---|---|
| un agent `developer-*` | les skills de sa famille et `developer-mobile-env` |
| `manager` | les skills `manager-*` et les routeurs `developer-*-manager` |
| `tester` | les skills `tester-*` et les skills `developer-*-test` de la plateforme |
| `designer` | les skills `designer-*` |
| `project-tracker` | les skills `project-tracker-*`, `manager-project-tracking` et le serveur `notion` dans `.mcp.json` |

Si vous retirez un agent, supprimez-le aussi de la liste `Agent(...)` de la ligne `tools:` de `.claude/agents/manager.md`, sinon le manager essaiera de lui déléguer. Mettez également à jour les tables de routage du `manager` et le catalogue de `manager-functionnal-tasks`, qui citent des skills par leur nom.

## 5. Optionnel : graphify (graphe de connaissances)

[graphify](https://pypi.org/project/graphifyy/) construit un graphe interrogeable des fichiers du projet (concepts, relations, communautés) et rappelle à Claude de le consulter avant de chercher dans les fichiers. Le paquet officiel s'appelle **`graphifyy`** (deux « y »). Avec `--with-graphify`, le script fait l'installation ; il reste à construire le graphe en lançant `/graphify .` dans Claude Code, ce qui produit `graphify-out/graph.json`, `GRAPH_REPORT.md` et `graph.html`.

Installation manuelle équivalente :

```bash
uv venv --python 3.12 .venv
uv pip install --python .venv/bin/python graphifyy
cp -R "$SRC/.claude/skills/graphify" .claude/skills/graphify   # skill adaptée au .venv du projet
.venv/bin/graphify claude install                               # règles CLAUDE.md + hooks settings.json
printf '.venv/\ngraphify-out/\n' >> .gitignore
```

Points d'attention :

- **Coût :** l'extraction de documents (Markdown) passe par un modèle de langage. Pour ce dépôt (51 fichiers, environ 43 000 mots), elle a consommé environ 390 000 tokens de sous-agents. Un dossier de code seul est extrait localement, sans appel à un modèle.
- **Hooks :** `graphify claude install` écrit dans `.claude/settings.json` le chemin **absolu** du binaire `.venv/bin/graphify`. Sur une autre machine, ou si vous déplacez le projet, relancez `install.sh --with-graphify` après avoir recréé le `.venv`. Ne copiez pas ce `settings.json` d'une machine à l'autre sans le vérifier.
- **PATH :** le binaire est dans `.venv/bin`, hors du PATH. Appelez-le avec `.venv/bin/graphify` (par exemple `.venv/bin/graphify query "<question>"`) ; le script ajoute une note dans le `CLAUDE.md` du projet pour que Claude fasse de même.
- **Chemin avec espaces :** la skill graphify utilise `$(cat graphify-out/.graphify_python)` sans guillemets, ce qui échoue si le chemin du projet contient une espace. Le script avertit dans ce cas ; préférez un chemin sans espace.
- **Global ou projet :** `graphify install` (sans autre option) copie la skill dans `~/.claude/` et la rend globale. Le script garde tout dans le projet.
- **Mise à jour du graphe :** `.venv/bin/graphify update .` met à jour le graphe sans appel à un modèle après des modifications de code. Elle indexe la structure des Markdown (titres) mais pas leur couche sémantique. Une mise à jour sémantique (`/graphify . --update`) reprend tous les documents dont la couche sémantique n'est pas enregistrée dans `graphify-out/manifest.json`, pas seulement ceux que vous avez modifiés. Dans ce dépôt, le 2 décembre 2026, elle aurait traité 184 fichiers pour 11 Markdown modifiés. Faites mesurer ce périmètre avant de l'accepter. L'agent `graphify` et ses skills (`graphify-manager`, `graphify-query`, `graphify-update`) gèrent le graphe ; le manager décide des mises à jour.

## 6. Optionnel : suivi de projet dans Notion

Le `manager` peut faire créer l'espace Notion du projet dès sa création, puis y reporter son plan, une carte par sous-tâche. L'agent `project-tracker` est le seul à écrire dans Notion ; il passe par le serveur MCP hébergé de Notion. Avec `--with-notion`, le script déclare ce serveur dans `.mcp.json`. Il reste à se connecter et à demander la création de l'espace :

1. Lancez `claude` dans le projet et acceptez le serveur MCP `notion` du projet si Claude Code le demande.
2. Tapez `/mcp`, choisissez `notion` et connectez-vous (authentification dans le navigateur).
3. Demandez au manager : « Crée l'espace Notion du projet ». Sans demande de votre part, il vous le propose une fois au démarrage du projet.

Déclaration manuelle équivalente, dans `.mcp.json` à la racine du projet :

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

Points d'attention :

- **Projet déjà installé :** relancer le script avec `--with-notion` ajoute l'agent `project-tracker`, ses skills et le serveur. Le `manager.md` existant n'est pas remplacé sans `--force` ; sans cela, le manager ne connaît pas `project-tracker` (ajoutez-le alors à la main dans sa liste `Agent(...)`).
- **Droits :** le serveur agit avec les droits du compte Notion utilisé à la connexion. L'agent a pour consigne de n'écrire que dans l'espace du projet et de ne rien supprimer.
- **Configuration :** le manager enregistre l'adresse de l'espace dans `.claude/project-tracking.json`, à committer. Aucun secret n'est écrit dans le dépôt.
- **Non observé de bout en bout :** la connexion et la création d'un espace réel restent à vérifier à la première utilisation.

Le détail (structure de l'espace, statuts, droits, désactivation, dépannage) est dans le [guide Notion](notion.md).

## 7. Faire évoluer l'environnement

- **Ajouter une skill :** créez `.claude/skills/<job-techno-xxx>/SKILL.md` avec un en-tête YAML (`name`, `description`), puis ajoutez-la dans les tables de routage de l'agent concerné, dans le catalogue de `manager-functionnal-tasks` ou du routeur `developer-*-manager`, et dans [`docs/skills.md`](skills.md). Relancez ensuite `install.sh --force` sur les projets qui l'utilisent.
- **Ajouter un agent :** créez `.claude/agents/<nom>.md` (en-tête `name`, `description`, `tools`, en incluant `Skill`) puis déclarez-le dans la liste `Agent(...)` du `manager`.
- **Nommage :** le nom du dossier d'une skill est ce que l'on passe à l'outil `Skill`. Gardez le format `job-techno-xxx` décrit plus haut.
- **Versionner :** committez `.claude/` (skills, agents, `settings.json`, et `project-tracking.json` si le suivi Notion est actif), `.mcp.json` et `CLAUDE.md`. Ne committez pas `.venv/`. `graphify-out/` reste local, sauf si vous choisissez de partager le graphe.
