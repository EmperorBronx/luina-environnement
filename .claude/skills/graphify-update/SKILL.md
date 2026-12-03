---
name: updating-graphify-knowledge-graph
description: Updates or rebuilds the repository's graphify knowledge graph with update . (AST, no model), --update (semantic, incremental), --force, --cluster-only and --watch, with before/after checks and the known failure modes, including the unquoted-path pitfall caused by the space in the project path. Use when the manager asks the graphify agent to refresh the graph after changes.
---

# Updating the graphify knowledge graph

## Objectif principal
Mettre à jour le graphe à la demande du manager avec l'opération la moins coûteuse suffisante, vérifier l'état avant et après, et rendre compte avec la sortie réellement observée.

## Déclencheurs
Activer cette skill lorsque :
- Le manager demande à l'agent `graphify` de mettre à jour ou de reconstruire le graphe (décision prise selon `graphify-manager`).
- Il faut vérifier l'état du graphe (existence, date, fichiers modifiés depuis).
- Une mise à jour échoue et doit être diagnostiquée.
- D'utiliser `/graphify-update`, commande proposée, à confirmer (distincte de la skill tierce `/graphify <chemin> --update`).

## Données d'entrée
- **Obligatoire :** l'opération demandée (AST, sémantique, `--force`, `--cluster-only`) et, pour tout ce qui n'est pas l'AST, l'accord explicite de coût transmis par le manager.
- **Optionnel :** la liste des fichiers modifiés dans le lot.

## Instructions de fonctionnement
Le binaire est `.venv/bin/graphify` (hors PATH). Le détail des pipelines est dans `.claude/skills/graphify/SKILL.md` et `.claude/skills/graphify/references/update.md` (et `add-watch.md`, `hooks.md`) : ne le duplique pas.

- **Opérations**

| Opération | Commande | Modèle ? | Statut ici |
|---|---|---|---|
| Mise à jour AST (code) | `.venv/bin/graphify update .` ; `--force` (écrase même si moins de nœuds, ou `GRAPHIFY_FORCE=1`), `--no-cluster` (aide du CLI) | Non | **Connue pour fonctionner** (c'est celle utilisée par les agents jusqu'ici) |
| Mise à jour sémantique incrémentale (skill tierce) | `/graphify . --update` (skill tierce, `references/update.md`) | Oui (sous-agents `general-purpose` ou Gemini si une clé est déjà définie) | **Inutilisable par l'agent `graphify`** : la Part B de `SKILL.md` exige l'outil Agent, qu'il n'a pas, et aucune clé Gemini n'est définie (constat du 2026-12-02) |
| Extraction sémantique sans interface | `.venv/bin/graphify extract . --backend claude-cli` | Oui (CLI `claude -p`, abonnement Claude Code, sans clé) | **Jamais exécutée ici** ; voir « Extraction `extract --backend claude-cli` » |
| Reconstruction complète avec réduction autorisée | `/graphify . --force` (skill tierce) | Oui | Non vue fonctionner ici |
| Re-clustering seul | `.venv/bin/graphify cluster-only .` (équivalent de `--cluster-only`, nomme les communautés avec un LLM sauf `--no-label`) | Éventuellement (nommage) | À vérifier |
| Surveillance automatique | `--watch` (skill tierce, `references/add-watch.md`) : code seul reconstruit sans modèle ; docs : pose un drapeau et demande `--update` | Non pour le code | Processus de fond : ne pas lancer sans demande |

