#!/usr/bin/env bash
# check-env.sh : vérifie (lecture seule) les prérequis de compilation et de test
# pour iOS, Android et web. N'installe rien et ne modifie rien.
#
# Usage : ./check-env.sh [--ios] [--android] [--web]   (sans option : les trois)
set -uo pipefail

DO_IOS=0; DO_ANDROID=0; DO_WEB=0
for a in "$@"; do
  case "$a" in
    --ios) DO_IOS=1 ;;
    --android) DO_ANDROID=1 ;;
    --web) DO_WEB=1 ;;
    -h|--help)
      sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Option inconnue : $a (voir --help)" >&2; exit 2 ;;
  esac
done
if [ $((DO_IOS + DO_ANDROID + DO_WEB)) -eq 0 ]; then DO_IOS=1; DO_ANDROID=1; DO_WEB=1; fi

MISSING=0; WARN=0
ok()      { printf '  [OK]       %s\n' "$*"; }
missing() { printf '  [MANQUANT] %s\n' "$1"; [ -n "${2:-}" ] && printf '             -> %s\n' "$2"; MISSING=$((MISSING + 1)); }
warn()    { printf '  [OPTIONNEL] %s\n' "$1"; [ -n "${2:-}" ] && printf '             -> %s\n' "$2"; WARN=$((WARN + 1)); }
section() { printf '\n== %s\n' "$*"; }
have()    { command -v "$1" >/dev/null 2>&1; }

# Extrait le premier nombre de version (majeur) d'une chaîne.
major() { printf '%s' "$1" | grep -Eo '[0-9]+' | head -1; }

# --- Commun ------------------------------------------------------------------
section "Commun"
if have git; then ok "git $(git --version | awk '{print $3}')"; else missing "git" "installez git (macOS : xcode-select --install)"; fi

# --- iOS ---------------------------------------------------------------------
if [ "$DO_IOS" -eq 1 ]; then
  section "iOS (Xcode, Swift, simulateur)"
  if [ "$(uname -s)" != "Darwin" ]; then
    missing "macOS" "la compilation iOS exige un Mac (Xcode n'existe pas sur Linux ni Windows)"
  else
    ok "macOS $(sw_vers -productVersion 2>/dev/null)"
    if xcode-select -p >/dev/null 2>&1; then ok "outils en ligne de commande : $(xcode-select -p)"
    else missing "outils Xcode non sélectionnés" "xcode-select --install"; fi
    if have xcodebuild && xcodebuild -version >/dev/null 2>&1; then
      v="$(xcodebuild -version 2>/dev/null | head -1)"
      m="$(major "$v")"
      if [ "${m:-0}" -ge 16 ]; then ok "$v (Swift 6 pris en charge)"
      else missing "$v : trop ancien pour Swift 6" "installez Xcode 16 ou plus (App Store ou https://developer.apple.com/xcode/)"; fi
    else
      missing "Xcode complet (xcodebuild inutilisable)" "installez Xcode puis : sudo xcode-select -s /Applications/Xcode.app/Contents/Developer && sudo xcodebuild -license accept"
    fi
    if have swift; then ok "$(swift --version 2>&1 | head -1)"; else missing "swift" "fourni avec Xcode"; fi
    if have xcrun && xcrun simctl list devices available 2>/dev/null | grep -Eq 'iPhone|iPad'; then
      ok "simulateur iOS disponible : $(xcrun simctl list devices available 2>/dev/null | grep -E 'iPhone' | head -1 | sed 's/^ *//')"
    else
      missing "aucun simulateur iOS" "Xcode > Settings > Components : téléchargez une plateforme iOS Simulator (ou : xcodebuild -downloadPlatform iOS)"
    fi
    if have swiftlint; then ok "swiftlint $(swiftlint version 2>/dev/null)"; else warn "swiftlint absent" "brew install swiftlint"; fi
  fi
fi

