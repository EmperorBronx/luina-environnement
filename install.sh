#!/usr/bin/env bash
# install.sh : met en place l'environnement Claude Code de luina-environnement
# (skills, agents, manager comme point d'entrée, graphify et Notion en option).
#
# Usage : ./install.sh [DOSSIER_PROJET] [options]      (voir --help)
set -euo pipefail

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="$PWD"
GLOBAL=0
GRAPHIFY=0
NOTION=0
NOTION_MCP_URL="https://mcp.notion.com/mcp"
FORCE=0
DRY=0
SET_AGENT=1
STACKS=""
USE_SWIFT=1; USE_KOTLIN=1; USE_NODE_FRONT=1; USE_NODE_BACK=1; USE_DB=1
EXCLUDED_AGENTS=""

N_NEW=0; N_REPL=0; N_SKIP=0; N_FILT=0

usage() {
  cat <<'EOF'
Usage : ./install.sh [DOSSIER_PROJET] [options]

Installe skills, agents et réglage "manager = point d'entrée" dans un projet.
Sans argument, le projet cible est le dossier courant.

Technologies : à l'installation, le script demande quelles technologies inclure
(Swift, Kotlin, Node.js front, Node.js back, base de données). Les skills et agents
des technologies écartées ne sont pas copiés, y compris le design, les tests et
les audits propres à une plateforme ; les skills transverses (manager, sécurité
des données, supply chain...) sont toujours installés. Sans terminal interactif et
sans --stacks, toutes les technologies sont installées.

Options :
  --stacks LISTE        choisit les technologies sans question, séparées par des virgules :
                        swift, kotlin, nodejs-front, nodejs-back, database, all
                        (ex. --stacks swift,nodejs-back,database)
  --global              installe dans ~/.claude (tous les projets) : skills et agents
                        uniquement, sans réglage "manager", ni graphify, ni Notion
  --with-graphify       installe aussi graphify dans le projet (.venv, skill, règles et
                        hooks dans CLAUDE.md et .claude/settings.json)
  --with-notion         prépare le suivi de projet dans Notion : déclare le serveur MCP
                        "notion" dans .mcp.json (l'espace Notion du projet se crée ensuite
                        depuis Claude Code, voir docs/notion.md)
  --no-default-agent    ne fait pas du manager l'agent principal (pas de clé "agent")
  --force               remplace les skills et agents déjà présents, et remplace une
                        clé "agent" différente dans settings.json
  --dry-run             affiche ce qui serait fait, sans rien modifier
  -h, --help            affiche cette aide

Le script est idempotent : sans --force, il ne touche pas à ce qui existe déjà.
EOF
}

die()  { echo "Erreur : $*" >&2; exit 1; }
info() { echo "  $*"; }
step() { echo; echo "==> $*"; }
run()  { if [ "$DRY" -eq 1 ]; then echo "  [dry-run] $*"; else "$@"; fi; }

while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --stacks) [ $# -ge 2 ] && [ -n "$2" ] || die "--stacks attend une liste (ex. swift,kotlin)."
              STACKS="$2"; shift ;;
    --stacks=*) STACKS="${1#--stacks=}"; [ -n "$STACKS" ] || die "--stacks attend une liste (ex. swift,kotlin)." ;;
    --global) GLOBAL=1 ;;
    --with-graphify) GRAPHIFY=1 ;;
    --with-notion) NOTION=1 ;;
    --no-default-agent) SET_AGENT=0 ;;
    --force) FORCE=1 ;;
    --dry-run) DRY=1 ;;
    -*) echo "Option inconnue : $1" >&2; usage >&2; exit 2 ;;
    *) DEST="$1" ;;
  esac
  shift
done

[ -d "$SRC/.claude/skills" ] && [ -d "$SRC/.claude/agents" ] \
  || die "$SRC ne contient pas .claude/skills et .claude/agents."

if [ "$GLOBAL" -eq 1 ]; then
  [ "$GRAPHIFY" -eq 0 ] || die "--with-graphify s'installe par projet : retirez --global."
  [ "$NOTION" -eq 0 ] || die "--with-notion s'installe par projet : retirez --global."
  DEST="$HOME"
