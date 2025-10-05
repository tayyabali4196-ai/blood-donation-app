# Blood Donation App

A Flutter mobile application for blood donation management with Firebase backend.

## Features

- User authentication (Sign Up/Sign In)
- Donor and recipient profiles
- Blood request creation and management
- Real-time updates with Firestore
- Image upload with Cloudinary
- Push notifications with FCM
- Offline support

## Setup Instructions

### Prerequisites

- Flutter SDK (>=3.13.0)
- Firebase project
- Cloudinary account

### Firebase Setup

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com)
2. Enable Authentication with Email/Password
3. Create a Firestore database
4. Enable Firebase Cloud Messaging
5. Download `google-services.json` for Android and `GoogleService-Info.plist` for iOS
6. Place the files in their respective directories:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`

### Cloudinary Setup

1. Create a Cloudinary account at [Cloudinary](https://cloudinary.com)
2. Get your cloud name and create an unsigned upload preset
3. Update the constants in `lib/core/constants.dart`:
   \`\`\`dart
   static const String cloudinaryCloudName = 'your_cloud_name';
   static const String cloudinaryUploadPreset = 'your_upload_preset';
   \`\`\`

### Installation

1. Clone the repository
2. Install dependencies:
   \`\`\`bash
   flutter pub get
   \`\`\`
3. Run the app:
   \`\`\`bash
   flutter run
   \`\`\`

## Project Structure

\`\`\`
lib/
├── main.dart
├── app/
│   ├── app.dart
│   └── router.dart
├── core/
│   ├── theme.dart
│   ├── constants.dart
│   └── utils.dart
├── data/
│   ├── models/
│   │   ├── user_model.dart
│   │   └── request_model.dart
│   └── services/
│       ├── auth_service.dart
│       ├── firestore_service.dart
│       └── cloudinary_service.dart
└── features/
    ├── auth/
    ├── home/
    ├── donors/
    ├── requests/
    ├── profile/
    └── drawer/
\`\`\`

## Firestore Security Rules

\`\`\`javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
      allow read: if request.auth != null;
    }
    
    match /requests/{requestId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == resource.data.createdBy;
      allow create: if request.auth != null;
    }
    
    match /donations/{donationId} {
      allow read, write: if request.auth != null;
    }
  }
}
\`\`\`

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is licensed under the MIT License.
