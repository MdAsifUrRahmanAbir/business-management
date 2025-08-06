# Smart Business Manager

A comprehensive Flutter application for small and medium business management with subscription-based cloud storage integration.

## Features

### ✅ Completed Features

#### Authentication & Registration
- User registration with shop details
- Logo upload functionality
- Secure login/logout system
- Form validation and error handling

#### Shop Management
- Shop profile management
- Owner information tracking
- Contact details management
- Logo/branding support

#### Product & Category Management
- Category and subcategory creation
- Product management with images
- Stock tracking and alerts
- Price management
- Search and filter functionality
- CRUD operations for all entities

#### Subscription Management
- Free tier with local storage
- Premium tier with Firebase cloud storage
- Multiple subscription plans (monthly, half-yearly, yearly)
- Automatic data migration between storage types
- Subscription status tracking

#### Dashboard & Analytics
- Quick stats overview
- Low stock alerts
- Out of stock notifications
- Category and product counts
- Professional UI with Material Design

#### Settings & Configuration
- Shop information editing
- Subscription management
- App settings and preferences
- About and support information

### 🔄 Upcoming Features (Phases 4-7)

#### Cart & Sales Functionality
- Shopping cart implementation
- Checkout process
- Sales transaction handling
- Receipt generation

#### Customer Management
- Customer database
- Customer details forms
- Purchase history tracking
- Email integration

#### Receipt & Reporting
- PDF receipt generation
- Email sharing functionality
- Print functionality
- Sales analytics and reports

## Technical Architecture

### State Management
- **GetX**: Reactive state management for efficient UI updates
- **Controllers**: Separate controllers for different business logic areas
- **Services**: Abstracted storage and business services

### Storage Strategy
- **Free Tier**: Local SQLite database + SharedPreferences
- **Premium Tier**: Firebase Firestore + Cloud Storage
- **Automatic Migration**: Seamless data transfer when upgrading

### Project Structure
```
lib/
├── controllers/          # GetX controllers for state management
│   ├── auth_controller.dart
│   ├── product_controller.dart
│   └── subscription_controller.dart
├── models/              # Data models
│   ├── user_model.dart
│   ├── shop_model.dart
│   ├── category_model.dart
│   └── product_model.dart
├── services/            # Business logic services
│   └── storage_service.dart
├── views/               # UI screens
│   ├── auth/
│   ├── dashboard/
│   ├── products/
│   ├── sales/
│   ├── customers/
│   ├── subscription/
│   └── settings/
├── utils/               # Utilities and configurations
│   ├── app_routes.dart
│   └── app_theme.dart
└── widgets/             # Reusable UI components
```

## Dependencies

### Core Dependencies
- `flutter`: Flutter SDK
- `get`: State management and navigation
- `firebase_core`: Firebase initialization
- `firebase_auth`: Authentication
- `cloud_firestore`: Cloud database
- `firebase_storage`: Cloud file storage

### Local Storage
- `shared_preferences`: Key-value storage
- `sqflite`: Local SQLite database
- `path`: File path utilities

### UI & Media
- `google_fonts`: Typography
- `image_picker`: Image selection
- `cached_network_image`: Image caching
- `flutter_svg`: SVG support
- `flutter_spinkit`: Loading animations

### Business Logic
- `pdf`: PDF generation
- `printing`: Print functionality
- `mailer`: Email integration
- `qr_flutter`: QR code generation
- `form_field_validator`: Form validation
- `crypto`: Password encryption

## Setup Instructions

### Prerequisites
- Flutter SDK (>=3.0.0)
- Dart SDK
- Android Studio / VS Code
- Firebase project (for premium features)

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd smart_business_manager
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup (for premium features)**
   - Create a Firebase project
   - Add Android/iOS apps to the project
   - Download and add configuration files:
     - `android/app/google-services.json`
     - `ios/Runner/GoogleService-Info.plist`
   - Enable Firestore and Authentication in Firebase Console

4. **Run the application**
   ```bash
   flutter run
   ```

## Usage Guide

### Getting Started
1. **Registration**: Create an account with shop details and logo
2. **Dashboard**: View business overview and quick stats
3. **Categories**: Set up product categories and subcategories
4. **Products**: Add products with images, prices, and stock levels
5. **Subscription**: Upgrade to premium for cloud features

### Free vs Premium Features

| Feature | Free | Premium |
|---------|------|---------|
| Local Storage | ✅ | ✅ |
| Product Management | ✅ | ✅ |
| Category Management | ✅ | ✅ |
| Basic Sales | ✅ | ✅ |
| Cloud Storage | ❌ | ✅ |
| Email Receipts | ❌ | ✅ |
| Advanced Analytics | ❌ | ✅ |
| Priority Support | ❌ | ✅ |
| Data Backup | ❌ | ✅ |

### Subscription Plans
- **Monthly**: $9.99/month
- **Half Yearly**: $49.99/6 months (17% savings)
- **Yearly**: $89.99/year (25% savings)

## Development Phases

### ✅ Phase 1: Project Setup and Structure
- Flutter project initialization
- Dependency configuration
- Folder structure organization
- Basic app architecture

### ✅ Phase 2: Authentication and Registration
- User registration with shop details
- Login/logout functionality
- Form validation
- Session management

### ✅ Phase 3: Product and Category Management
- Category and subcategory CRUD
- Product management with images
- Stock tracking
- Search functionality

### 🔄 Phase 4: Cart and Sales Functionality
- Shopping cart implementation
- Checkout process
- Sales transactions

### 🔄 Phase 5: Customer Management and Receipt Generation
- Customer database
- Receipt generation and sharing
- Email integration

### 🔄 Phase 6: Subscription Management and Storage Integration
- Complete subscription system
- Data migration tools
- Cloud storage optimization

### 🔄 Phase 7: Testing and Documentation
- Comprehensive testing
- User documentation
- Deployment preparation

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For support and questions:
- Email: support@smartbusinessmanager.com
- Documentation: [Project Wiki]
- Issues: [GitHub Issues]

## Version History

### v1.0.0 (Current)
- Initial release
- Core business management features
- Subscription system
- Local and cloud storage integration

---

**Smart Business Manager** - Manage your business smartly! 🏪✨

