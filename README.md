<div align="center">

# 🏋️ A1 Gym Manager

**Premium Gym Management App — Built with Flutter**

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-gold.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android-3DDC84?logo=android)](https://developer.android.com)

A powerful, offline-first gym management app for gym owners to manage members, track payments, generate invoices, and monitor membership expiries — all from a beautiful dark-themed interface.

[Download APK →](../../releases/latest)

</div>

---

## ✨ Features

| Feature | Description |
|---|---|
| 📊 **Executive Dashboard** | At-a-glance stats — total members, active members, monthly revenue, and expiring memberships |
| 👥 **Member Management** | Add, edit, and view member profiles with plan details, join/expiry dates, and notes |
| 🔍 **Smart Search** | Instantly search members by name or phone number |
| 💳 **Payment Tracking** | Record and manage all membership payments with full history |
| 📋 **Membership Plans** | Create and manage flexible subscription tiers (monthly, quarterly, yearly, custom) |
| 🧾 **PDF Invoices** | Generate, download, share, and print professional PDF invoices for every payment |
| ⏰ **Expiry Alerts** | Dashboard warnings for memberships expiring within 7 days |
| 🔄 **Quick Renew** | Fast multi-step membership renewal directly from member profiles |
| 💬 **WhatsApp Reminders** | Send renewal reminders to members via WhatsApp with one tap |
| 🎨 **Theme Customization** | Choose from 4 premium themes — Dark Premium, Dark Blue, Light Minimal, Dark Red |
| 💾 **Backup & Restore** | Export and import all data as JSON backup files |
| 📤 **CSV Export** | Export member data to CSV and share via any app |
| 🏢 **Gym Info** | Configure gym name, location, contact, email, and GST number for invoices |

---

## 🛠️ Tech Stack

- **Framework**: [Flutter](https://flutter.dev) (Cross-platform, Android)
- **State Management**: [Riverpod](https://riverpod.dev) — reactive, compile-safe providers
- **Local Database**: [Hive](https://docs.hivedb.dev) — lightweight, blazing-fast NoSQL storage
- **PDF Generation**: [pdf](https://pub.dev/packages/pdf) + [printing](https://pub.dev/packages/printing) — professional invoice PDFs
- **Architecture**: Feature-based clean architecture with repository pattern

---

## 🏗️ Project Structure

```
lib/
├── main.dart                        # App entry point & Hive initialization
├── app.dart                         # Root widget with bottom navigation
├── core/
│   ├── constants/app_constants.dart  # App-wide constants
│   ├── providers/app_providers.dart  # Riverpod providers
│   └── theme/                       # Theming (colors, themes, manager)
├── data/
│   ├── models/                      # Member, Payment, Plan, Invoice models
│   └── repositories/                # Hive-backed data repositories
├── features/
│   ├── dashboard/                   # Executive dashboard screen
│   ├── members/                     # Add, list, profile, expiring members
│   ├── payments/                    # Payment management
│   ├── plans/                       # Membership plan management
│   ├── invoices/                    # Invoice history
│   └── settings/                    # Settings, backup, export, theming
└── shared/
    ├── services/                    # Invoice generator, WhatsApp service
    └── widgets/                     # Reusable UI components
```

---

## 🚀 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.x or later)
- Android Studio / VS Code with Flutter extension
- An Android device or emulator

### Setup

```bash
# Clone the repository
git clone https://github.com/Asmitkumarsharma/a1-gym-manager.git
cd a1-gym-manager

# Install dependencies
flutter pub get

# Run on a connected device or emulator
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`.

---

## 📱 How It Works

1. **Launch the app** → You land on the **Executive Dashboard** showing live stats of your gym.
2. **Add Members** → Tap "Add New Member" to register a member with their plan, payment, and contact details. An invoice is automatically generated.
3. **Track Payments** → All payments are logged with timestamps. View them in the Payments tab.
4. **Manage Plans** → Go to Settings → Membership Plans to create/edit subscription tiers.
5. **Expiry Alerts** → The dashboard highlights members whose memberships are expiring within 7 days. Tap to see the full list.
6. **Quick Renew** → From a member's profile, tap "Renew" for a fast renewal flow.
7. **WhatsApp Reminders** → From the expiring members screen, send renewal reminders directly via WhatsApp.
8. **Generate Invoices** → Invoices are auto-generated as PDFs that you can download, share, or print.
9. **Backup / Restore** → Go to Settings → Backup Data to export a JSON file. Use Restore Data to import it on another device.
10. **Customize Theme** → Settings → App Theme to switch between 4 premium color schemes.

---

## 📦 Dependencies

| Package | Purpose |
|---|---|
| `flutter_riverpod` | State management |
| `hive` / `hive_flutter` | Local NoSQL database |
| `uuid` | Unique ID generation |
| `intl` | Date/number formatting |
| `csv` | CSV export |
| `share_plus` | Share files & text |
| `path_provider` | File system paths |
| `google_fonts` | Premium typography |
| `image_picker` | Photo capture |
| `pdf` / `printing` | PDF invoice generation |
| `url_launcher` | WhatsApp integration |
| `file_picker` | Backup file selection |

---

## 📄 License

This project is licensed under the MIT License. See the [LICENSE](LICENSE) file for details.

---

<div align="center">

**Made with ❤️ by Asmit Kumar Sharma**

</div>
