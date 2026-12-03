# Skills

## Règles transverses

Deux règles sont inscrites dans les skills concernées :

- **Aucun texte en dur dans le code client.** Les textes affichés à l'utilisateur (libellés, placeholders, alertes, messages d'erreur, textes d'accessibilité) vivent dans des fichiers localisables à part : String Catalog `Localizable.xcstrings` (iOS), `res/values/strings.xml` (Android), fichiers de traduction par langue (web). Exceptions : identifiants techniques, clés, journaux. Skills concernées : `developer-swift-ui-ios`, `developer-swift-6-ios`, `developer-swift-html-to-ui`, `developer-android-jetpack-compose`, `developer-android-kotlin`, `developer-android-html-to-ui`, `developer-nodejs-front-ui`, `developer-nodejs-front-typescript`, `developer-nodejs-front-html-to-ui`.
- **Règles métiers et données côté serveur, quand c'est possible.** Les clients iOS, Android et web se limitent à l'affichage et à la saisie ; le découpage des tâches (`manager-functionnal-tasks`) confie les règles métiers, validations, calculs et stockage à la base de données et au backend. Toute exception côté client est justifiée et la validation serveur est maintenue.

- **Cache local d'abord, quand c'est possible.** Les clients stockent les données reçues en local et affichent le cache en attendant le résultat des requêtes ; en cas d'échec réseau, le cache reste affiché avec l'erreur signalée. Aucune donnée sensible en cache sans protection. Skills concernées : `developer-front-cache` (base locale persistante), `developer-swift-6-network`, `developer-android-network`, `developer-nodejs-front-api-client`, ainsi que `manager-functionnal-tasks` pour le découpage et les critères d'acceptation.