else
  [ -d "$DEST" ] || die "le dossier projet '$DEST' n'existe pas."
  DEST="$(cd "$DEST" && pwd)"
  [ "$DEST" != "$SRC" ] || die "le projet cible est le dépôt source lui-même."
fi

# --- Choix des technologies ---------------------------------------------------
set_stacks_from_list() {
  USE_SWIFT=0; USE_KOTLIN=0; USE_NODE_FRONT=0; USE_NODE_BACK=0; USE_DB=0
  local IFS=',' item key
  for item in $1; do
    key="$(printf '%s' "$item" | tr '[:upper:]' '[:lower:]' | tr -d ' ')"
    case "$key" in
      all|tout) USE_SWIFT=1; USE_KOTLIN=1; USE_NODE_FRONT=1; USE_NODE_BACK=1; USE_DB=1 ;;
      swift|ios) USE_SWIFT=1 ;;
      kotlin|android) USE_KOTLIN=1 ;;
      nodejs-front|node-front|front|web) USE_NODE_FRONT=1 ;;
      nodejs-back|node-back|back|api) USE_NODE_BACK=1 ;;
      database|db|bdd) USE_DB=1 ;;
      "") ;;
      *) die "technologie inconnue : '$item' (attendu : swift, kotlin, nodejs-front, nodejs-back, database, all)." ;;
    esac
  done
}

ask_stack() {  # $1 = libellé, $2 = nom de la variable à renseigner (1 ou 0)
  local ans=""
  while true; do
    read -r -p "  Inclure $1 ? [O/n] " ans || ans=""
    case "$ans" in
      ""|o|O|oui|Oui|OUI|y|Y|yes|Yes|YES) printf -v "$2" '%d' 1; return 0 ;;
      n|N|non|Non|NON|no|No|NO) printf -v "$2" '%d' 0; return 0 ;;
      *) echo "  Réponse non reconnue : répondez o (oui) ou n (non)." ;;
    esac
  done
}

if [ -n "$STACKS" ]; then
  set_stacks_from_list "$STACKS"
elif [ -t 0 ]; then
  echo
  echo "Technologies à installer (Entrée = oui) :"
  ask_stack "Swift / iOS" USE_SWIFT
  ask_stack "Kotlin / Android" USE_KOTLIN
  ask_stack "Node.js front (web)" USE_NODE_FRONT
  ask_stack "Node.js back (API)" USE_NODE_BACK
  ask_stack "Base de données" USE_DB
else
  echo "Mode non interactif sans --stacks : toutes les technologies sont installées."
fi

[ $((USE_SWIFT + USE_KOTLIN + USE_NODE_FRONT + USE_NODE_BACK + USE_DB)) -gt 0 ] \
  || die "aucune technologie sélectionnée : choisissez-en au moins une."

# Une skill est-elle retenue selon les technologies choisies ?
skill_selected() {
  case "$1" in
    developer-swift-*|developer-macos-*) [ "$USE_SWIFT" -eq 1 ] ;;
    developer-android-*) [ "$USE_KOTLIN" -eq 1 ] ;;
    developer-nodejs-front-*) [ "$USE_NODE_FRONT" -eq 1 ] ;;
    developer-nodejs-back-*) [ "$USE_NODE_BACK" -eq 1 ] ;;
    developer-nodejs-manager) [ "$USE_NODE_FRONT" -eq 1 ] || [ "$USE_NODE_BACK" -eq 1 ] ;;
    developer-database-*) [ "$USE_DB" -eq 1 ] ;;
    # Design, tests et audits propres à une plateforme : ils suivent le choix des technologies.
    designer-ios-design) [ "$USE_SWIFT" -eq 1 ] ;;
    designer-android-design) [ "$USE_KOTLIN" -eq 1 ] ;;
    designer-html-web|tester-web-*|security-web-audit) [ "$USE_NODE_FRONT" -eq 1 ] ;;
    designer-mobile-*|designer-developer-qa|tester-mobile-*|security-mobile-audit)
      [ "$USE_SWIFT" -eq 1 ] || [ "$USE_KOTLIN" -eq 1 ] ;;
    security-api-audit) [ "$USE_NODE_BACK" -eq 1 ] ;;
    *) return 0 ;;
  esac
}

