# 🎉 Eventify - Flutter Event Management App

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart">
  <img src="https://img.shields.io/badge/SQLite-003B57?style=for-the-badge&logo=sqlite&logoColor=white" alt="SQLite">
  <img src="https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Android">
</div>

<div align="center">
  <h3>📱 A complete event management solution built with Flutter</h3>
  <p>Create, manage, and attend events with a beautiful, modern mobile interface</p>
</div>

---

## ✨ Features

### 🎯 **Core Functionality**
- **User Authentication** - Secure login/register with profile management
- **Event Management** - Create, edit, delete, and browse events
- **Venue Management** - Manage event venues with location details
- **Ticket System** - Purchase and manage event tickets
- **Reviews & Ratings** - Rate and review events
- **Image Upload** - Upload profile pictures and event images
- **Offline Support** - Local SQLite database for offline functionality

### 🎨 **UI/UX Features**
- **Modern Design** - Clean, purple-themed Material Design
- **Responsive Layout** - Optimized for mobile devices
- **Dark/Light Theme** - Adaptive theming support
- **Image Handling** - Robust image loading with fallbacks
- **Form Validation** - Comprehensive input validation
- **Loading States** - Smooth loading indicators

### 🔧 **Technical Features**
- **Local Database** - SQLite with full CRUD operations
- **State Management** - InheritedWidget pattern with controllers
- **Image Processing** - Camera/gallery integration with error handling
- **Navigation** - Custom routing system
- **Error Handling** - Comprehensive error management
- **Security** - SHA256 password hashing

---

## 📱 Screenshots

<div align="center">
  <img src="https://via.placeholder.com/200x400/7c3aed/ffffff?text=Home" alt="Home Screen" width="200">
  <img src="https://via.placeholder.com/200x400/7c3aed/ffffff?text=Events" alt="Events Screen" width="200">
  <img src="https://via.placeholder.com/200x400/7c3aed/ffffff?text=Profile" alt="Profile Screen" width="200">
  <img src="https://via.placeholder.com/200x400/7c3aed/ffffff?text=Create" alt="Create Event" width="200">
</div>

---

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** (3.0.0 or higher)
- **Dart SDK** (2.17.0 or higher)
- **Android Studio** or **VS Code** with Flutter extensions
- **Android device** or **emulator** (API level 21+)

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/eventify-flutter.git
   cd eventify-flutter
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### First Time Setup

1. **Create an account** - Register with email and password
2. **Upload profile picture** - Add your avatar (optional)
3. **Explore events** - Browse available events
4. **Create your first event** - Use the "Create Event" button

---

## 🏗️ Project Structure

```
lib/
├── backend/                 # Backend logic
│   ├── controllers/        # UI-Backend connection
│   ├── database/          # SQLite database helper
│   ├── models/            # Data models
│   └── services/          # Business logic
├── screens/               # UI screens
│   ├── auth/             # Authentication screens
│   ├── events/           # Event-related screens
│   └── profile/          # Profile screens
├── widgets/              # Reusable UI components
├── theme/                # App theming
├── utils/                # Utility functions
└── main.dart             # App entry point
```

---

## 🛠️ Tech Stack

### **Frontend**
- **Flutter** - Cross-platform mobile framework
- **Dart** - Programming language
- **Material Design** - UI design system

### **Backend**
- **SQLite** - Local database
- **sqflite** - SQLite plugin for Flutter
- **shared_preferences** - Local storage
- **crypto** - Password hashing

### **Image Handling**
- **image_picker** - Camera/gallery access
- **path_provider** - File system access
- **Custom image widgets** - Robust image loading

### **State Management**
- **InheritedWidget** - State sharing
- **ChangeNotifier** - Reactive updates
- **Custom controllers** - Business logic

---

## 📊 Database Schema

### **Users Table**
```sql
CREATE TABLE users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  phone TEXT,
  avatar TEXT,
  created_at TEXT NOT NULL,
  events_attended TEXT,
  ticket_ids TEXT
);
```