## Développeur Swift / iOS

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`developer-swift-architect`](../.claude/skills/developer-swift-architect/SKILL.md) | `choosing-swift-architecture` | `/swift-archi` | Choisit, compare et combine des architectures Swift (MVVM, TCA, Clean, modularisation SPM…). |
| [`developer-swift-ui-ios`](../.claude/skills/developer-swift-ui-ios/SKILL.md) | `swiftui-ios-developer` | `/swiftui-view`, `/swiftui-refactor` | Produit, refactorise et audite du code SwiftUI : vues, état, navigation, accessibilité, `#Preview`. |
| [`developer-swift-6-ios`](../.claude/skills/developer-swift-6-ios/SKILL.md) | `writing-swift-6-code` | `/swift6` | Écrit et migre du code Swift 6 sûr en concurrence : `Sendable`, `actor`, `@MainActor`, typed throws. |
| [`developer-swift-6-model`](../.claude/skills/developer-swift-6-model/SKILL.md) | `building-swift6-ios-models` | `/swift6-model` | Couche modèle : entités, DTO, SwiftData, invariants, mappers. |
| [`developer-swift-6-network`](../.claude/skills/developer-swift-6-network/SKILL.md) | `building-swift6-network-layer` | `/swift6-network` | Couche réseau Swift 6 : `URLSession`, erreurs HTTP typées, auth, protocoles injectables. |
| [`developer-swift-params`](../.claude/skills/developer-swift-params/SKILL.md) | `managing-swift-app-settings-and-schemas` | `/swift-settings-schema` | Paramètres, configuration, Keychain, schémas versionnés et migrations. |
| [`developer-swift-ui-animations`](../.claude/skills/developer-swift-ui-animations/SKILL.md) | `building-swiftui-animations` | `/swiftui-anim` | Animations SwiftUI conformes aux HIG, avec prise en charge de Reduce Motion. |
| [`developer-swift-html-to-ui`](../.claude/skills/developer-swift-html-to-ui/SKILL.md) | `converting-html-design-to-swiftui` | `/html-to-swiftui` | Convertit un design HTML/CSS en vue SwiftUI modulaire et accessible. |
| [`developer-swift-test`](../.claude/skills/developer-swift-test/SKILL.md) | `ensuring-swift-quality-performance-and-apple-ecosystem` | `/apple-qa-release` | Tests SwiftTesting/XCTest, diagnostic de performance, HIG/accessibilité, Xcode et distribution. |
| [`developer-swift-delivery`](../.claude/skills/developer-swift-delivery/SKILL.md) | `delivering-ios-apps-to-testflight-and-app-store` | `/swift-delivery` | Signature, CI/CD, TestFlight, soumission App Store, déploiement progressif. |
| [`developer-swift-library-skill-builder`](../.claude/skills/developer-swift-library-skill-builder/SKILL.md) | `building-swift-library-skills` | `/swift-lib-skill` | Crée la skill d'une bibliothèque native Apple à partir de sa documentation officielle (`developer-swift-lib-<nom>`) et la propage aux agents, skills et docs. Utilisée par les agents `developer-swift-libs-<type>`. Les skills `developer-swift-lib-*` sont ajoutées à ce tableau au fur et à mesure. |
| [`developer-swift-lib-mapkit`](../.claude/skills/developer-swift-lib-mapkit/SKILL.md) | `using-mapkit-in-swift` | `/swift-mapkit` | MapKit (et CoreLocation) en Swift 6 : carte SwiftUI, annotations, recherche de lieux, itinéraires, permission de localisation. |
| [`developer-swift-lib-swiftdata`](../.claude/skills/developer-swift-lib-swiftdata/SKILL.md) | `using-swiftdata-in-swift` | `/swift-swiftdata` | Persistance locale SwiftData en Swift 6 : `@Model`, `ModelContainer`, `@Query`, `#Predicate`, `ModelActor`, migrations, CloudKit. |
| [`developer-swift-lib-corelocation`](../.claude/skills/developer-swift-lib-corelocation/SKILL.md) | `using-corelocation-in-swift` | `/swift-corelocation` | CoreLocation en Swift 6 : autorisations, `CLLocationUpdate.liveUpdates`, surveillance de régions, précision réduite. |
| [`developer-swift-lib-storekit`](../.claude/skills/developer-swift-lib-storekit/SKILL.md) | `using-storekit-in-swift` | `/swift-storekit` | StoreKit 2 en Swift 6 : produits, achats, `Transaction.updates`, abonnements, restauration, vues StoreKit SwiftUI. |
| [`developer-swift-lib-usernotifications`](../.claude/skills/developer-swift-lib-usernotifications/SKILL.md) | `using-usernotifications-in-swift` | `/swift-notifications` | UserNotifications en Swift 6 : autorisation, notifications locales, présentation au premier plan, catégories, push. |
| [`developer-swift-lib-authenticationservices`](../.claude/skills/developer-swift-lib-authenticationservices/SKILL.md) | `using-authenticationservices-in-swift` | `/swift-auth-services` | AuthenticationServices en Swift 6 : Sign in with Apple, passkeys, sessions web d'authentification. |
| [`developer-swift-lib-localauthentication`](../.claude/skills/developer-swift-lib-localauthentication/SKILL.md) | `using-localauthentication-in-swift` | `/swift-local-auth` | LocalAuthentication en Swift 6 : `LAContext`, Face ID/Touch ID, gestion de `LAError`. |
| [`developer-swift-lib-cryptokit`](../.claude/skills/developer-swift-lib-cryptokit/SKILL.md) | `using-cryptokit-in-swift` | `/swift-cryptokit` | CryptoKit en Swift 6 : hachage, HMAC, chiffrement AES-GCM/ChaChaPoly, signatures, Secure Enclave. |
| [`developer-swift-lib-backgroundtasks`](../.claude/skills/developer-swift-lib-backgroundtasks/SKILL.md) | `using-backgroundtasks-in-swift` | `/swift-background-tasks` | BackgroundTasks en Swift 6 : `BGTaskScheduler`, rafraîchissement et traitement en arrière-plan, expiration. |
| [`developer-swift-lib-widgetkit`](../.claude/skills/developer-swift-lib-widgetkit/SKILL.md) | `using-widgetkit-in-swift` | `/swift-widgetkit` | WidgetKit (et ActivityKit) en Swift 6 : widgets, timelines, budget de rechargement, Live Activities. Cache partagé et états : voir `designer-mobile-widgets`. |
| [`developer-swift-lib-charts`](../.claude/skills/developer-swift-lib-charts/SKILL.md) | `using-swift-charts-in-swift` | `/swift-charts` | Swift Charts en Swift 6 : `Chart`, marques, axes, sélection, défilement, accessibilité. |
| [`developer-swift-lib-photosui`](../.claude/skills/developer-swift-lib-photosui/SKILL.md) | `using-photosui-in-swift` | `/swift-photosui` | PhotosUI en Swift 6 : `PhotosPicker`, filtres, chargement via `Transferable`. |
| [`developer-swift-lib-appintents`](../.claude/skills/developer-swift-lib-appintents/SKILL.md) | `using-appintents-in-swift` | `/swift-appintents` | App Intents en Swift 6 : intents, entités, raccourcis, Siri/Spotlight, intents de configuration de widget. |
| [`developer-swift-lib-avfoundation`](../.claude/skills/developer-swift-lib-avfoundation/SKILL.md) | `using-avfoundation-in-swift` | `/swift-avfoundation` | AVFoundation en Swift 6 : capture caméra/micro, `AVCaptureSession`, permissions, `AVAudioSession`, lecture et export. |
| [`developer-swift-lib-activitykit`](../.claude/skills/developer-swift-lib-activitykit/SKILL.md) | `using-activitykit-in-swift` | `/swift-activitykit` | ActivityKit en Swift 6 : cycle de vie des Live Activities, `ActivityContent`, jetons et notifications push ActivityKit. |
| [`developer-swift-lib-keychain`](../.claude/skills/developer-swift-lib-keychain/SKILL.md) | `using-keychain-in-swift` | `/swift-keychain` | Keychain (Security) en Swift 6 : `SecItem*`, accessibilité `ThisDeviceOnly`, groupes d'accès, wrapper `Sendable`. |
| [`developer-swift-lib-cloudkit`](../.claude/skills/developer-swift-lib-cloudkit/SKILL.md) | `using-cloudkit-in-swift` | `/swift-cloudkit` | CloudKit en Swift 6 : conteneurs, `CKRecord`, `CKSyncEngine`, abonnements, partage, `CKError`. |
| [`developer-swift-lib-network`](../.claude/skills/developer-swift-lib-network/SKILL.md) | `using-network-in-swift` | `/swift-network` | Network en Swift 6 : `NWPathMonitor`, état hors ligne, réseau payant/limité, `NWConnection`, `NetworkConnection` (iOS 26). |
| [`developer-swift-lib-webkit`](../.claude/skills/developer-swift-lib-webkit/SKILL.md) | `using-webkit-in-swift` | `/swift-webkit` | WebKit en Swift 6 : `WebView`/`WebPage` SwiftUI (iOS 26), `WKWebView`, navigation, pont JavaScript, sécurité. |
| [`developer-swift-lib-healthkit`](../.claude/skills/developer-swift-lib-healthkit/SKILL.md) | `using-healthkit-in-swift` | `/swift-healthkit` | HealthKit en Swift 6 : autorisations, requêtes `async`, écriture, livraison en arrière-plan, confidentialité. |
| [`developer-swift-lib-passkit`](../.claude/skills/developer-swift-lib-passkit/SKILL.md) | `using-passkit-in-swift` | `/swift-passkit` | PassKit en Swift 6 : Apple Pay (`PKPaymentRequest`, `PayWithApplePayButton`), jeton envoyé au serveur, ajout au Wallet. |
| [`developer-swift-lib-corebluetooth`](../.claude/skills/developer-swift-lib-corebluetooth/SKILL.md) | `using-corebluetooth-in-swift` | `/swift-corebluetooth` | Core Bluetooth en Swift 6 : central/périphérique, scan, connexion, restauration d'état, permissions. |
| [`developer-swift-lib-coremotion`](../.claude/skills/developer-swift-lib-coremotion/SKILL.md) | `using-coremotion-in-swift` | `/swift-coremotion` | Core Motion en Swift 6 : `CMMotionManager`, `CMPedometer`, activité, flux `AsyncStream`. |
| [`developer-swift-lib-corehaptics`](../.claude/skills/developer-swift-lib-corehaptics/SKILL.md) | `using-corehaptics-in-swift` | `/swift-corehaptics` | Core Haptics en Swift 6 : `CHHapticEngine`, motifs, capacités, `sensoryFeedback` SwiftUI. |
| [`developer-swift-lib-tipkit`](../.claude/skills/developer-swift-lib-tipkit/SKILL.md) | `using-tipkit-in-swift` | `/swift-tipkit` | TipKit en Swift 6 : `Tip`, `Tips.configure`, `TipView`/`popoverTip`, règles, tests. |
| [`developer-swift-lib-eventkit`](../.claude/skills/developer-swift-lib-eventkit/SKILL.md) | `using-eventkit-in-swift` | `/swift-eventkit` | EventKit en Swift 6 : accès complet ou écriture seule (iOS 17), événements, rappels, UI système. |
| [`developer-swift-lib-contacts`](../.claude/skills/developer-swift-lib-contacts/SKILL.md) | `using-contacts-in-swift` | `/swift-contacts` | Contacts en Swift 6 : `CNContactStore`, accès limité iOS 18, `keysToFetch`, sélecteur sans permission. |
| [`developer-swift-lib-pdfkit`](../.claude/skills/developer-swift-lib-pdfkit/SKILL.md) | `using-pdfkit-in-swift` | `/swift-pdfkit` | PDFKit en Swift 6 : `PDFView` dans SwiftUI, `PDFDocument`, recherche, annotations, déverrouillage. |
| [`developer-swift-lib-avkit`](../.claude/skills/developer-swift-lib-avkit/SKILL.md) | `using-avkit-in-swift` | `/swift-avkit` | AVKit en Swift 6 : `VideoPlayer`, `AVPlayerViewController`, Picture in Picture, AirPlay. |
| [`developer-swift-lib-safariservices`](../.claude/skills/developer-swift-lib-safariservices/SKILL.md) | `using-safariservices-in-swift` | `/swift-safariservices` | SafariServices en Swift 6 : `SFSafariViewController` dans SwiftUI, pré-chargement, alternatives. |
| [`developer-swift-lib-coreml`](../.claude/skills/developer-swift-lib-coreml/SKILL.md) | `using-coreml-in-swift` | `/swift-coreml` | Core ML en Swift 6 : chargement `async`, `MLModelConfiguration`, prédictions, intégration Vision. |
| [`developer-swift-lib-vision`](../.claude/skills/developer-swift-lib-vision/SKILL.md) | `using-vision-in-swift` | `/swift-vision` | Vision en Swift 6 : `RecognizeTextRequest`/`VNRecognizeTextRequest`, codes-barres, documents, Core ML. |
| [`developer-swift-lib-naturallanguage`](../.claude/skills/developer-swift-lib-naturallanguage/SKILL.md) | `using-naturallanguage-in-swift` | `/swift-naturallanguage` | Natural Language en Swift 6 : `NLLanguageRecognizer`, `NLTokenizer`, `NLTagger`, embeddings. |
| [`developer-swift-lib-speech`](../.claude/skills/developer-swift-lib-speech/SKILL.md) | `using-speech-in-swift` | `/swift-speech` | Speech en Swift 6 : `SFSpeechRecognizer`, `SpeechAnalyzer`/`SpeechTranscriber` (iOS 26), permissions. |
| [`developer-swift-lib-foundationmodels`](../.claude/skills/developer-swift-lib-foundationmodels/SKILL.md) | `using-foundationmodels-in-swift` | `/swift-foundationmodels` | Foundation Models en Swift 6 : `SystemLanguageModel`, `LanguageModelSession`, `@Generable`, outils, disponibilité. |
| [`developer-swift-lib-weatherkit`](../.claude/skills/developer-swift-lib-weatherkit/SKILL.md) | `using-weatherkit-in-swift` | `/swift-weatherkit` | WeatherKit en Swift 6 : `WeatherService`, requêtes typées, attribution obligatoire, entitlement. |
| [`developer-swift-lib-arkit-realitykit`](../.claude/skills/developer-swift-lib-arkit-realitykit/SKILL.md) | `using-arkit-realitykit-in-swift` | `/swift-arkit-realitykit` | ARKit et RealityKit en Swift 6 : `RealityView` (iOS 18), `ARView`, entités ; SceneKit déprécié iOS 26. |
| [`developer-swift-lib-spritekit`](../.claude/skills/developer-swift-lib-spritekit/SKILL.md) | `using-spritekit-in-swift` | `/swift-spritekit` | SpriteKit en Swift 6 : `SpriteView`, `SKScene`, actions, physique. |
| [`developer-swift-lib-coreimage`](../.claude/skills/developer-swift-lib-coreimage/SKILL.md) | `using-coreimage-in-swift` | `/swift-coreimage` | Core Image en Swift 6 : `CIImage`, `CIContext` partagé, filtres intégrés, rendu. |
| [`developer-swift-lib-devicecheck`](../.claude/skills/developer-swift-lib-devicecheck/SKILL.md) | `using-devicecheck-in-swift` | `/swift-devicecheck` | DeviceCheck en Swift 6 : App Attest (clé, attestation, assertion), `DCDevice`, vérification côté serveur. |
| [`developer-swift-lib-messageui`](../.claude/skills/developer-swift-lib-messageui/SKILL.md) | `using-messageui-in-swift` | `/swift-messageui` | MessageUI en Swift 6 : `MFMailComposeViewController`, `MFMessageComposeViewController`, repli `ShareLink`. |
| [`developer-swift-lib-translation`](../.claude/skills/developer-swift-lib-translation/SKILL.md) | `using-translation-in-swift` | `/swift-translation` | Translation en Swift 6 : `translationPresentation`, `translationTask`, `LanguageAvailability`. |
| [`developer-swift-lib-multipeerconnectivity`](../.claude/skills/developer-swift-lib-multipeerconnectivity/SKILL.md) | `using-multipeerconnectivity-in-swift` | `/swift-multipeer` | Multipeer Connectivity en Swift 6 : `MCSession`, annonce/découverte, chiffrement, permission réseau local. |
| [`developer-swift-lib-coredata`](../.claude/skills/developer-swift-lib-coredata/SKILL.md) | `using-coredata-in-swift` | `/swift-coredata` | Core Data en Swift 6 : `NSPersistentContainer`, contextes, `NSManagedObjectID`, migrations ; SwiftData pour le neuf. |
| [`developer-swift-manager`](../.claude/skills/developer-swift-manager/SKILL.md) | `selecting-swift-development-skills` | `/select-swift-skill` | Aiguille une demande Swift vers la bonne skill. |

