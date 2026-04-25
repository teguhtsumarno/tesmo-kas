# Tesmo Kas - Finance App

A Flutter-based offline finance tracking application for Android and iOS. Tesmo Kas allows users to manage multiple financial books (buku kas) with transaction tracking, category management, and visual analytics.

## Features

- **Multiple Financial Books**: Create and manage multiple buku kas (financial books) with initial balance
- **Transaction Management**: Record income and expense transactions with categories
- **Category Master Data**: Manage custom income and expense categories
- **Monthly Summaries**: View financial summaries by month with pie charts
- **Theme Customization**: Choose from 16 color themes (8 base + 8 light variants)
- **Currency Formatting**: Automatic thousand separators and proper currency display (Rp format)
- **Offline Support**: All data stored locally using SQLite database
- **Transaction Filtering**: Filter transactions by all, month, or year

## Project Structure

```
finance_app/
├── lib/
│   ├── main.dart                 # App entry point and theme system
│   ├── database/
│   │   └── db_helper.dart        # SQLite database helper
│   ├── models/
│   │   ├── transaction.dart      # Transaction model
│   │   ├── transaction_header.dart # Financial book model
│   │   ├── category.dart         # Category model
│   │   └── theme_preference.dart # Theme preference model
│   ├── screens/
│   │   ├── splash_screen.dart    # Splash screen with logo
│   │   ├── header_list_screen.dart # Main screen - list of financial books
│   │   ├── home_screen.dart      # Transaction display and summary
│   │   ├── add_header_screen.dart # Create new financial book
│   │   ├── add_transaction_screen.dart # Add new transaction
│   │   ├── history_screen.dart   # Transaction history
│   │   ├── category_master_screen.dart # Category management
│   │   ├── settings_screen.dart  # Settings menu
│   │   └── theme_settings_screen.dart # Theme selection
│   ├── widgets/
│   │   └── transaction_card.dart # Transaction display widget
│   └── utils/
│       └── currency_formatter.dart # Currency input formatter
├── assets/
│   └── images/
│       └── logo.png              # App logo (187 KB)
├── android/                      # Android platform code
├── ios/                          # iOS platform code
├── pubspec.yaml                  # Dependencies and configuration
└── flutter_launcher_icons.yaml   # App icon configuration
```

## Dependencies

- **sqflite**: Local SQLite database
- **path_provider**: File system access
- **intl**: Internationalization and number formatting
- **fl_chart**: Charts and graphs for analytics
- **flutter_launcher_icons**: App icon generation

## Getting Started

### Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android SDK (for Android builds)
- Xcode (for iOS builds on macOS)

### Installation

1. Navigate to the project directory:
   ```bash
   cd finance_app
   ```

2. Get dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

### Building

**Android APK:**
```bash
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

**iOS App:**
```bash
flutter build ios --release
```
(Requires macOS)

## Database Schema

### TransactionHeader (Buku Kas)
- id: Primary key
- name: Book name
- description: Book description
- initialBalance: Opening balance
- createdAt: Creation timestamp

### Transaction
- id: Primary key
- headerId: Foreign key to TransactionHeader
- categoryId: Foreign key to Category
- amount: Transaction amount
- type: Income or Expense
- date: Transaction date
- description: Transaction description

### Category
- id: Primary key
- name: Category name
- type: Income or Expense
- isDefault: Whether it's a default category

### ThemePreference
- id: Primary key
- themeName: Selected theme color

## Supported Platforms

- Android 5.0+ (API level 21+)
- iOS 11.0+

## License

This project is proprietary and confidential.
