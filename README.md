# 🍔 Makla Easy

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black" />
  <img src="https://img.shields.io/badge/Riverpod-141414?style=for-the-badge&logo=dart&logoColor=white" />
  <br>
  <em>A modern, high-performance food delivery application built for iOS and Android.</em>
</div>

---

## 📖 Overview

**Makla Easy** is a cutting-edge, location-aware food delivery app that seamlessly connects users with nearby restaurants and exclusive offers. Built natively with Flutter and deeply integrated with Google Maps and Firebase, it provides a buttery-smooth customer journey from browsing menus to placing an order.

## ✨ Key Features

- **📍 Dynamic Region Auto-Filtering:** Automatically parses the user's GPS sub-locality & city, intelligently displaying only the restaurants active in their exact region (e.g., handles *Algiers* and *Alger* bilingual mapping automatically!).
- **🌍 Interactive Map Picker:** A fully responsive Google Map implementation allowing users to pinpoint their exact delivery coordinates with auto-centering `FAB` and full Dark/Light mode thematic map styling.
- **⭐ Persistent Rating System:** A custom 5-star interactive rating UI allowing users to dynamically rate independent offers and instantly save their preferences purely on device memory (`SharedPreferences`).
- **🛒 Robust Cart Management:** Reactive state management computing subtotals, standard delivery fees, and order dispatching.
- **🌓 Seamless Dark & Light Mode:** 100% dynamic widget support for system-wide dark/light themes, ensuring accessible text and gorgeous visual contrast at all hours.
- **📱 Fully Responsive UI:** Utilizing a combination of `Slivers`, custom `InkWell` layout builders, and `Google Fonts` to provide a premium structural feel.

## 🛠️ Tech Stack

* **Frontend:** Flutter & Dart
* **Architecture / State Management:** Riverpod (`flutter_riverpod`)
* **Backend:** Firebase (Auth, Firestore, Cloud Storage)
* **Location Services:** `google_maps_flutter`, `geolocator`, `geocoding`
* **Local Caching:** `shared_preferences`
* **UI Perks:** `shimmer`, `lottie`, `carousel_slider`, `google_fonts`

## 🚀 Getting Started

Follow these instructions to deploy the application in your local environment for testing and rapid development.

### Prerequisites

* [Flutter SDK](https://flutter.dev/docs/get-started/install) (latest stable)
* Android Studio / VS Code
* An active [Firebase Project](https://console.firebase.google.com/)
* A valid Google Cloud Maps API Key

### Installation

1. **Clone the repository:**
   ```bash
   git clone https://github.com/yourusername/makla_easy.git
   cd makla_easy
   ```

2. **Acquire Dependencies:**
   ```bash
   flutter pub get
   ```

3. **Configure Firebase:**
   * Download your `google-services.json` and place it in `android/app/`.
   * Download your `GoogleService-Info.plist` and place it in `ios/Runner/`.

4. **Configure Google Maps API:**
   * **Android:** Swap `YOUR_API_KEY` in `android/app/src/main/AndroidManifest.xml` with your restricted key.
   * **iOS:** Add `GMSServices.provideAPIKey("YOUR_API_KEY")` into `ios/Runner/AppDelegate.swift`.

5. **Run the Application:**
   ```bash
   flutter run
   ```

## 🤝 Contributing

Contributions, issues, and feature requests are always welcome! Feel free to check the [issues page](#) to grab an active task.

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---
<div align="center">
  <i>Built with ❤️ precisely for the Algerian food-tech landscape.</i>
</div>