## Développeur macOS

Utilisées par l'agent `developer-macos`, en complément des skills Swift partagées ci-dessus.

| Dossier | Nom de la skill | Commande | Rôle |
|---|---|---|---|
| [`developer-macos-manager`](../.claude/skills/developer-macos-manager/SKILL.md) | `selecting-macos-development-skills` | `/select-macos-skill` | Aiguille vers la bonne skill macOS et les skills Swift partagées à combiner. |
| [`developer-macos-ui`](../.claude/skills/developer-macos-ui/SKILL.md) | `building-swiftui-macos-apps` | `/macos-ui` | Scènes, fenêtres multiples, menus et raccourcis, barre latérale, inspecteur, tableaux, Réglages, barre de menus. |
| [`developer-macos-appkit`](../.claude/skills/developer-macos-appkit/SKILL.md) | `bridging-appkit-in-macos` | `/macos-appkit` | Pont SwiftUI ↔ AppKit : `NSViewRepresentable`, `NSWindow`, `NSTableView`, `NSDocument`, répondeurs. |
| [`developer-macos-system`](../.claude/skills/developer-macos-system/SKILL.md) | `integrating-macos-system-features` | `/macos-system` | Sandbox, entitlements, bookmarks, TCC, `SMAppService`, XPC, extensions, Keychain Mac. |
| [`developer-macos-test`](../.claude/skills/developer-macos-test/SKILL.md) | `ensuring-macos-quality-and-hig` | `/macos-qa` | Tests macOS, accessibilité clavier/VoiceOver, HIG Mac, Instruments, diagnostics. |
| [`developer-macos-delivery`](../.claude/skills/developer-macos-delivery/SKILL.md) | `delivering-macos-apps` | `/macos-delivery` | Signature, notarisation, DMG/PKG, Sparkle, Mac App Store, CI/CD. |

