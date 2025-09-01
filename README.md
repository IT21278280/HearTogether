# HearTogether – Flutter + Firebase Matrimony App

A complete inclusive matrimony/dating app for the hearing-impaired community with accessibility features, multilingual support, and modern UI. Built with Flutter 3.22+ and Firebase, featuring real-time matching, chat functionality, and comprehensive admin dashboard.

## 🌟 Features

### Mobile App (Android/iOS/Web)
- **Multilingual Support**: Sinhala, Tamil, and English
- **Accessibility Features**: 
  - Speech-to-text (STT) for voice input
  - Text-to-speech (TTS) for audio output
  - Haptic feedback (vibration)
  - Auto-captions for video calls (planned)
- **Core Features**:
  - Profile matching and discovery with swipe interface
  - Real-time chat with accessibility tools
  - Community posts and articles
  - Video calling with WebRTC
  - User verification system
  - Location-based matching (up to 1000km radius)
  - Like/Skip functionality with match notifications
  - Profile preferences and filtering

### Admin Dashboard (Flutter Web)
- User management and moderation
- Community post management
- Reports and content moderation
- Analytics dashboard
- Real-time data management

## 🎨 Design System

**Color Palette:**
- Deep Blue: `#0A2647`
- Sky Blue: `#2C74B3` 
- Gold: `#F4C430`
- Off-White: `#F7F8FA`
- Slate: `#5C6B73`

## 🏗️ Architecture

```
heartogether/
├─ apps/
│  ├─ heartogether_app/              # User mobile app (Flutter)
│  │  ├─ lib/
│  │  │  ├─ models/                  # Data models (UserProfile, etc.)
│  │  │  ├─ services/                # Firebase services (MatchService, etc.)
│  │  │  ├─ screens/                 # UI screens
│  │  │  │  ├─ auth/                 # Authentication screens
│  │  │  │  ├─ match/                # Discover, matches screens
│  │  │  │  ├─ profile/              # Profile management
│  │  │  │  └─ community/            # Community features
│  │  │  ├─ theme/                   # App theme and styling
│  │  │  └─ l10n/                    # Localization files
│  │  └─ pubspec.yaml
│  └─ heartogether_admin/            # Admin web dashboard
├─ firebase/
│  ├─ firestore.rules               # Database security rules
│  ├─ firestore.indexes.json        # Database indexes
│  └─ storage.rules                 # Storage security rules
├─ functions/                        # Firebase Cloud Functions
│  ├─ index.js                      # Main functions file
│  └─ package.json
└─ README.md
```

## 🔥 Firebase Data Model

### Collections

**users/{uid}**
- displayName, photoUrl, dob, gender, location
- hearingLevel: "mild|moderate|severe"
- bio, education, job
- languages: ["si","ta","en"]
- preferences: { ageMin, ageMax, locationRadiusKm, gender }
- verified: boolean, createdAt, updatedAt

**profiles/{uid}** (public subset)
- name, age, job, city, photoUrl, hearingLevel, shortBio

**conversations/{convId}**
- members: [uidA, uidB], lastMessage, updatedAt
- messages/{messageId}: senderId, text, voiceUrl?, sttText?, timestamp

**community_posts/{postId}**
- authorId, title, body, tags, createdAt

**reports/{id}**
- type: 'user'|'message'|'post', targetId, reason, reporterId, status

## 🚀 Getting Started

### Prerequisites
- Flutter 3.22+
- Dart 3+
- Node.js 18+
- Firebase CLI: `npm i -g firebase-tools`
- FlutterFire CLI: `dart pub global activate flutterfire_cli`

### Setup Instructions

1. **Firebase Setup**
```bash
# Create Firebase project
firebase login
firebase projects:create heartogether-prod
firebase use heartogether-prod
```

2. **Configure FlutterFire**
```bash
# For mobile app
cd apps/heartogether_app
flutterfire configure --project=heartogether-prod --platforms=android,ios,web

# For admin app
cd ../heartogether_admin
flutterfire configure --project=heartogether-prod --platforms=web
```