- **PIÈGE DOCUMENTÉ : espace dans le chemin du projet.** Le chemin du projet contient une espace (« IA Projet »). La skill tierce utilise `$(cat graphify-out/.graphify_python)` sans guillemets dans tous ses blocs bash : la commande se coupe à l'espace et le pipeline complet échoue (documenté dans `docs/installation.md`, section 5, « Chemin avec espaces »). Seule la mise à jour AST `.venv/bin/graphify update .` est connue pour fonctionner ici. **Ne prétends pas que le pipeline sémantique fonctionne sans l'avoir vu fonctionner** ; en cas de demande sémantique, annonce le risque d'échec au manager avant de commencer, et propose soit un chemin sans espace (décision de l'utilisateur), soit de s'en tenir à l'AST.
- **Extraction `extract --backend claude-cli`** (constat du 2026-12-02 par lecture de l'aide et du code installé, graphifyy 0.9.121 ; non exécutée)
  - `graphify --help` décrit `extract <path>` comme une extraction complète sans interface (AST et sémantique). Le backend `claude-cli` n'apparaît pas dans la liste de `--backend` de l'aide, mais le code l'accepte. Passe toujours `--backend` explicitement : sinon `extract` choisit lui-même un backend.
  - Mode incrémental dès que `graphify-out/graph.json` existe et sans `--force`. Le périmètre est fixé par le manifeste : sont repris tous les documents dont `semantic_hash` est vide ou périmé dans `graphify-out/manifest.json`, pas seulement ceux du lot. Aucune option ne limite l'extraction à une liste de fichiers. Le 2026-12-02, 184 fichiers (environ 170 000 mots) auraient été traités pour un lot de 11 Markdown.
  - **Mesure obligatoire avant toute demande d'accord** : donne au manager le nombre de fichiers et de mots qui seraient envoyés au modèle, sans appel à un modèle. Pour cela, compte les entrées sans `semantic_hash` dans `manifest.json`, ou simule la sélection de `extract` avec les fonctions de graphify en lecture seule, par un script placé hors du dépôt. Si tu ne peux pas mesurer, dis-le.
  - **`--exclude` est proscrit** : l'exclusion est enregistrée dans la configuration du graphe et les sources exclues sont retirées du graphe.
  - N'utilise pas `--allow-partial` ni `--allow-dedup-shrink` sans l'accord explicite du manager.
  - Le backend `claude-cli` traite un fichier à la fois : l'extraction est lente.
  - `claude -p` est lancé depuis le dépôt et charge `CLAUDE.md`, les skills et les serveurs MCP du dossier courant : chaque appel supporte ce surcoût, non chiffré. **À vérifier** : si le réglage `"agent": "manager"` de `.claude/settings.json` et le serveur `notion` de `.mcp.json` s'appliquent aussi à ces appels.
  - `extract` produit `graph.json` et l'analyse, mais ni le rapport ni les noms de communautés : ensuite, `.venv/bin/graphify cluster-only . --no-label` (sans modèle) ; le nommage par modèle demande un accord séparé.
  - Le piège de l'espace dans le chemin concerne le pipeline de la skill tierce. `extract` ne l'utilise pas, mais il n'a pas été vu fonctionner avec ce chemin.
- **Vérifications avant**
  1. `graphify-out/graph.json` existe (Glob ou `ls`) ; sinon, une construction complète est nécessaire (accord de coût requis).
  2. Date de `graphify-out/graph.json` (`ls -l`) et fichiers modifiés depuis (`git status`, `git diff --stat`).
  3. Nombre de nœuds si disponible : seule la sortie d'une mise à jour l'affiche (« Graph: N nodes, M edges ») ; ne pas en déduire un nombre d'une autre commande. L'en-tête de `GRAPH_REPORT.md` peut le contenir (à vérifier).
  4. Accord de coût présent dans le brief pour toute opération autre que l'AST, et donné sur le périmètre réel mesuré. Si le brief vise seulement les fichiers du lot et que le périmètre réel est plus large, ne lance rien : rapporte le périmètre réel au manager.
- **Vérifications après**
  1. Coller la sortie réelle de la commande ; relever le nombre de nœuds et d'arêtes affiché.
  2. Date de `graphify-out/graph.json` mise à jour.
  3. Un échantillon : `.venv/bin/graphify query "<nom d'un fichier modifié>"` retrouve le fichier (graphe cohérent).
  4. Signaler une réduction du nombre de nœuds : le garde-fou refuse d'écraser un graphe plus grand (« refused to shrink », `SKILL.md` Step 4) ; `--force` n'est permis qu'après suppression volontaire de fichiers et avec l'accord du manager.
- **Échecs connus**
  - Chemin avec espace : voir le piège ci-dessus.
  - « No files changed since last run. Nothing to update. » : pas une erreur ; rien à faire (`references/update.md`).
  - « Graph is empty » : extraction sans nœud ; ne rien écraser, remonter l'échec.
  - « refused to shrink graphify-out/graph.json » : suppression de fichiers ; voir `--force`.
  - `.graphify_python` manquant : le garde « Interpreter guard » de `SKILL.md` recrée le fichier ; dépend du piège de l'espace, à vérifier.
  - Mise à jour AST et Markdown (constat du 2026-12-02) : `update .` indexe la structure des Markdown (un nœud par titre), mais pas leur couche sémantique. Il enregistre dans le manifeste l'empreinte `ast_hash` seulement, et efface `semantic_hash` quand le contenu d'un document change. Exception non expliquée : `README.md` et `.claude/agents/manager.md` n'avaient aucun nœud de titre.
- **Clés d'API** : graphify ne lit que `GEMINI_API_KEY`/`GOOGLE_API_KEY` ; ne jamais demander, saisir ni écrire une clé dans le dépôt.

## Déroulé
1. Lire le brief : opération et accord de coût.
2. Vérifications avant.
3. Si l'opération n'est pas l'AST et qu'aucun accord explicite n'est présent : s'arrêter, annoncer le coût attendu et demander l'accord au manager.
4. Exécuter la commande et capturer la sortie.
5. Vérifications après.
6. Rendre compte.

## Format de sortie
1. **Opération** : commande exacte exécutée (ou « non exécutée » et pourquoi).
2. **Sortie observée** : collée telle quelle (extrait utile).
3. **État avant / après** : présence de `graph.json`, date, nombres de nœuds et d'arêtes si affichés.
4. **Coût** : « sans modèle » ou tokens affichés (`graphify-out/cost.json` à vérifier).
5. **Échecs et suite** : erreurs, risques, recommandation au manager.

## Règles de qualité
- Ne jamais annoncer une mise à jour réussie sans sortie observée.
- Ne jamais lancer une extraction sémantique ni `--force` sans l'accord explicite du manager transmis dans le brief.
- Écrire uniquement dans `graphify-out/` (via la commande graphify) ; ne pas modifier `.claude/skills/graphify/`, `.claude/settings.json`, `CLAUDE.md`.
- Une seule mise à jour par lot, à la demande du manager.

## Gestion des exceptions
- **Sortie vide ou ambiguë :** dire que la réussite n'est pas confirmée.
- **Opération sémantique demandée sans accord :** refuser poliment et renvoyer au manager.
- **Échec lié à l'espace du chemin :** ne pas contourner en modifiant la skill tierce ; proposer un chemin sans espace à l'utilisateur ou l'AST seul.
- **Graphe absent et accord obtenu :** suivre `SKILL.md` de la skill tierce, en signalant le risque de l'espace dès le début.

## Exemples pratiques
- `.venv/bin/graphify update .` après modification de fichiers Kotlin.
- `Vérifie l'état du graphe : existe-t-il, quels fichiers ont changé depuis ?`
- `/graphify-update Mise à jour AST en fin de lot.`

## Sources
- `.claude/skills/graphify/SKILL.md`, `references/update.md`, `references/add-watch.md`, `references/hooks.md` (skill tierce), consultés le 2026-11-28.
- `.venv/bin/graphify --help` (`update`, `cluster-only`, `watch`), exécuté le 2026-11-28.
- `docs/installation.md`, section 5 (chemin avec espaces, coût).
- Rapport de l'agent `graphify` du 2026-12-02 (graphifyy 0.9.121) : sortie de `update .`, aide du CLI, lecture du code installé (`llm.py`, `cli.py`) pour `extract --backend claude-cli`, simulation sans modèle de la sélection sémantique, lecture de `manifest.json` et `cost.json`.
