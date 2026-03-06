# IndigoPDF - Reader App

A modern Flutter application designed for readers and researchers to read PDFs, take notes, annotations, and manage documents. Built with a focus on minimalism and user experience.

## 📱 Features

### Current Features

- **User Authentication**
  - User registration with email and password
  - Secure login with password hashing (SHA-256)
  - Session management with automatic login detection
  - Logout functionality

- **Onboarding Experience**
  - Beautiful splash screen
  - Three-step onboarding flow introducing app features
  - Skip option for returning users

- **Dashboard**
  - Personalized greeting based on time of day
  - Reading progress tracking
  - Continue reading section with progress indicators
  - Quick actions (Scan, Merge, Convert - UI ready)
  - Recent activities feed
  - User profile display

- **Settings**
  - User profile management
  - Subscription plan display
  - Dark mode toggle (UI ready)
  - Notification preferences
  - Cloud sync toggle
  - Default view selection (Continuous, Single Page, Two Page)
  - Cache management
  - Help center and About section

- **Local Storage**
  - Hive-based NoSQL database for offline-first architecture
  - Persistent storage for:
    - PDF documents and metadata
    - User activities (annotations, signatures, uploads)
    - User profile data
    - Authentication credentials

- **Theme System**
  - Light and dark mode support
  - System theme detection
  - Consistent color scheme across the app
  - Custom typography using Google Fonts

- **User Feedback**
  - Toast notifications for user actions
  - Success, error, warning, and info messages

### Planned Features

- PDF reading and viewing
- Note-taking and annotations
- Document scanning
- PDF merging
- PDF conversion
- Cloud synchronization
- Social login (Google, Apple)
- Password recovery

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── models/                   # Data models (Hive-enabled)
│   ├── pdf_document.dart
│   ├── activity.dart
│   ├── user_data.dart
│   └── user_credentials.dart
├── screens/                  # UI screens
│   ├── splash/
│   │   └── splash_screen.dart
│   ├── onboarding/
│   │   ├── onboarding_screen_1.dart
│   │   ├── onboarding_screen_2.dart
│   │   └── onboarding_screen_3.dart
│   ├── register/
│   │   └── register_screen.dart
│   ├── login/
│   │   └── login_screen.dart
│   ├── dashboard/
│   │   └── dashboard_screen.dart
│   └── settings/
│       └── settings_screen.dart
├── services/                 # Business logic
│   └── storage_service.dart  # Hive storage operations
├── theme/                    # Theming
│   ├── app_colors.dart
│   └── app_theme.dart
├── widgets/                  # Reusable widgets
│   └── custom_bottom_navigation_bar.dart
└── utils/                    # Utilities
    └── toast_helper.dart
```

## 📋 Prerequisites

Before you begin, ensure you have the following installed:

- **Flutter SDK** (3.10.0 or higher)
  - Install from [flutter.dev](https://flutter.dev/docs/get-started/install)
  - Verify installation: `flutter doctor`

- **Dart SDK** (comes with Flutter)

- **IDE** (choose one):
  - Android Studio / IntelliJ IDEA with Flutter plugin
  - Visual Studio Code with Flutter extension
  - Or any editor with Dart support

- **Platform-specific setup**:
  - **Android**: Android Studio with Android SDK
  - **iOS**: Xcode (macOS only)
  - **Windows**: Visual Studio with Windows SDK

## 🚀 Installation & Setup

### 1. Clone the Repository

```bash
git clone <repository-url>
cd reader_app
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Generate Hive Adapters

This step is **required** for the app to work. The app uses Hive for local storage, and code generation is needed to create adapters for the data models.

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

This will generate the following adapter files:
- `lib/models/pdf_document.g.dart`
- `lib/models/activity.g.dart`
- `lib/models/user_data.g.dart`
- `lib/models/user_credentials.g.dart`

**Note:** If you encounter errors about missing adapters, make sure you've completed this step. See [HIVE_SETUP.md](./HIVE_SETUP.md) for detailed instructions.

### 4. Run the App

```bash
flutter run
```

Or use your IDE's run button/debugger.

## 🎨 Architecture

### State Management

Currently using Flutter's built-in state management:
- `StatefulWidget` for local component state
- `ValueListenableBuilder` for reactive UI updates from Hive boxes

### Storage Architecture

**Hive** is used as the local NoSQL database:

- **Boxes** (Collections):
  - `pdfDocumentsBox`: Stores PDF document metadata
  - `activitiesBox`: Stores user activities (annotations, signatures, uploads)
  - `userDataBox`: Stores user profile information
  - `userCredentialsBox`: Stores authentication credentials (hashed passwords)
  - `authBox`: Stores authentication state

- **Security**:
  - Passwords are hashed using SHA-256 before storage
  - User credentials are stored separately from profile data

### Authentication Flow

1. **Splash Screen** → Checks login status
   - If logged in → Navigate to Dashboard
   - If not logged in → Navigate to Onboarding

2. **Onboarding** → User can skip or complete flow
   - Skip → Login Screen
   - Complete → Register Screen

