# Prérequis de compilation et de test (iOS, Android, Web)

Les agents `developer-*` et `tester` compilent et testent le code avec les outils de chaque plateforme. Ces outils doivent donc être installés **sur votre machine** : l'environnement Claude ne les fournit pas. Ce guide décrit l'installation (macOS en priorité, avec les différences Linux et Windows quand elles comptent) et la vérification.

| Plateforme | Outils nécessaires | Agent concerné | Commandes de compilation et de test |
|---|---|---|---|
| iOS | Mac, Xcode 16+ (Swift 6), simulateur iOS | `developer-swift`, `tester` | `xcodebuild build`, `xcodebuild test`, `swift test` |
| Android | JDK 17 ou 21, Android SDK, émulateur | `developer-android`, `tester` | `./gradlew assembleDebug`, `./gradlew test`, `./gradlew connectedDebugAndroidTest` |
| Web / Node.js | Node.js LTS, npm, un navigateur | `developer-nodejs-front`, `developer-nodejs-back`, `tester` | `npm ci`, `npm run build`, `npm test` |

## Vérifier l'installation avec `check-env.sh`

Le script [`check-env.sh`](../check-env.sh) contrôle les prérequis sans rien installer ni modifier :

```bash
./check-env.sh              # iOS, Android et Web
./check-env.sh --ios        # une seule plateforme (--ios, --android, --web, combinables)
```

Il affiche `[OK]`, `[MANQUANT]` (bloquant, avec la commande de correction) ou `[OPTIONNEL]`, et se termine avec un code de sortie non nul s'il manque un prérequis. Lancez-le depuis la racine d'un projet Android pour qu'il contrôle aussi `./gradlew`.

## iOS (Xcode, Swift 6, simulateur)

La compilation iOS exige un **Mac** : Xcode n'existe ni sur Linux ni sur Windows.

1. **Installer Xcode 16 ou plus** (Swift 6 est fourni à partir de Xcode 16) depuis l'App Store ou [developer.apple.com/xcode](https://developer.apple.com/xcode/). L'installation complète est nécessaire : les seuls outils en ligne de commande ne suffisent pas pour `xcodebuild`.
2. **Sélectionner Xcode et accepter la licence :**
   ```bash
   sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
   sudo xcodebuild -license accept
   xcodebuild -runFirstLaunch
   ```
3. **Installer une plateforme de simulateur iOS** : Xcode > Settings > Components, ou `xcodebuild -downloadPlatform iOS`. Vérifiez avec `xcrun simctl list devices available`.
4. **Optionnel :** `brew install swiftlint` pour le linting.

Compiler et tester :

```bash
xcodebuild -list                                   # schémas et cibles du projet
xcodebuild build -scheme MonApp \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
xcodebuild test  -scheme MonApp \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro'
swift build && swift test                          # pour un Swift Package
```

Le nom du simulateur doit exister sur votre machine (voir `xcrun simctl list devices available`). Le simulateur ne demande aucune signature de code ; une signature (compte développeur) n'est nécessaire que pour un appareil réel ou la distribution.

## Android (JDK, SDK, émulateur)

1. **Installer un JDK 17 ou 21** (LTS). Un JDK plus récent peut ne pas être pris en charge par Gradle et le plugin Android :
   ```bash
   brew install --cask temurin@21        # ou temurin@17
   java -version
   ```
2. **Installer Android Studio** (`brew install --cask android-studio`, ou [developer.android.com/studio](https://developer.android.com/studio)) et le lancer une fois : l'assistant télécharge le SDK. Sans interface, installez à la place les *command-line tools* (`brew install --cask android-commandlinetools`) et utilisez `sdkmanager`.
3. **Définir les variables d'environnement** dans `~/.zshrc` (ou `~/.zprofile`) : les outils de Claude Code héritent de votre profil de shell, une variable définie seulement dans un terminal ouvert à la main ne suffit pas.
   ```bash
   export ANDROID_HOME="$HOME/Library/Android/sdk"          # Linux : $HOME/Android/Sdk
   export PATH="$PATH:$ANDROID_HOME/platform-tools:$ANDROID_HOME/emulator:$ANDROID_HOME/cmdline-tools/latest/bin"
   ```
4. **Installer les paquets du SDK et accepter les licences :**
   ```bash
   sdkmanager --licenses
   sdkmanager "platform-tools" "platforms;android-35" "build-tools;35.0.0" "emulator" \
     "system-images;android-35;google_apis;arm64-v8a"      # Mac Intel / Linux x86 : x86_64
   ```
5. **Créer un appareil virtuel (AVD) et le démarrer :**
   ```bash
   echo no | avdmanager create avd -n Pixel_API_35 -k "system-images;android-35;google_apis;arm64-v8a"
   emulator -avd Pixel_API_35
   ```
   Sous Linux, l'émulateur exige l'accélération matérielle (KVM).

Compiler et tester, depuis la racine du projet :

```bash
./gradlew assembleDebug                 # compilation
./gradlew test                          # tests unitaires (JVM, sans émulateur)
./gradlew connectedDebugAndroidTest     # tests instrumentés (émulateur ou appareil démarré)
./gradlew lint                          # analyse statique
```

Utilisez toujours le `./gradlew` du projet (Gradle wrapper) plutôt qu'un Gradle installé globalement.

## Web (Node.js, navigateur)

1. **Installer Node.js en version LTS** avec un gestionnaire de versions :
   ```bash
   brew install fnm && fnm install --lts      # ou : nvm install --lts
   node --version && npm --version
   ```
2. **Optionnel, si le projet utilise pnpm :** `corepack enable` (ou `npm install -g pnpm` si votre Node n'embarque plus corepack).
3. **Navigateur pour les tests de bout en bout :** installez Google Chrome, ou laissez Playwright télécharger le sien : `npx playwright install chromium` (sous Linux : `npx playwright install --with-deps chromium`).

Compiler et tester, depuis la racine du projet :

```bash
npm ci                    # installe exactement les dépendances du lockfile
npm run build
npm test
npx playwright test       # tests de navigateur, si le projet utilise Playwright
```

## Dépannage

| Symptôme | Cause probable | Correction |
|---|---|---|
| `xcodebuild: error: tool 'xcodebuild' requires Xcode` | Seuls les outils en ligne de commande sont sélectionnés | `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer` |
| `Unable to find a destination matching…` | Le simulateur demandé n'existe pas | `xcrun simctl list devices available`, puis reprenez un nom existant |
| `SDK location not found` (Gradle) | `ANDROID_HOME` absent de l'environnement de Claude Code | Exportez-le dans `~/.zshrc`, puis relancez Claude Code |
| Gradle échoue au démarrage avec une erreur de version Java | JDK trop récent ou trop ancien | Utilisez un JDK 17 ou 21 (`JAVA_HOME`) |
| `Failed to install the following SDK components… licenses` | Licences Android non acceptées | `sdkmanager --licenses` |
| L'émulateur ne démarre pas | Mauvaise architecture d'image système ou accélération absente | `arm64-v8a` sur Mac Apple Silicon, `x86_64` ailleurs ; KVM sous Linux |
| `command not found: node` dans Claude Code mais pas dans votre terminal | Le gestionnaire de versions n'est chargé que dans les shells interactifs | Initialisez `fnm`/`nvm` dans `~/.zshrc`/`~/.zprofile` |