## Développeur Android / Kotlin

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`developer-android-architect`](../.claude/skills/developer-android-architect/SKILL.md) | `choosing-android-architecture` | `/android-arch` | Choisit, compare et combine des architectures Android (MVVM, MVI, Clean, multi-module Gradle, Hilt…). |
| [`developer-android-jetpack-compose`](../.claude/skills/developer-android-jetpack-compose/SKILL.md) | `building-jetpack-compose-screens` | `/compose-screen`, `/compose-refactor` | Écrans et composants Jetpack Compose : état, `ViewModel`, accessibilité, `@Preview`. |
| [`developer-android-kotlin`](../.claude/skills/developer-android-kotlin/SKILL.md) | `writing-idiomatic-kotlin-code` | `/kotlin-code` | Kotlin idiomatique : coroutines, `StateFlow`/`SharedFlow`, annulation structurée, erreurs `sealed`. |
| [`developer-android-model`](../.claude/skills/developer-android-model/SKILL.md) | `building-android-models` | `/android-model` | Couche modèle : `data class` immuables, DTO, Room/DataStore, mappers. |
| [`developer-android-network`](../.claude/skills/developer-android-network/SKILL.md) | `building-android-network-layer` | `/android-network` | Couche réseau : Retrofit/Ktor/OkHttp, erreurs typées, auth, pagination. |
| [`developer-android-params`](../.claude/skills/developer-android-params/SKILL.md) | `managing-android-app-settings-and-schemas` | `/android-settings-schema` | Paramètres DataStore, flavors, secrets Keystore, migrations Room. |
| [`developer-android-ui-animations`](../.claude/skills/developer-android-ui-animations/SKILL.md) | `building-jetpack-compose-animations` | `/compose-anim` | Animations Compose conformes à Material 3, avec réduction d'animations. |
| [`developer-android-html-to-ui`](../.claude/skills/developer-android-html-to-ui/SKILL.md) | `converting-html-design-to-jetpack-compose` | `/html-to-compose` | Convertit un design HTML/CSS en composable Jetpack Compose. |
| [`developer-android-test`](../.claude/skills/developer-android-test/SKILL.md) | `ensuring-android-quality-performance-and-google-ecosystem` | `/android-qa-release` | Tests JUnit/Compose, diagnostic Profiler, Material 3/TalkBack, Gradle et Google Play. |
| [`developer-android-delivery`](../.claude/skills/developer-android-delivery/SKILL.md) | `delivering-android-apps-to-google-play` | `/android-delivery` | Signature, AAB, CI/CD, pistes Google Play, déploiement par étapes. |
| [`developer-android-library-skill-builder`](../.claude/skills/developer-android-library-skill-builder/SKILL.md) | `building-android-library-skills` | `/android-lib-skill` | Crée la skill d'une bibliothèque Android officielle à partir de sa documentation (`developer-android-lib-<nom>`) et la propage aux agents, skills et docs. Utilisée par les agents `developer-android-libs-<type>` (security, data, media, intelligence, device, system, commerce-health). Les skills `developer-android-lib-*` sont ajoutées à ce tableau au fur et à mesure. |
| [`developer-android-lib-shortcuts`](../.claude/skills/developer-android-lib-shortcuts/SKILL.md) | `using-shortcuts-in-android` | `/android-shortcuts` | Raccourcis d'application (`ShortcutManagerCompat`) : statiques, dynamiques, épinglés, App Actions. Équivalent Android de `developer-swift-lib-appintents`. |
| [`developer-android-lib-credentials`](../.claude/skills/developer-android-lib-credentials/SKILL.md) | `using-credential-manager-in-android` | `/android-credentials` | Credential Manager : passkeys, mots de passe, Sign in with Google, Digital Asset Links, déconnexion. Équivalent Android de `developer-swift-lib-authenticationservices`. |
| [`developer-android-lib-workmanager`](../.claude/skills/developer-android-lib-workmanager/SKILL.md) | `using-workmanager-in-android` | `/android-workmanager` | WorkManager : `CoroutineWorker`, travaux uniques/périodiques, contraintes, reprise, suivi par `Flow`. Équivalent Android de `developer-swift-lib-backgroundtasks`. |
| [`developer-android-lib-play-services-location`](../.claude/skills/developer-android-lib-play-services-location/SKILL.md) | `using-play-services-location-in-android` | `/android-location` | Play Services Location : `FusedLocationProviderClient`, permissions, mises à jour en `Flow`, geofencing. Équivalent Android de `developer-swift-lib-corelocation`. |
| [`developer-android-lib-keystore`](../.claude/skills/developer-android-lib-keystore/SKILL.md) | `using-android-keystore-in-android` | `/android-keystore` | Android Keystore : clés matérielles, AES-GCM, clés protégées par authentification, abandon de `security-crypto`. Équivalent Android de `developer-swift-lib-cryptokit`. |
| [`developer-android-lib-biometric`](../.claude/skills/developer-android-lib-biometric/SKILL.md) | `using-biometric-in-android` | `/android-biometric` | AndroidX Biometric : `BiometricManager`, `BiometricPrompt`, `CryptoObject` lié au Keystore. Équivalent Android de `developer-swift-lib-localauthentication`. |
| [`developer-android-lib-maps-compose`](../.claude/skills/developer-android-lib-maps-compose/SKILL.md) | `using-maps-compose-in-android` | `/android-maps` | Maps Compose et Maps SDK : `GoogleMap`, caméra, marqueurs, clustering, clé d'API via Secrets Gradle Plugin. Équivalent Android de `developer-swift-lib-mapkit`. |
| [`developer-android-lib-photo-picker`](../.claude/skills/developer-android-lib-photo-picker/SKILL.md) | `using-photo-picker-in-android` | `/android-photo-picker` | Photo Picker (`androidx.activity`) : `PickVisualMedia`, sélection multiple, rétroportage, accès persistant, sans permission de stockage. Équivalent Android de `developer-swift-lib-photosui`. |
| [`developer-android-lib-play-billing`](../.claude/skills/developer-android-lib-play-billing/SKILL.md) | `using-play-billing-in-android` | `/android-play-billing` | Play Billing Library : `BillingClient`, produits, achats, acknowledge/consume, vérification serveur. Équivalent Android de `developer-swift-lib-storekit`. |
| [`developer-android-lib-room`](../.claude/skills/developer-android-lib-room/SKILL.md) | `using-room-in-android` | `/android-room` | Room (KSP) : entités, DAO en `Flow`, migrations, cache local ; choix Room 2.x / Room 3 à valider. Équivalent Android de `developer-swift-lib-swiftdata`. |
| [`developer-android-lib-notifications`](../.claude/skills/developer-android-lib-notifications/SKILL.md) | `using-notifications-in-android` | `/android-notifications` | Notifications locales : `NotificationCompat`, canaux, permission `POST_NOTIFICATIONS`, `PendingIntent` ; FCM signalé seulement. Équivalent Android de `developer-swift-lib-usernotifications`. |
| [`developer-android-lib-glance`](../.claude/skills/developer-android-lib-glance/SKILL.md) | `using-glance-in-android` | `/android-glance` | Jetpack Glance : widgets d'écran d'accueil, `SizeMode`, actions, mises à jour avec WorkManager. Équivalent Android de `developer-swift-lib-widgetkit`. Cache partagé et états : voir `designer-mobile-widgets`. |
| [`developer-android-lib-camerax`](../.claude/skills/developer-android-lib-camerax/SKILL.md) | `using-camerax-in-android` | `/android-camerax` | CameraX : `ProcessCameraProvider`, `Preview`, `ImageCapture`, `CameraXViewfinder` Compose, permission `CAMERA`. Équivalent Android de AVFoundation (caméra). |
| [`developer-android-lib-live-updates`](../.claude/skills/developer-android-lib-live-updates/SKILL.md) | `using-live-updates-in-android` | `/android-live-updates` | Live Updates Android 16 : notifications promues, `POST_PROMOTED_NOTIFICATIONS`, `setRequestPromotedOngoing`, puce de statut. Équivalent Android de ActivityKit. |
| [`developer-android-lib-connectivity`](../.claude/skills/developer-android-lib-connectivity/SKILL.md) | `using-connectivity-in-android` | `/android-connectivity` | ConnectivityManager : `NetworkCallback`, `NET_CAPABILITY_VALIDATED`, exposition en `Flow`, mode hors ligne. Équivalent Android de Network / NWPathMonitor. |
| [`developer-android-lib-webview`](../.claude/skills/developer-android-lib-webview/SKILL.md) | `using-webview-in-android` | `/android-webview` | WebView et `androidx.webkit` : navigation contrôlée, pont JS, état, mémoire, sécurité. Équivalent Android de WebKit. |
| [`developer-android-lib-custom-tabs`](../.claude/skills/developer-android-lib-custom-tabs/SKILL.md) | `using-custom-tabs-in-android` | `/android-custom-tabs` | Custom Tabs et Auth Tab (`androidx.browser`) : `CustomTabsIntent`, repli, redirections. Équivalent Android de SafariServices. |
| [`developer-android-lib-health-connect`](../.claude/skills/developer-android-lib-health-connect/SKILL.md) | `using-health-connect-in-android` | `/android-health-connect` | Health Connect : permissions santé, lecture/écriture/agrégation, déclaration Play. Équivalent Android de HealthKit. |
| [`developer-android-lib-google-wallet`](../.claude/skills/developer-android-lib-google-wallet/SKILL.md) | `using-google-wallet-in-android` | `/android-google-wallet` | Google Wallet : `PayClient`, `savePassesJwt`, bouton, JWT signé côté serveur. Équivalent Android de PassKit. |
| [`developer-android-lib-bluetooth-le`](../.claude/skills/developer-android-lib-bluetooth-le/SKILL.md) | `using-bluetooth-le-in-android` | `/android-bluetooth-le` | Bluetooth LE et CDM : permissions par version, GATT, appairage sans localisation. Équivalent Android de CoreBluetooth. |
| [`developer-android-lib-sensors`](../.claude/skills/developer-android-lib-sensors/SKILL.md) | `using-sensors-in-android` | `/android-sensors` | SensorManager et Activity Recognition : écoute, limitation 200 Hz, `ACTIVITY_RECOGNITION`. Équivalent Android de CoreMotion. |
| [`developer-android-lib-haptics`](../.claude/skills/developer-android-lib-haptics/SKILL.md) | `using-haptics-in-android` | `/android-haptics` | Haptique : `LocalHapticFeedback`, `HapticFeedbackType`, `VibrationEffect`, repli. Équivalent Android de CoreHaptics. |
| [`developer-android-lib-device-providers`](../.claude/skills/developer-android-lib-device-providers/SKILL.md) | `using-device-providers-in-android` | `/android-device-providers` | Calendar et Contacts Provider : permissions, intents sans permission, requêtes en coroutines. Équivalent Android de EventKit + Contacts. |
| [`developer-android-lib-pdf`](../.claude/skills/developer-android-lib-pdf/SKILL.md) | `using-pdf-in-android` | `/android-pdf` | PDF : `androidx.pdf` (bêta), `PdfViewer`, `PdfRenderer`, documents non fiables. Équivalent Android de PDFKit. |
| [`developer-android-lib-backup-blockstore`](../.claude/skills/developer-android-lib-backup-blockstore/SKILL.md) | `using-backup-and-blockstore-in-android` | `/android-backup` | Auto Backup (`dataExtractionRules`), Block Store ; pas d'équivalent CloudKit, synchro côté serveur. Équivalent Android de CloudKit / iCloud (partiel). |
| [`developer-android-lib-ml-kit`](../.claude/skills/developer-android-lib-ml-kit/SKILL.md) | `using-ml-kit-in-android` | `/android-ml-kit` | ML Kit (texte, codes, document, traduction) et `SpeechRecognizer`. Équivalent Android de Vision, NaturalLanguage, Speech, Translation. |
| [`developer-android-lib-litert-genai`](../.claude/skills/developer-android-lib-litert-genai/SKILL.md) | `using-litert-and-genai-in-android` | `/android-litert-genai` | LiteRT et ML Kit GenAI (Gemini Nano/AICore) : inférence locale, repli obligatoire. Équivalent Android de CoreML, FoundationModels. |
| [`developer-android-lib-arcore`](../.claude/skills/developer-android-lib-arcore/SKILL.md) | `using-arcore-in-android` | `/android-arcore` | ARCore et ARCore for Jetpack XR : disponibilité, session, limites mobiles. Équivalent Android de ARKit / RealityKit. |
| [`developer-android-lib-play-integrity`](../.claude/skills/developer-android-lib-play-integrity/SKILL.md) | `using-play-integrity-in-android` | `/android-play-integrity` | Play Integrity : requête standard, `requestHash`, vérification serveur. Équivalent Android de DeviceCheck / App Attest. |
| [`developer-android-lib-nearby`](../.claude/skills/developer-android-lib-nearby/SKILL.md) | `using-nearby-in-android` | `/android-nearby` | Nearby Connections : stratégies, permissions de proximité, charges utiles. Équivalent Android de MultipeerConnectivity. |
| [`developer-android-lib-sharing`](../.claude/skills/developer-android-lib-sharing/SKILL.md) | `using-sharing-in-android` | `/android-sharing` | Partage : `ACTION_SEND`, `createChooser`, `FileProvider`, actions Android 14. Équivalent Android de MessageUI / partage. |
| [`developer-android-lib-datastore`](../.claude/skills/developer-android-lib-datastore/SKILL.md) | `using-datastore-in-android` | `/android-datastore` | Jetpack DataStore : Preferences et DataStore typé (JSON/Proto), singleton, corruption, remplacement de `SharedPreferences`. Équivalent Android de `UserDefaults` / `@AppStorage`. |
| [`developer-android-lib-media3`](../.claude/skills/developer-android-lib-media3/SKILL.md) | `using-media3-in-android` | `/android-media3` | Jetpack Media3 : ExoPlayer, `media3-ui-compose`, `MediaSessionService`, lecture audio/vidéo en arrière-plan. Équivalent Android de AVKit / AVFoundation (lecture). |
| [`developer-android-lib-navigation-compose`](../.claude/skills/developer-android-lib-navigation-compose/SKILL.md) | `using-navigation-compose-in-android` | `/android-navigation-compose` | Navigation Compose : `NavHost`, routes typées (Kotlin Serialization), arguments, deep links, pile arrière. Équivalent Android de `NavigationStack`. |
| [`developer-android-manager`](../.claude/skills/developer-android-manager/SKILL.md) | `selecting-android-development-skills` | `/select-android-skill` | Aiguille une demande Android vers la bonne skill. |

