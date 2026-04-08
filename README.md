[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)

# Firebase Crashlytics, iOS Swift

Application iOS Swift de démonstration pour la formation Firebase Crashlytics.

## Fonctionnalités

- **Custom Keys** : attacher des métadonnées aux crash reports
- **User Identifier** : relier les crashs aux sessions utilisateur
- **Custom Logs** : journalisation contextuelle (limite de 64 kB par session)
- **Analytics Breadcrumbs** : screen_view et événements custom
- **Non-Fatal Exceptions** : enregistrer les erreurs gérées
- **Force Crash** : 5 types de crashs différents pour tester
- **Cloud Function** : alertes Slack automatiques sur les nouveaux crashs fatals

## Setup

1. Créer un projet Firebase sur [console.firebase.google.com](https://console.firebase.google.com)
2. Enregistrer une app iOS et télécharger `GoogleService-Info.plist`
3. Remplacer le fichier `GoogleService-Info.plist` existant par le vôtre
4. Ouvrir `formation-crashlytics.xcodeproj` dans Xcode
5. Builder et lancer sur un appareil physique (Crashlytics nécessite un device réel)

### Cloud Function (optionnel)

```bash
cd functions
npm install
# Configurer le token Slack Bot
firebase functions:secrets:set SLACK_TOKEN
# Déployer
firebase deploy --only functions
```

## Ressources

- Google Analytics for Firebase avec iOS Swift : https://github.com/edgeangel/firebase-ios-swift
- Google Analytics for Firebase avec Android Kotlin : https://github.com/edgeangel/firebase-android-kotlin
- Documentation Firebase Crashlytics : https://firebase.google.com/docs/crashlytics

## Contact

hello@edgeangel.co

## Licence

Le contenu de ce repository est distribué sous licence GPL-3.0. Voir [LICENSE](LICENSE) pour plus d'informations.
