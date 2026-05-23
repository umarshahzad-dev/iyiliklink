# İyilikLink

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Firebase](https://img.shields.io/badge/Firebase-Auth%20%26%20Firestore-FFCA28?logo=firebase&logoColor=black)
![License](https://img.shields.io/badge/License-MIT-green)

A mobile application built with Flutter and Firebase designed to connect volunteers with non-profit organizations. The system isolates permissions by user roles, handles database pagination, and synchronizes application data in real time across Android and Web targets.

---

## Features

- **Role-Based Onboarding** – Separate register and login flows for Volunteers and Organizations.
- **Paginated Task Feed** – Task feeds use cursor-based pagination to optimize database document reads.
- **Real-Time Synchronisation** – Direct Firestore stream integration for real-time application updates.
- **Cascade Deletions** – Deleting a task executes a batch operation to remove all related entries automatically.
- **Persistent Theme Configuration** – Native light and dark theme persistence backed by `SharedPreferences`.
- **Keyboard Form Focus** – Interactivity adjustments utilizing specified `textInputAction` changes.

---

## Requirements

- Flutter SDK **≥3.19.0**
- Dart SDK **≥3.3.0**

---

## Installation

```bash
# Clone the repository
git clone [https://github.com/umarshahzad-dev/iyiliklink.git](https://github.com/umarshahzad-dev/iyiliklink.git)
cd iyiliklink

# Install dependencies
flutter pub get

# Configure Firebase options locally to regenerate hidden credentials
flutterfire configure
```

---

## Project Structure

```
iyiliklink/
├── lib/
│   ├── core/
│   │   ├── constants/             # App theme configurations and color tokens
│   │   └── utils/                 # Relative time formatting utilities
│   ├── data/
│   │   ├── models/                # Data serialization models
│   │   └── services/              # Firestore database service classes
│   ├── providers/                 # State management providers
│   └── ui/
│       ├── screens/               # Auth, volunteer, and organization screens
│       └── widgets/               # Shared interface components
├── android/                       # Native Android deployment layer
├── web/                           # Web engine browser rendering configuration
└── pubspec.yaml
```

---

## Configuration

The application requires the following composite indexes configured in Cloud Firestore:

| Collection ID | Fields Indexed | Sort Order | Query Scope |
| :--- | :--- | :--- | :--- |
| tasks | orgId, createdAt | Ascending, Descending | Collection |
| applications | volunteerId, appliedAt | Ascending, Descending | Collection |
| applications | taskId, appliedAt | Ascending, Descending | Collection |

---

## License

MIT – feel free to use, modify, and distribute.