Note : `developer-swift-lib-charts` n'a pas d'équivalent officiel Android (décision utilisateur : Compose Canvas ou dépendance tierce) ; aucune skill créée. Autres équivalents Swift sans skill Android dédiée : CoreData → `developer-android-lib-room`, AVKit → `developer-android-lib-media3`, Keychain → `developer-android-lib-keystore` ; TipKit, WeatherKit, SpriteKit/SceneKit, CoreImage : aucun équivalent officiel Android. Décisions utilisateur en attente, jamais adoptées silencieusement : Room 2.8.x (`androidx.room`) ou Room 3.x (`androidx.room3`), Tink (non officiel AndroidX), FCM/Firebase (notifications push), bibliothèque de chargement d'images (Coil/Glide), Charts.

## Développeur base de données

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`developer-database-modeling`](../.claude/skills/developer-database-modeling/SKILL.md) | `modeling-database-schemas` | `/db-model` | Modèle conceptuel, logique et physique, choix du SGBD, contraintes d'intégrité. |
| [`developer-database-sql`](../.claude/skills/developer-database-sql/SKILL.md) | `writing-and-optimizing-sql` | `/db-sql` | Requêtes SQL, plans d'exécution, index, transactions et concurrence. |
| [`developer-database-migrations`](../.claude/skills/developer-database-migrations/SKILL.md) | `managing-database-migrations` | `/db-migrate` | Migrations sans interruption (expand/contract), backfill, seeds. |
| [`developer-database-ops`](../.claude/skills/developer-database-ops/SKILL.md) | `operating-and-securing-databases` | `/db-ops` | Sauvegardes et restauration, accès, réplication, supervision. |
| [`developer-database-delivery`](../.claude/skills/developer-database-delivery/SKILL.md) | `delivering-database-changes` | `/db-delivery` | Migrations en CI/CD, promotion par environnement, répétition, retour arrière. |
| [`developer-database-manager`](../.claude/skills/developer-database-manager/SKILL.md) | `selecting-database-development-skills` | `/select-db-skill` | Aiguille une demande base de données vers la bonne skill. |