# Un agent est-il retenu selon les technologies choisies ?
agent_selected() {
  case "$1" in
    developer-swift|developer-swift-libs-*|developer-macos) [ "$USE_SWIFT" -eq 1 ] ;;
    developer-android|developer-android-libs-*) [ "$USE_KOTLIN" -eq 1 ] ;;
    developer-nodejs-front) [ "$USE_NODE_FRONT" -eq 1 ] ;;
    developer-nodejs-back) [ "$USE_NODE_BACK" -eq 1 ] ;;
    developer-database) [ "$USE_DB" -eq 1 ] ;;
    *) return 0 ;;
  esac
}

for a in developer-swift developer-macos developer-swift-libs-security developer-swift-libs-data developer-swift-libs-media \
         developer-swift-libs-intelligence developer-swift-libs-device developer-swift-libs-system \
         developer-swift-libs-commerce-health developer-android developer-android-libs-security developer-android-libs-data developer-android-libs-media \
         developer-android-libs-intelligence developer-android-libs-device developer-android-libs-system \
         developer-android-libs-commerce-health \
         developer-nodejs-front developer-nodejs-back developer-database; do
  agent_selected "$a" || EXCLUDED_AGENTS="$EXCLUDED_AGENTS $a"
done

label_stack() { [ "$1" -eq 1 ] && echo "oui" || echo "non"; }

TARGET_CLAUDE="$DEST/.claude"
echo "Source  : $SRC"
echo "Cible   : $TARGET_CLAUDE$([ "$GLOBAL" -eq 1 ] && echo '  (global)')"
[ "$DRY" -eq 1 ] && echo "Mode    : dry-run (rien n'est modifié)"
echo "Stacks  : swift=$(label_stack "$USE_SWIFT") kotlin=$(label_stack "$USE_KOTLIN")" \
     "nodejs-front=$(label_stack "$USE_NODE_FRONT") nodejs-back=$(label_stack "$USE_NODE_BACK")" \
     "database=$(label_stack "$USE_DB")"

# Copie un dossier ou un fichier, sans écraser sans --force.
copy_item() {
  local src="$1" dst="$2" label="$3"
  local v_repl="remplacé" v_new="ajouté"
  if [ "$DRY" -eq 1 ]; then v_repl="serait remplacé"; v_new="serait ajouté"; fi
  if [ -e "$dst" ]; then
    if [ "$FORCE" -eq 1 ]; then
      run rm -rf "$dst"
      run cp -R "$src" "$dst"
      info "$v_repl : $label"; N_REPL=$((N_REPL + 1))
    else
      info "déjà présent (ignoré) : $label"; N_SKIP=$((N_SKIP + 1))
    fi
  else
    run cp -R "$src" "$dst"
    info "$v_new : $label"; N_NEW=$((N_NEW + 1))
  fi
}