### **Events Table**
```sql
CREATE TABLE events (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  description TEXT,
  date TEXT NOT NULL,
  location TEXT,
  latitude REAL,
  longitude REAL,
  organizer_id INTEGER,
  price REAL,
  category TEXT,
  venue_id INTEGER,
  image_url TEXT,
  created_at TEXT NOT NULL
);
```

### **Venues Table**
```sql
CREATE TABLE venues (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  address TEXT,
  city TEXT,
  country TEXT,
  timezone TEXT,
  geo_lat REAL,
  geo_lng REAL,
  capacity INTEGER,
  images TEXT,
  amenities TEXT,
  contact_email TEXT,
  contact_phone TEXT,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

---

## 🔐 Authentication

### **Security Features**
- **SHA256 Password Hashing** - Secure password storage
- **Session Management** - Persistent login sessions
- **Input Validation** - Comprehensive form validation
- **Error Handling** - Secure error messages

### **User Flow**
1. **Registration** - Create account with email/password
2. **Login** - Authenticate with credentials
3. **Profile Management** - Update user information
4. **Logout** - Clear session data

---

## 🎨 Theming

### **Color Scheme**
- **Primary**: Purple (`#7c3aed`)
- **Secondary**: Light Purple (`#a855f7`)
- **Background**: White/Light Gray
- **Text**: Dark Gray/Black

### **Components**
- **Cards** - Rounded corners with subtle shadows
- **Buttons** - Material Design with custom colors
- **Forms** - Clean input fields with validation
- **Navigation** - Bottom navigation bar

---

## 📱 Screens & Navigation

### **Main Screens**
- **Home** - Dashboard with quick actions
- **Events** - Browse and search events
- **Profile** - User profile and settings
- **Tickets** - User's purchased tickets

### **Management Screens**
- **Event Manager** - Create/edit/delete events
- **Venue Manager** - Manage event venues
- **Profile Edit** - Update user information

### **Navigation**
- **Bottom Navigation** - Main app navigation
- **App Router** - Custom routing system
- **Deep Linking** - Direct screen access

---

## 🖼️ Image Handling

### **Features**
- **Camera Integration** - Take photos directly
- **Gallery Access** - Select from photo library
- **URL Input** - Enter image URLs manually
- **Error Handling** - Fallback for failed loads
- **Format Support** - PNG, JPG, WebP

### **Components**
- **ImagePickerWidget** - Reusable image picker
- **SafeImage** - Robust image display
- **RobustImageWidget** - Advanced error handling
- **AvatarUtils** - Avatar URL management

---

## 🧪 Testing

### **Run Tests**
```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# Widget tests
flutter test test/widget_test.dart
```

### **Test Coverage**
- **Unit Tests** - Business logic testing
- **Widget Tests** - UI component testing
- **Integration Tests** - End-to-end testing

---

## 🚀 Deployment

### **Android**
```bash
# Build APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release
```

### **Build Configuration**
- **Min SDK**: 21 (Android 5.0)
- **Target SDK**: 34 (Android 14)
- **Permissions**: Camera, Storage, Internet

---

## 🤝 Contributing

### **How to Contribute**
1. **Fork the repository**
2. **Create a feature branch**
3. **Make your changes**
4. **Add tests if applicable**
5. **Submit a pull request**

### **Code Style**
- **Dart/Flutter conventions** - Follow official guidelines
- **Documentation** - Comment complex logic
- **Error Handling** - Comprehensive error management
- **Testing** - Add tests for new features


---

## 🙏 Acknowledgments

- **Flutter Team** - For the amazing framework
- **Material Design** - For the design system
- **SQLite** - For the database engine
- **Open Source Community** - For the packages used

---

### **Issues**
- **Bug Reports** - Use GitHub Issues
- **Feature Requests** - Use GitHub Discussions
- **Questions** - Use GitHub Discussions

### **Contact**
- **Email**: naat.taha@esprit.tn
- **GitHub**: [@TahaNaat](https://github.com/TahaNaat)
- **LinkedIn**: [Taha Naat](https://www.linkedin.com/in/taha-n-6a44b0317/)

---

<div align="center">
  <h3>⭐ Star this repository if you found it helpful!</h3>
  <p>Made with ❤️ using Flutter</p>
</div>