## Développeur Node.js back-end

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`developer-nodejs-back-architect`](../.claude/skills/developer-nodejs-back-architect/SKILL.md) | `architecting-nodejs-applications` | `/node-archi` | Architecture backend Node.js : monolithe modulaire, couches, hexagonal, DI, configuration. |
| [`developer-nodejs-back-api`](../.claude/skills/developer-nodejs-back-api/SKILL.md) | `building-nodejs-mobile-api` | `/node-mobile-api` | API Node.js sécurisées pour le mobile et le web : validation, erreurs, auth, contrats JSON. |
| [`developer-nodejs-back-data`](../.claude/skills/developer-nodejs-back-data/SKILL.md) | `building-nodejs-data-layer` | `/node-data` | Accès aux données côté code : ORM, repositories, transactions, erreurs de contrainte (schéma fourni par `developer-database`). |
| [`developer-nodejs-back-test`](../.claude/skills/developer-nodejs-back-test/SKILL.md) | `ensuring-nodejs-backend-quality-and-operations` | `/node-qa-release` | Tests d'API, sécurité, performance, observabilité, Docker et CI/CD. |
| [`developer-nodejs-back-delivery`](../.claude/skills/developer-nodejs-back-delivery/SKILL.md) | `delivering-nodejs-backend-releases` | `/node-delivery` | Docker, CI/CD, stratégie de déploiement, ordre migrations/application, retour arrière. |