3. **Registration** → Creates new account
   - Validates email format
   - Requires password confirmation
   - Requires Terms & Conditions acceptance
   - Hashes password before storage
   - Redirects to Dashboard on success

4. **Login** → Authenticates existing user
   - Validates credentials
   - Sets authentication state
   - Redirects to Dashboard on success

5. **Dashboard** → Main app screen
   - Displays user data, documents, activities
   - Provides navigation to other features

6. **Settings** → User preferences and account management
   - Logout clears authentication state
   - Redirects to Login Screen

## 🎯 Key Components

### Models

- **PdfDocument**: Represents a PDF file with metadata (title, progress, last read time, etc.)
- **Activity**: Represents user actions (annotations, signatures, uploads)
- **UserData**: User profile information (name, email, avatar)
- **UserCredentials**: Authentication credentials (email, hashed password, user ID)

### Services

- **StorageService**: Centralized service for all Hive operations
  - Document CRUD operations
  - Activity management
  - User authentication
  - User data management

### Theme System

- **AppColors**: Centralized color definitions for consistent theming
- **AppTheme**: Light and dark theme configurations
- Uses Google Fonts (Inter) for typography
- Supports system theme detection

### Widgets

- **CustomBottomNavigationBar**: Reusable bottom navigation with 5 items and floating action button

### Utils

- **ToastHelper**: Utility class for displaying toast messages (success, error, warning, info)

## 🔧 Development

### Running in Debug Mode

```bash
flutter run
```

### Running in Release Mode

```bash
flutter run --release
```

### Building APK (Android)

```bash
flutter build apk
```

### Building App Bundle (Android)

```bash
flutter build appbundle
```

### Building iOS App

```bash
flutter build ios
```

### Code Generation

If you modify any Hive models, regenerate adapters:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Or watch for changes:

```bash
flutter pub run build_runner watch
```

## 📦 Dependencies

### Main Dependencies

- **flutter**: Flutter SDK
- **google_fonts**: ^6.2.1 - Custom typography
- **hive**: ^2.2.3 - NoSQL database
- **hive_flutter**: ^1.1.0 - Flutter integration for Hive
- **crypto**: ^3.0.5 - Password hashing
- **fluttertoast**: ^8.2.8 - Toast notifications

### Dev Dependencies

- **flutter_test**: Flutter testing framework
- **flutter_lints**: ^6.0.0 - Linting rules
- **hive_generator**: ^2.0.1 - Code generation for Hive adapters
- **build_runner**: ^2.4.13 - Code generation runner

## 🐛 Troubleshooting

### Hive Adapter Errors

**Error:** `Method not found: '...Adapter'` or missing `.g.dart` files

**Solution:**
1. Run `flutter pub get`
2. Run `flutter pub run build_runner build --delete-conflicting-outputs`
3. Restart your IDE
4. See [HIVE_SETUP.md](./HIVE_SETUP.md) for details

### Theme Access Error

**Error:** `dependOnInheritedWidgetOfExactType<_InheritedTheme>() was called before initState() completed`

**Solution:** This has been fixed. If you encounter this, ensure you're not accessing `Theme.of(context)` in `initState()`. Use `didChangeDependencies()` instead.

### Build Errors

**Error:** Missing dependencies

**Solution:**
```bash
flutter clean
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
```

### Platform-Specific Issues

- **Android**: Ensure Android SDK is properly configured
- **iOS**: Ensure CocoaPods dependencies are installed (`cd ios && pod install`)
- **Windows**: Ensure Visual Studio with Windows SDK is installed

## 📝 Code Style

The project follows Flutter's recommended linting rules via `flutter_lints`. Key conventions:

- Use `const` constructors where possible
- Prefer `final` over `var`
- Use meaningful variable and function names
- Follow Dart style guide: [dart.dev/guides/language/effective-dart/style](https://dart.dev/guides/language/effective-dart/style)

## 🔐 Security Notes

- **Password Storage**: Passwords are hashed using SHA-256. For production, consider using more secure hashing algorithms (bcrypt, Argon2).
- **Local Storage**: All data is stored locally using Hive. For sensitive data, consider encryption.
- **Authentication**: Current implementation is for demonstration. Production apps should use secure authentication services.

## 🗺️ Roadmap

- [ ] PDF reading and viewing functionality
- [ ] Note-taking and annotation system
- [ ] Document scanning integration
- [ ] PDF merging and conversion features
- [ ] Cloud synchronization
- [ ] Social authentication (Google, Apple)
- [ ] Password recovery flow
- [ ] Advanced search functionality
- [ ] Document organization (folders, tags)
- [ ] Export and sharing features

## 📄 License

This project is private and not intended for public distribution.

## 👥 Contributing

This is a private project. For questions or suggestions, please contact the project maintainer.

## 📞 Support

For setup issues, refer to:
- [HIVE_SETUP.md](./HIVE_SETUP.md) - Hive setup instructions
- [Flutter Documentation](https://flutter.dev/docs)
- [Hive Documentation](https://docs.hivedb.dev/)

---

**Designed for Focus. Minimalist Reader © 2024**
