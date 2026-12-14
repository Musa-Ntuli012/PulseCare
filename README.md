# PulseCare 💓

A premium Flutter healthcare app designed for pacemaker patients. PulseCare helps users track their vital signs, manage medications, schedule appointments, and access emergency features.

![Flutter](https://img.shields.io/badge/Flutter-3.10+-02569B?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-0175C2?logo=dart)
![Firebase](https://img.shields.io/badge/Firebase-Enabled-FFCA28?logo=firebase)
![License](https://img.shields.io/badge/License-MIT-green)

## ✨ Features

### 🔐 Authentication
- Email/Password sign-in with validation
- Google Sign-In integration
- Biometric authentication (Face ID/Touch ID/Fingerprint)
- Secure password reset flow
- Onboarding wizard for new users

### 📊 Vital Signs Dashboard
- Track heart rate (BPM)
- Monitor blood pressure (Systolic/Diastolic)
- Record pulse strength (Weak/Normal/Strong)
- Log fatigue levels with emoji indicators
- Interactive charts for weekly/monthly trends
- Color-coded alerts for abnormal values

### 💊 Medication Manager
- Add medications with dosage and frequency
- Visual time picker for reminders
- Track missed doses
- Medication adherence percentage
- Notes and prescription photo storage

### 📅 Appointments
- Schedule appointments with date/time pickers
- Doctor details (name, specialty, contact)
- Location/address with directions
- Reminder notifications (24hr, 1hr before)
- Past appointment history

### 🆘 Emergency Features
- Large SOS button with 3-second hold activation
- SMS alerts to emergency contacts with location
- Quick dial buttons (ambulance, emergency contact)
- Display critical health info (blood type, allergies)

### 👤 Profile & Settings
- Personal and medical information
- Emergency contacts management (up to 3)
- Health insurance details
- Notification preferences
- Dark mode support

## 🛠️ Tech Stack

| Category | Technology |
|----------|------------|
| **Framework** | Flutter 3.10+ |
| **State Management** | Riverpod |
| **Navigation** | go_router |
| **Backend** | Firebase (Auth, Firestore, Storage) |
| **Local Storage** | Hive |
| **Charts** | fl_chart |
| **Animations** | flutter_animate, Lottie |
| **Notifications** | flutter_local_notifications |

## 🎨 Design System

### Color Palette
- **Primary:** Medical Red (`#E31837`)
- **Secondary:** Deep Navy (`#1A237E`)
- **Success:** Emerald (`#10B981`)
- **Warning:** Amber (`#F59E0B`)
- **Background:** Pure White (`#FFFFFF`)

### UI Components
- Glassmorphism cards with blur effects
- Smooth page transitions
- Skeleton loaders for data fetching
- Bottom sheets for forms
- Micro-interactions and haptic feedback

## 📱 Platform Requirements

| Platform | Minimum Version |
|----------|----------------|
| iOS | 12.0+ |
| Android | API 24+ (Android 7.0) |

### Required Permissions
- Location (for emergency services)
- Camera (prescription scanning)
- Notifications (reminders)
- Biometric (authentication)

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.10+
- Dart 3.0+
- Firebase project configured

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/pulsecare.git
   cd pulsecare
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase**
   - Create a Firebase project
   - Add iOS and Android apps
   - Download configuration files:
     - `google-services.json` → `android/app/`
     - `GoogleService-Info.plist` → `ios/Runner/`

4. **Run the app**
   ```bash
   flutter run
   ```

## 📁 Project Structure

```
lib/
├── core/
│   ├── constants/      # Colors, spacing, strings
│   ├── theme/          # App theme configuration
│   ├── utils/          # Helper functions
│   └── widgets/        # Reusable widgets
├── features/
│   ├── auth/           # Authentication screens & logic
│   ├── dashboard/      # Vitals dashboard
│   ├── medications/    # Medication management
│   ├── appointments/   # Appointment scheduling
│   ├── emergency/      # Emergency features
│   └── profile/        # User profile & settings
├── models/             # Data models
├── router/             # Navigation configuration
├── services/           # API and local services
└── main.dart           # App entry point
```

## 🔒 Security & Privacy

- End-to-end encryption for health data
- Secure token storage with flutter_secure_storage
- Biometric authentication for sensitive actions
- HIPAA compliance considerations
- Auto-logout after inactivity

## 📊 Success Metrics

- App load time < 2 seconds
- 60 FPS animations on mid-range devices
- Notification delivery rate > 95%
- Crash-free rate > 99.5%

## 🗺️ Roadmap

- [x] Phase 1: Auth, Vitals Dashboard, Medication reminders
- [x] Phase 2: Appointments, Profile management
- [x] Phase 3: Emergency features
- [ ] Phase 4: Advanced analytics, Export reports

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📞 Support

For support, email support@pulsecare.app or create an issue in this repository.

---

Made with ❤️ for heart health