## Développeur Node.js front-end (web)

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`developer-nodejs-front-architect`](../.claude/skills/developer-nodejs-front-architect/SKILL.md) | `choosing-web-frontend-architecture` | `/front-archi` | Choisit rendu (SPA/SSR/SSG), framework, état et structure d'une application web. |
| [`developer-nodejs-front-ui`](../.claude/skills/developer-nodejs-front-ui/SKILL.md) | `building-web-frontend-ui` | `/front-ui` | Composants, pages, formulaires, routage et accessibilité (React + TypeScript). |
| [`developer-nodejs-front-typescript`](../.claude/skills/developer-nodejs-front-typescript/SKILL.md) | `writing-strict-typescript-for-web` | `/ts-web` | TypeScript strict : unions, asynchronisme, validation, migration JS → TS. |
| [`developer-front-cache`](../.claude/skills/developer-front-cache/SKILL.md) | `managing-local-cache-database` | `/front-cache` | Base locale persistante servant de cache sur web (IndexedDB/Dexie), Android (Room) et iOS (SwiftData) : cache d'abord puis réseau, migrations, invalidation, purge, sécurité. Commune aux agents `developer-swift`, `developer-android` et `developer-nodejs-front`. |
| [`developer-nodejs-front-api-client`](../.claude/skills/developer-nodejs-front-api-client/SKILL.md) | `building-web-frontend-api-client` | `/front-api-client` | Client d'API typé, authentification, cache et pagination côté navigateur. |
| [`developer-nodejs-front-params`](../.claude/skills/developer-nodejs-front-params/SKILL.md) | `managing-web-frontend-settings-and-config` | `/front-settings` | Variables d'environnement, configuration typée, feature flags, stockage navigateur. |
| [`developer-nodejs-front-ui-animations`](../.claude/skills/developer-nodejs-front-ui-animations/SKILL.md) | `building-web-animations` | `/front-anim` | Animations web performantes avec prise en charge de `prefers-reduced-motion`. |
| [`developer-nodejs-front-html-to-ui`](../.claude/skills/developer-nodejs-front-html-to-ui/SKILL.md) | `converting-html-design-to-web-components` | `/html-to-front` | Convertit une maquette HTML/CSS en composants typés et accessibles. |
| [`developer-nodejs-front-test`](../.claude/skills/developer-nodejs-front-test/SKILL.md) | `ensuring-web-frontend-quality-and-performance` | `/front-qa-release` | Tests Vitest/Testing Library/Playwright, accessibilité, Core Web Vitals, build. |
| [`developer-nodejs-front-delivery`](../.claude/skills/developer-nodejs-front-delivery/SKILL.md) | `delivering-web-frontend-releases` | `/front-delivery` | CI/CD, hébergement, prévisualisations, cache/CDN, en-têtes de sécurité, retour arrière. |

## Node.js (aiguillage) et environnements

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`developer-nodejs-manager`](../.claude/skills/developer-nodejs-manager/SKILL.md) | `selecting-nodejs-development-skills` | `/select-node-skill` | Aiguille une demande Node.js vers la bonne skill, back ou front. |
| [`developer-remote-ssh`](../.claude/skills/developer-remote-ssh/SKILL.md) | `running-developer-tasks-over-ssh` | `/remote-ssh` | Exécution sur un serveur Linux distant en SSH : garde-fous par environnement, tunnels, déploiement. Voir le [guide SSH](ssh-distant.md). |
| [`developer-mobile-env`](../.claude/skills/developer-mobile-env/SKILL.md) | `managing-mobile-and-server-environments` | `/mobile-envs` | Environnements local/dev/staging/prod côté mobile, web et serveur : schémas, flavors, configuration, secrets. |

## Designer

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`designer-ios-design`](../.claude/skills/designer-ios-design/SKILL.md) | `designing-iphone-ios-apps` | `/iphone-design` | Écrans, parcours et composants iPhone selon les Human Interface Guidelines. |
| [`designer-android-design`](../.claude/skills/designer-android-design/SKILL.md) | `designing-android-apps` | `/android-design` | Interfaces et flux Android selon Material Design 3. |
| [`designer-html-web`](../.claude/skills/designer-html-web/SKILL.md) | `creating-html-web-design` | `/html-design` | Designs HTML/CSS responsives, sémantiques et accessibles. |
| [`designer-mobile-ux-flow`](../.claude/skills/designer-mobile-ux-flow/SKILL.md) | `designing-mobile-information-architecture-and-flows` | `/ia-ux-flows` | Architecture d'information, onboarding, recherche, formulaires et tunnels. |
| [`designer-mobile-touch-ergonomics`](../.claude/skills/designer-mobile-touch-ergonomics/SKILL.md) | `designing-mobile-touch-ergonomics` | `/touch-ergonomics` | Zones du pouce, cibles tactiles, Safe Areas, orientation, clavier. |
| [`designer-mobile-accessibility`](../.claude/skills/designer-mobile-accessibility/SKILL.md) | `designing-mobile-accessibility` | `/mobile-a11y` | Accessibilité mobile : contraste, texte dynamique, lecteurs d'écran. |
| [`designer-mobile-widgets`](../.claude/skills/designer-mobile-widgets/SKILL.md) | `designing-mobile-widgets` | `/mobile-widgets` | Widgets iOS et Android : pertinence, tailles, deep links, fraîcheur, états, confidentialité, passation Dev/QA. |
| [`designer-developer-qa`](../.claude/skills/designer-developer-qa/SKILL.md) | `specifying-mobile-prototypes-and-dev-qa-handoff` | `/mobile-handoff` | Spécifications, prototypes et passation Dev/QA avec cas limites. |

