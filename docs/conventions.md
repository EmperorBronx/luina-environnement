# Conventions

- Skills et agents rédigés en français.
- Une approche principale par défaut, sans multiplier les variantes ni poser de questions superflues.
- Sortie orientée code compilable et prêt à intégrer (Xcode, Swift Package Manager, Android Studio, Gradle, Node.js).
- Aucun résultat de build, de test ou de mesure n'est annoncé sans avoir été observé.

## Convention de nommage

Chaque skill est un dossier `.claude/skills/job-techno-xxx/` contenant un `SKILL.md`. Le nom du dossier suit le format `job-techno-xxx`, et c'est ce nom que l'on passe à l'outil `Skill` :

- **job** : le métier (`developer`, `designer`, `manager`, `tester`, `security`, `project-tracker`)
- **techno** : la technologie ou la cible (`swift`, `android`, `nodejs`, `database`, `mobile`, `web`, `ios`, `notion`, `front` pour une skill commune au web, à Android et à iOS, comme `developer-front-cache`)
  Pour Node.js, le sujet est préfixé par `back` ou `front` (`developer-nodejs-back-api`, `developer-nodejs-front-ui`).
- **xxx** : le sujet de la skill (`architect`, `model`, `network`, `test`…)