3. **Install Dependencies**
```bash
# Mobile app
cd apps/heartogether_app
flutter pub get

# Admin app
cd ../heartogether_admin
flutter pub get
```

4. **Deploy Security Rules**
```bash
firebase deploy --only firestore:rules,storage
```

### Running the Apps

**Mobile App:**
```bash
cd apps/heartogether_app
flutter run -d chrome   # Web
flutter run -d android  # Android
flutter run -d ios      # iOS
```

**Admin Dashboard:**
```bash
cd apps/heartogether_admin
flutter run -d chrome
```

## 📱 App Flow

1. **Welcome Screen** - Language selection and authentication
2. **Authentication** - Sign in/Sign up with email
3. **Onboarding** - Profile creation with hearing level
4. **Profile Completion** - Detailed profile setup (bio, interests, photos)
5. **Home Shell** - Bottom navigation with 4 tabs:
   - **Discover**: Swipe through potential matches with preferences button and like/skip actions
   - **Matches**: View mutual matches and start conversations
   - **Community**: Articles and discussion posts
   - **Profile**: User settings, preferences, and liked profiles

## 🔧 Key Technologies

- **Frontend**: Flutter 3.22+ with Material 3
- **Backend**: Firebase (Auth, Firestore, Storage, Functions)
- **State Management**: Riverpod
- **Routing**: GoRouter with nested navigation
- **Accessibility**: speech_to_text, flutter_tts, vibration
- **Video Calls**: flutter_webrtc
- **UI**: Google Fonts (Nunito), Lottie animations
- **Location Services**: Geolocator for distance-based matching
- **Image Handling**: Firebase Storage for profile photos
- **Real-time Updates**: StreamBuilder for live data
- **Form Validation**: Built-in Flutter validators

## 🌐 Accessibility Features

### Speech-to-Text (STT)
- Voice input in chat messages
- Real-time transcription
- Multi-language support

### Text-to-Speech (TTS)
- Read messages aloud
- Configurable speech rate
- Language-specific voices

### Haptic Feedback
- Message sent confirmation
- UI interaction feedback
- Customizable vibration patterns

### Visual Accessibility
- High contrast colors
- Large touch targets
- Clear typography with Nunito font

## 🛡️ Security & Privacy

- **Firestore Rules**: User-based access control
- **Storage Rules**: User-specific file uploads
- **Authentication**: Firebase Auth with email/password
- **Data Validation**: Client and server-side validation
- **Content Moderation**: Admin dashboard for reports

## 🚀 Deployment

### Mobile App
- **Android**: Build APK/AAB for Google Play Store
- **iOS**: Build IPA for Apple App Store  
- **Web**: Deploy to Firebase Hosting

### Admin Dashboard
- Deploy to Firebase Hosting or Netlify
- Restrict access with Firebase Auth admin claims

## 🚀 Recent Updates

- **Discover Screen Improvements**: Added preferences button to app bar, simplified action buttons (removed super like)
- **Match Service**: Implemented like, skip, and super like functionality with Firebase integration
- **Profile Management**: Enhanced profile completion flow with interests and bio sections
- **UI/UX Enhancements**: Modern Material 3 design with gradient backgrounds and rounded corners
- **Error Handling**: Comprehensive error handling and loading states throughout the app
- **Code Quality**: Fixed deprecated Flutter API usage for better compatibility

## 📈 Future Enhancements

- **AI Matchmaking**: ML-based compatibility scoring
- **Advanced Video Features**: Real-time captions, sign language detection
- **Push Notifications**: Match alerts, message notifications
- **Phone Verification**: SMS-based verification
- **Premium Features**: Profile boost, advanced filters
- **Events Module**: Community meetups and events
- **Image Moderation**: Automated content filtering

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 💬 Support

For support and questions:
- Create an issue in the repository
- Contact the development team
- Check the documentation

---

**HearTogether** - Connecting hearts, bridging differences. 💙