## Manager

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`manager-features-into-user-stories`](../.claude/skills/manager-features-into-user-stories/SKILL.md) | `breaking-down-features-into-agent-ready-user-stories` | `/feature-to-stories` | Transforme une fonctionnalité en user stories avec critères d'acceptation. |
| [`manager-functionnal-tasks`](../.claude/skills/manager-functionnal-tasks/SKILL.md) | `decomposing-cross-functional-tasks` | `/decompose-task` | Décompose une tâche complexe en sous-tâches routées vers les bons profils. |
| [`manager-cross-delivery`](../.claude/skills/manager-cross-delivery/SKILL.md) | `managing-cross-functional-project-delivery` | `/pm-delivery` | Séquence la livraison Web + Mobile et anticipe les goulots. |
| [`manager-web-mobile-design`](../.claude/skills/manager-web-mobile-design/SKILL.md) | `managing-web-mobile-design` | `/design-mgmt` | Pilote le design Web/Mobile : ergonomie, flux, états, accessibilité. |
| [`manager-qa-testing`](../.claude/skills/manager-qa-testing/SKILL.md) | `managing-web-mobile-qa-and-testing` | `/qa-mgmt` | Pilote la QA : recette, sévérité, multi-appareils. |
| [`manager-security-audit`](../.claude/skills/manager-security-audit/SKILL.md) | `deciding-and-managing-security-audits` | `/sec-gate` | Décide si un audit de sécurité est nécessaire, le cadre, le planifie et suit les corrections. |
| [`manager-choose-ai-model`](../.claude/skills/manager-choose-ai-model/SKILL.md) | `routing-tasks-to-optimal-ai-models` | `/route-model` | Choisit le niveau de modèle d'IA adapté avant de déléguer une tâche. |
| [`manager-project-tracking`](../.claude/skills/manager-project-tracking/SKILL.md) | `managing-project-tracking` | `/project-tracking` (à confirmer) | Reflète le plan dans Notion : création de l'espace au démarrage du projet, une carte par sous-tâche, statuts, synchronisation par vagues, brief de l'agent `project-tracker`. |

## Cybersécurité

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`security-threat-model`](../.claude/skills/security-threat-model/SKILL.md) | `modeling-security-threats` | `/sec-threat-model` | Modèle de menaces, surface d'attaque, plan d'audit. |
| [`security-mobile-audit`](../.claude/skills/security-mobile-audit/SKILL.md) | `auditing-mobile-app-security` | `/sec-mobile` | Audit des apps iOS et Android (OWASP MASVS). |
| [`security-web-audit`](../.claude/skills/security-web-audit/SKILL.md) | `auditing-web-frontend-security` | `/sec-web` | Audit du front web : XSS, CSP, sessions, secrets de bundle. |
| [`security-api-audit`](../.claude/skills/security-api-audit/SKILL.md) | `auditing-api-and-backend-security` | `/sec-api` | Audit des API et backends Node.js (OWASP API Top 10). |
| [`security-supply-chain`](../.claude/skills/security-supply-chain/SKILL.md) | `auditing-supply-chain-and-secrets` | `/sec-supply-chain` | Dépendances, secrets, CI/CD, conteneurs. |
| [`security-data-privacy`](../.claude/skills/security-data-privacy/SKILL.md) | `auditing-data-security-and-privacy` | `/sec-data` | Bases de données, données personnelles, RGPD. |
| [`security-manager`](../.claude/skills/security-manager/SKILL.md) | `selecting-security-audit-skills` | `/select-sec-skill` | Choisit les audits et consolide les constats. |

## Tester

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`tester-mobile-features`](../.claude/skills/tester-mobile-features/SKILL.md) | `comparing-mobile-app-behavior-to-requirements` | `/compare-spec-behavior` | Compare exigences et comportement observé d'une app mobile. |
| [`tester-mobile-defects`](../.claude/skills/tester-mobile-defects/SKILL.md) | `analyzing-mobile-app-defects` | `/mobile-defect` | Analyse et trie les défauts mobiles (crash, ANR, cycle de vie, réseau, mémoire) avec cause racine. |
| [`tester-mobile-ui-defect`](../.claude/skills/tester-mobile-ui-defect/SKILL.md) | `auditing-mobile-app-ui-flaws` | `/audit-mobile-ui` | Audite les défauts d'interface mobile. |
| [`tester-mobile-ux-defect`](../.claude/skills/tester-mobile-ux-defect/SKILL.md) | `auditing-mobile-app-ux` | `/ux-audit` | Identifie les frictions d'usage mobile. |
| [`tester-web-features`](../.claude/skills/tester-web-features/SKILL.md) | `analyzing-web-app-defects` | `/web-defect` | Analyse et trie les défauts fonctionnels web, avec cause racine. |
| [`tester-web-ui-defect`](../.claude/skills/tester-web-ui-defect/SKILL.md) | `auditing-web-app-ui-flaws` | `/audit-web-ui` | Audite les défauts d'interface web. |
| [`tester-web-ux-defect`](../.claude/skills/tester-web-ux-defect/SKILL.md) | `auditing-web-app-ux` | `/web-ux-audit` | Identifie les frictions d'usage web. |

## Graphe de connaissances (graphify)

Ces skills sont utilisées par l'agent `graphify`, sur décision du manager. Elles renvoient à la skill tierce `graphify` (`.claude/skills/graphify/`, installée par `graphify claude install`, commande `/graphify`), qui ne se modifie pas. Les commandes ci-dessous sont proposées et à confirmer ; aucune ne reprend `/graphify`.

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`graphify-manager`](../.claude/skills/graphify-manager/SKILL.md) | `managing-graphify-knowledge-graph` | `/graphify-manager` (à confirmer) | Aide le manager à décider quand et à quel coût mettre à jour le graphe, et quelle règle inclure dans les briefs. |
| [`graphify-query`](../.claude/skills/graphify-query/SKILL.md) | `querying-graphify-knowledge-graph` | `/graphify-query` (à confirmer) | Interroge le graphe (`query`, `path`, `explain`, `section`) et lit le résultat avant tout grep. |
| [`graphify-update`](../.claude/skills/graphify-update/SKILL.md) | `updating-graphify-knowledge-graph` | `/graphify-update` (à confirmer) | Met à jour ou reconstruit le graphe, avec vérifications et pièges connus (espace dans le chemin). |

## Suivi de projet (Notion)

Ces skills sont utilisées par l'agent `project-tracker`, sur décision du manager (skill `manager-project-tracking`, tableau « Manager »). Elles passent par le serveur MCP `notion` déclaré dans `.mcp.json`. Les commandes ci-dessous sont proposées et à confirmer. Voir le [guide Notion](notion.md).

| Fichier | Skill (`name`) | Commande | Rôle |
|---|---|---|---|
| [`project-tracker-notion-workspace`](../.claude/skills/project-tracker-notion-workspace/SKILL.md) | `creating-notion-project-workspace` | `/notion-workspace` (à confirmer) | Crée une seule fois l'espace Notion du projet : page d'accueil, base « Tâches » et son schéma, vues, vérifications et bloc de configuration. |
| [`project-tracker-notion-tasks`](../.claude/skills/project-tracker-notion-tasks/SKILL.md) | `syncing-tasks-to-notion` | `/notion-tasks` (à confirmer) | Crée une carte par sous-tâche sans doublon, met à jour les statuts avec garde-fous (preuve, validation), ajoute les comptes rendus en commentaires, lit l'état du tableau. |