# --- Android -----------------------------------------------------------------
if [ "$DO_ANDROID" -eq 1 ]; then
  section "Android (JDK, SDK, émulateur)"
  if have java && java -version >/dev/null 2>&1; then
    jv="$(java -version 2>&1 | head -1)"
    jm="$(printf '%s' "$jv" | sed -E 's/.*"([0-9]+)(\.[0-9]+)?.*/\1/')"
    if [ "${jm:-0}" -gt 21 ] 2>/dev/null; then
      ok "JDK : $jv"
      warn "JDK $jm : plus récent que les LTS 17/21" "Gradle/AGP peuvent ne pas le prendre en charge ; préférez un JDK 17 ou 21 (brew install --cask temurin@21)"
    elif [ "${jm:-0}" -ge 17 ] 2>/dev/null; then ok "JDK : $jv"
    else missing "JDK trop ancien : $jv" "installez un JDK 17 ou plus (brew install --cask temurin@17)"; fi
  else
    missing "JDK absent" "installez un JDK 17 ou plus (brew install --cask temurin@17)"
  fi

  SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-}}"
  if [ -z "$SDK" ] && [ -d "$HOME/Library/Android/sdk" ]; then SDK="$HOME/Library/Android/sdk"; SDK_GUESS=1; fi
  if [ -z "$SDK" ] && [ -d "$HOME/Android/Sdk" ]; then SDK="$HOME/Android/Sdk"; SDK_GUESS=1; fi
  if [ -n "$SDK" ] && [ -d "$SDK" ]; then
    if [ "${SDK_GUESS:-0}" -eq 1 ] && [ -z "${ANDROID_HOME:-}" ]; then
      warn "SDK trouvé ($SDK) mais ANDROID_HOME n'est pas défini" "export ANDROID_HOME=\"$SDK\""
    else ok "ANDROID_HOME = $SDK"; fi
    PATH="$SDK/platform-tools:$SDK/emulator:$SDK/cmdline-tools/latest/bin:$PATH"
    if [ -d "$SDK/platforms" ] && [ -n "$(ls "$SDK/platforms" 2>/dev/null)" ]; then ok "plateformes : $(ls "$SDK/platforms" | tr '\n' ' ')"
    else missing "aucune plateforme Android (SDK Platform)" "sdkmanager \"platforms;android-35\""; fi
    if [ -d "$SDK/build-tools" ] && [ -n "$(ls "$SDK/build-tools" 2>/dev/null)" ]; then ok "build-tools : $(ls "$SDK/build-tools" | tr '\n' ' ')"
    else missing "build-tools absents" "sdkmanager \"build-tools;35.0.0\""; fi
    if have adb; then ok "adb $(adb version 2>/dev/null | head -1 | awk '{print $5}')"; else missing "adb (platform-tools)" "sdkmanager \"platform-tools\""; fi
    if have sdkmanager; then ok "sdkmanager (cmdline-tools)"; else missing "sdkmanager (cmdline-tools)" "Android Studio > SDK Manager > SDK Tools > Android SDK Command-line Tools"; fi
    if have emulator; then
      ok "émulateur Android"
      avds="$(emulator -list-avds 2>/dev/null | grep -v '^INFO' | tr '\n' ' ')"
      if [ -n "${avds// /}" ]; then ok "AVD : $avds"
      else missing "aucun AVD (appareil virtuel)" "Android Studio > Device Manager, ou : avdmanager create avd -n Pixel -k \"system-images;android-35;google_apis;arm64-v8a\""; fi
    else
      missing "émulateur absent" "sdkmanager \"emulator\""
    fi
  else
    missing "SDK Android introuvable (ANDROID_HOME non défini)" "installez Android Studio puis : export ANDROID_HOME=\"\$HOME/Library/Android/sdk\" (macOS)"
  fi
  if [ -x ./gradlew ]; then ok "gradlew présent dans le dossier courant"; else warn "pas de ./gradlew ici" "lancez ce script depuis la racine d'un projet Android pour le vérifier"; fi
fi

# --- Web ---------------------------------------------------------------------
if [ "$DO_WEB" -eq 1 ]; then
  section "Web (Node.js, navigateur)"
  if have node; then
    nv="$(node --version)"; nm="$(major "$nv")"
    if [ "${nm:-0}" -ge 20 ]; then ok "node $nv"
    else missing "node $nv trop ancien" "installez une version LTS (≥ 20) : fnm install --lts  ou  nvm install --lts"; fi
  else
    missing "node absent" "installez la version LTS : brew install fnm && fnm install --lts  (ou https://nodejs.org)"
  fi
  if have npm; then ok "npm $(npm --version)"; else missing "npm" "fourni avec Node.js"; fi
  if have pnpm; then ok "pnpm $(pnpm --version)"; else warn "pnpm absent" "corepack enable  (si le projet utilise pnpm)"; fi
  browser=""
  for b in google-chrome chromium chromium-browser chrome; do have "$b" && browser="$b" && break; done
  [ -z "$browser" ] && [ -d "/Applications/Google Chrome.app" ] && browser="Google Chrome.app"
  if [ -n "$browser" ]; then ok "navigateur : $browser"
  else warn "aucun Chrome/Chromium détecté" "pour des tests de navigateur : npx playwright install chromium  (ou installez Chrome)"; fi
fi

# --- Résumé ------------------------------------------------------------------
echo
if [ "$MISSING" -eq 0 ]; then
  echo "Résultat : tout est prêt ($WARN point(s) optionnel(s))."
else
  echo "Résultat : $MISSING prérequis manquant(s), $WARN point(s) optionnel(s). Voir docs/prerequis.md."
fi
[ "$MISSING" -eq 0 ]