# --- 1. Skills ---------------------------------------------------------------
step "Skills"
run mkdir -p "$TARGET_CLAUDE/skills"
for d in "$SRC/.claude/skills"/*/; do
  name="$(basename "$d")"
  # La skill graphify n'est installée qu'avec --with-graphify (voir plus bas).
  [ "$name" = "graphify" ] && continue
  # Les skills des technologies écartées ne sont pas copiées.
  if ! skill_selected "$name"; then N_FILT=$((N_FILT + 1)); continue; fi
  copy_item "$d" "$TARGET_CLAUDE/skills/$name" "skill $name"
done

# --- 2. Agents ---------------------------------------------------------------
step "Agents"
run mkdir -p "$TARGET_CLAUDE/agents"
MANAGER_WRITTEN=0
for f in "$SRC/.claude/agents"/*.md; do
  name="$(basename "$f")"
  if ! agent_selected "${name%.md}"; then N_FILT=$((N_FILT + 1)); continue; fi
  before=$((N_NEW + N_REPL))
  copy_item "$f" "$TARGET_CLAUDE/agents/$name" "agent ${name%.md}"
  if [ "$name" = "manager.md" ] && [ $((N_NEW + N_REPL)) -gt "$before" ]; then MANAGER_WRITTEN=1; fi
done

# Le manager ne doit déléguer qu'aux agents installés : on retire les autres de sa liste Agent(...).
if [ -n "$EXCLUDED_AGENTS" ]; then
  MANAGER_FILE="$TARGET_CLAUDE/agents/manager.md"
  if [ "$DRY" -eq 1 ]; then
    info "[dry-run] retirerait de la liste Agent(...) du manager :$EXCLUDED_AGENTS"
  elif [ "$MANAGER_WRITTEN" -eq 1 ]; then
    command -v python3 >/dev/null 2>&1 \
      || die "python3 est nécessaire pour adapter $MANAGER_FILE (retirez à la main :$EXCLUDED_AGENTS)."
    python3 - "$MANAGER_FILE" "$EXCLUDED_AGENTS" <<'PY'
import re, sys
path, excluded = sys.argv[1], set(sys.argv[2].split())
with open(path, encoding="utf-8") as f:
    text = f.read()
def fix(m):
    kept = [n.strip() for n in m.group(2).split(",") if n.strip() not in excluded]
    return m.group(1) + ", ".join(kept) + m.group(3)
new, count = re.subn(r"(?m)^(tools: Agent\()([^)]*)(\))", fix, text, count=1)
if count == 0:
    print("  ligne 'tools: Agent(...)' introuvable dans manager.md : adaptez-la à la main.")
else:
    with open(path, "w", encoding="utf-8") as f:
        f.write(new)
    print("  manager.md adapté : agents retirés de la liste Agent(...) :" + " " + ", ".join(sorted(excluded)))
PY
  elif [ -f "$MANAGER_FILE" ]; then
    info "Attention : manager.md existait déjà et n'a pas été modifié ; retirez-en à la main :$EXCLUDED_AGENTS (ou utilisez --force)."
  fi
fi

# --- 3. Manager = point d'entrée --------------------------------------------
if [ "$GLOBAL" -eq 0 ] && [ "$SET_AGENT" -eq 1 ]; then
  step "Réglage : manager = point d'entrée"
  SETTINGS="$TARGET_CLAUDE/settings.json"
  if [ "$DRY" -eq 1 ]; then
    info "[dry-run] ajouterait \"agent\": \"manager\" dans $SETTINGS"
  elif [ ! -f "$SETTINGS" ]; then
    printf '{\n  "agent": "manager"\n}\n' > "$SETTINGS"
    info "créé : .claude/settings.json avec \"agent\": \"manager\""
  else
    command -v python3 >/dev/null 2>&1 \
      || die "python3 est nécessaire pour modifier $SETTINGS (ajoutez \"agent\": \"manager\" à la main)."
    python3 - "$SETTINGS" "$FORCE" <<'PY'
import json, sys
path, force = sys.argv[1], sys.argv[2] == "1"
try:
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
except Exception as e:
    print(f"  settings.json illisible ({e}) : non modifié. Ajoutez \"agent\": \"manager\" à la main.")
    sys.exit(0)
cur = data.get("agent")
if cur == "manager":
    print("  déjà configuré : \"agent\": \"manager\"")
elif cur is None or force:
    data["agent"] = "manager"
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False); f.write("\n")
    print(f"  mis à jour : \"agent\": \"manager\"" + (f" (remplace \"{cur}\")" if cur else ""))
else:
    print(f"  conservé : \"agent\": \"{cur}\" existe déjà (utilisez --force pour le remplacer par manager)")
PY
  fi
fi

# --- 4. graphify (option) ---------------------------------------------------
setup_graphify() {
  step "graphify"
  case "$DEST" in *" "*) echo "  Attention : le chemin du projet contient une espace ; la skill graphify" \
                              "peut échouer (commande \$(cat ...) non quotée). Préférez un chemin sans espace." ;; esac

  local venv="$DEST/.venv"
  if [ "$DRY" -eq 1 ]; then
    info "[dry-run] créerait $venv (Python >= 3.10), installerait graphifyy,"
    info "[dry-run] copierait la skill graphify, lancerait 'graphify claude install'"
    info "[dry-run] et ajouterait .venv/ et graphify-out/ au .gitignore"
    return 0
  fi

  if [ ! -x "$venv/bin/python" ]; then
    if command -v uv >/dev/null 2>&1; then
      uv venv --python 3.12 "$venv"
    else
      local py=""
      for c in python3.13 python3.12 python3.11 python3.10 python3; do
        if command -v "$c" >/dev/null 2>&1 && "$c" -c 'import sys; sys.exit(sys.version_info < (3, 10))' 2>/dev/null; then
          py="$c"; break
        fi
      done
      [ -n "$py" ] || die "graphify exige Python 3.10+ ou uv (https://docs.astral.sh/uv/). Aucun trouvé."
      "$py" -m venv "$venv"
    fi
  else
    info ".venv existant réutilisé"
  fi

  if command -v uv >/dev/null 2>&1; then
    uv pip install --python "$venv/bin/python" graphifyy
  else
    "$venv/bin/python" -m pip install graphifyy
  fi
  "$venv/bin/graphify" --version >/dev/null 2>&1 || die "graphify ne s'exécute pas après l'installation."
  info "graphify installé dans .venv : $("$venv/bin/graphify" --version 2>&1 | head -1)"

  [ -d "$SRC/.claude/skills/graphify" ] || die "skill graphify introuvable dans $SRC/.claude/skills."
  copy_item "$SRC/.claude/skills/graphify/" "$TARGET_CLAUDE/skills/graphify" "skill graphify"

  local had_bak=0
  [ -e "$TARGET_CLAUDE/settings.json.graphify-bak" ] && had_bak=1
  ( cd "$DEST" && "$venv/bin/graphify" claude install )
  if [ "$had_bak" -eq 0 ] && [ -e "$TARGET_CLAUDE/settings.json.graphify-bak" ]; then
    rm -f "$TARGET_CLAUDE/settings.json.graphify-bak"
  fi

  touch "$DEST/.gitignore"
  for line in ".venv/" "graphify-out/"; do
    grep -qxF "$line" "$DEST/.gitignore" || { echo "$line" >> "$DEST/.gitignore"; info "ajouté au .gitignore : $line"; }
  done

  if [ -f "$DEST/CLAUDE.md" ] && ! grep -q "graphify est installé dans \`.venv\`" "$DEST/CLAUDE.md"; then
    printf '\n> Dans ce projet, graphify est installé dans `.venv` (hors PATH) : remplacer `graphify` par `.venv/bin/graphify` dans les commandes ci-dessus (ex. `.venv/bin/graphify query "<question>"`, `.venv/bin/graphify update .`).\n' >> "$DEST/CLAUDE.md"
    info "note .venv/bin/graphify ajoutée à CLAUDE.md"
  fi
}
[ "$GRAPHIFY" -eq 1 ] && setup_graphify

# --- 5. Notion (option) -----------------------------------------------------
# Déclare le serveur MCP "notion" dans le .mcp.json du projet, sans toucher aux autres serveurs.
# L'espace Notion du projet est ensuite créé depuis Claude Code par l'agent project-tracker.
# NOTION_OK passe à 1 seulement si le serveur est (ou serait, en dry-run) déclaré dans .mcp.json.
NOTION_OK=0
setup_notion() {
  step "Notion (suivi de projet)"
  local mcp="$DEST/.mcp.json"
  if [ "$DRY" -eq 1 ]; then
    info "[dry-run] déclarerait le serveur MCP \"notion\" ($NOTION_MCP_URL) dans $mcp"
    NOTION_OK=1
    return 0
  fi
  if [ ! -f "$mcp" ]; then
    printf '{\n  "mcpServers": {\n    "notion": {\n      "type": "http",\n      "url": "%s"\n    }\n  }\n}\n' "$NOTION_MCP_URL" > "$mcp"
    info "créé : .mcp.json avec le serveur MCP \"notion\" ($NOTION_MCP_URL)"
    NOTION_OK=1
    return 0
  fi
  command -v python3 >/dev/null 2>&1 \
    || die "python3 est nécessaire pour modifier $mcp (ajoutez-y à la main le serveur \"notion\" : $NOTION_MCP_URL)."
  # Codes de sortie : 0 = serveur déclaré (ajouté ou déjà présent), 3 = fichier laissé tel quel.
  local rc=0
  python3 - "$mcp" "$NOTION_MCP_URL" <<'PY' || rc=$?
import json, sys
path, url = sys.argv[1], sys.argv[2]
manual = f"Ajoutez-y à la main le serveur \"notion\" ({url})."
try:
    with open(path, encoding="utf-8") as f:
        data = json.load(f)
except Exception as e:
    print(f"  .mcp.json illisible ({e}) : non modifié. {manual}")
    sys.exit(3)
servers = data.get("mcpServers") if isinstance(data, dict) else None
if servers is None and isinstance(data, dict):
    servers = data["mcpServers"] = {}
if not isinstance(servers, dict):
    print(f"  .mcp.json inattendu (la racine ou \"mcpServers\" n'est pas un objet JSON) : non modifié. {manual}")
    sys.exit(3)
if "notion" in servers:
    print("  déjà configuré : serveur MCP \"notion\" présent dans .mcp.json (conservé tel quel)")
else:
    servers["notion"] = {"type": "http", "url": url}
    with open(path, "w", encoding="utf-8") as f:
        json.dump(data, f, indent=2, ensure_ascii=False); f.write("\n")
    print("  mis à jour : serveur MCP \"notion\" ajouté à .mcp.json")
PY
  if [ "$rc" -eq 0 ]; then
    NOTION_OK=1
  elif [ "$rc" -ne 3 ]; then
    info "Attention : échec de la modification de .mcp.json (code $rc). Ajoutez-y à la main le serveur \"notion\" ($NOTION_MCP_URL)."
  fi
  return 0
}
if [ "$NOTION" -eq 1 ]; then setup_notion; fi

# --- Résumé -----------------------------------------------------------------
step "Terminé"
echo "  $N_NEW ajouté(s), $N_REPL remplacé(s), $N_SKIP ignoré(s) (déjà présents), $N_FILT écarté(s) (technologie non retenue)"
echo
echo "Prochaines étapes :"
echo "  1. Ouvrez (ou relancez) Claude Code dans $DEST"
if [ "$GLOBAL" -eq 1 ]; then
  echo "  2. Skills et agents sont disponibles dans tous vos projets."
  echo "     Pour que le manager reçoive les demandes d'un projet, ajoutez \"agent\": \"manager\""
  echo "     dans le .claude/settings.json de ce projet (ou relancez ce script sans --global)."
else
  echo "  2. Vérifiez les agents avec /agents ; la session doit démarrer en tant que manager."
  NEXT=3
  if [ "$GRAPHIFY" -eq 1 ]; then
    echo "  $NEXT. Construisez le graphe avec /graphify . (l'extraction de documents consomme des tokens)."
    NEXT=$((NEXT + 1))
  fi
  if [ "$NOTION" -eq 1 ] && [ "$NOTION_OK" -eq 1 ]; then
    echo "  $NEXT. Notion : tapez /mcp, choisissez « notion » et connectez-vous, puis demandez au manager :"
    echo "     « Crée l'espace Notion du projet » (détails dans docs/notion.md du dépôt luina-environnement)."
  elif [ "$NOTION" -eq 1 ]; then
    echo "  $NEXT. Notion : le serveur MCP \"notion\" n'a pas été déclaré (voir le message plus haut)."
    echo "     Corrigez .mcp.json ou ajoutez-y le serveur à la main ($NOTION_MCP_URL), puis tapez /mcp"
    echo "     et demandez au manager « Crée l'espace Notion du projet » (voir docs/notion.md)."
  fi
fi
exit 0
