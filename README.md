# 🍲 Global Recipe App — تطبيق الوصفات العالمي

A professional, full-featured Flutter application for discovering delicious recipes from around the world. Built as part of the **NTI × Creativa Platform** mobile development program.

---

## 📱 Features

- **Multi-language Support**: Seamlessly switch between **English** and **Arabic** with full RTL/LTR layout support.
- **Firebase Authentication**: Secure Sign-up, Login, and Logout functionality.
- **Real-time Search**: Find recipes instantly by name.
- **Category Filtering**: Explore recipes by type (Seafood, Dessert, Vegetarian, etc.).
- **Detailed Recipe Cards**: View complete ingredients with measurements and step-by-step instructions.
- **Favorites System**: Save your favorite recipes locally and sync with your profile.
- **State Management**: Robust architecture using the **Provider** pattern.
- **Persistence**: Remembers your language preference and login state using `Shared Preferences`.

---

## 🛠️ Tech Stack & Architecture

- **Framework**: [Flutter](https://flutter.dev)
- **Backend**: [Firebase Auth](https://firebase.google.com/docs/auth)
- **State Management**: [Provider](https://pub.dev/packages/provider)
- **API**: [TheMealDB REST API](https://www.themealdb.com/api.php)
- **Local Storage**: [Shared Preferences](https://pub.dev/packages/shared_preferences)
- **UI/UX**: Custom responsive design, Google Fonts (Cairo), and Cached Network Images.

### Project Structure
```text
lib/
├── models/         # Data models (Recipe, Category, Ingredient)
├── services/       # API calls & Firebase Authentication logic
├── providers/      # Application state (Auth, Recipe, Language, Profile)
├── screens/        # UI Screens (Splash, Auth, Home, Details, Favorites, Profile)
├── widgets/        # Reusable UI components (RecipeCard, CustomTextField, etc.)
└── utils/          # Constants, Themes, Validators, and Localization (AppStrings)
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.x or higher)
- A Firebase project

### Installation & Setup

1. **Clone the repository:**
   ```bash
   git clone https://github.com/your-username/recipe_app.git
   cd recipe_app
   ```

2. **Generate platform folders (if missing):**
   ```bash
   flutter create .
   ```

3. **Install dependencies:**
   ```bash
   flutter pub get
   ```

4. **Firebase Configuration:**
   - Install [FlutterFire CLI](https://firebase.flutter.dev/docs/cli/).
   - Run `flutterfire configure` to link your Firebase project and generate `lib/firebase_options.dart`.
   - Enable **Email/Password** authentication in the Firebase Console.

5. **Run the app:**
   ```bash
   flutter run
   ```

---

## 🌍 Localization

The app uses a custom localization system located in `lib/utils/app_strings.dart`. 
- **LanguageProvider**: Manages the current locale and persists it.
- **AppStrings**: A centralized dictionary for all English and Arabic translations.

---

## 📄 License
This project is for educational purposes as part of the NTI training program.

---

## 🤝 Contact
Created by **Sama** — Feel free to reach out for any questions!
