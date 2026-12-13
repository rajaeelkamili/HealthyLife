# 🌿 HealthyLife

> Application mobile Flutter de suivi de santé et bien-être personnel

![Flutter](https://img.shields.io/badge/Flutter-3.24+-02569B?style=flat&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.9+-0175C2?style=flat&logo=dart&logoColor=white)
![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS-lightgrey?style=flat)
![License](https://img.shields.io/badge/License-MIT-green?style=flat)

---

## 📱 Aperçu

**HealthyLife** est une application mobile complète permettant de suivre ses habitudes de santé au quotidien : médicaments, rendez-vous médicaux, habitudes saines et statistiques personnelles.

---

## ✨ Fonctionnalités

- 🔐 **Authentification** — Inscription / connexion sécurisée (stockage chiffré)
- 💊 **Médicaments** — Suivi des prises de médicaments avec rappels
- 📅 **Rendez-vous** — Gestion des rendez-vous médicaux
- ✅ **Habitudes** — Suivi de routines santé personnalisées
- 📊 **Statistiques** — Visualisation de la progression via graphiques
- 🔔 **Notifications** — Rappels locaux pour médicaments et habitudes
- ⚙️ **Paramètres** — Personnalisation du profil et de l'application

---

## 🛠️ Stack Technique

| Couche | Technologie |
|---|---|
| Framework | Flutter 3.24+ / Dart 3.9+ |
| Base de données locale | SQLite (`sqflite`) |
| État global | Provider |
| Graphiques | fl_chart |
| Notifications | flutter_local_notifications |
| Stockage sécurisé | flutter_secure_storage |
| Animations | Lottie |
| UI | Google Fonts, flutter_screenutil |

---

## 📁 Structure du projet

```
lib/
├── main.dart
├── models/
│   ├── user.dart
│   ├── habit.dart
│   ├── appointment.dart
│   └── medicine.dart
├── screens/
│   ├── auth/
│   │   ├── login_screen.dart
│   │   └── register_screen.dart
│   ├── home_screen.dart
│   ├── habits_screen.dart
│   ├── appointments_screen.dart
│   ├── medications_screen.dart
│   └── settings_page.dart
├── widgets/
│   ├── habit_card.dart
│   ├── appointment_card.dart
│   ├── medicine_card.dart
│   └── stats_widget.dart
├── services/
│   ├── auth_service.dart
│   └── notification_service.dart
└── utils/
    ├── database_helper.dart
    └── constants.dart
```

---

## 🚀 Installation

### Prérequis

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.24
- Android Studio ou VS Code avec l'extension Flutter

### Étapes

```bash
# 1. Cloner le dépôt
git clone https://github.com/rajaeelkamili/HealthyLife.git
cd HealthyLife

# 2. Installer les dépendances
flutter pub get

# 3. Lancer l'application
flutter run
```

---

## 📸 Screenshots

> ![Login](docs/screenshots/image.png)
![Acceuil](docs/screenshots/image-1.png)
![Mes Habitudes](docs/screenshots/image-3.png)
![Mes Rendez-vous](docs/screenshots/image-4.png)
![Mes Médicaments](docs/screenshots/image-5.png)
---

## 👩‍💻 Auteure

**Rajae El Kamili**   
[GitHub](https://github.com/rajaeelkamili) · [LinkedIn](https://www.linkedin.com/in/rajae-elkamili)

---

## 📄 Licence

Ce projet est sous licence MIT — voir le fichier [LICENSE](LICENSE) pour plus de détails.
