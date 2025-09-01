# Firebase Testing Guide for HearTogether

## Overview
This guide helps you test Firebase connectivity, authentication, and sample data population for the HearTogether app.

## Quick Start

### 1. Run the App
```bash
cd apps/heartogether_app
flutter run -d chrome --web-port 8080
```

### 2. Access Firebase Test Screen
1. Navigate to Profile tab (top-right icon)
2. Scroll down to find "Firebase Test (Debug)" option
3. Tap to open the Firebase testing interface

### 3. Test Firebase Features

#### Test Firebase Connection
- Verifies Firebase is properly initialized
- Checks authentication state
- Shows current user status

#### Test Email Sign Up
- Creates a test user account
- Tests user profile creation
- Verifies authentication flow

#### Populate Sample Data
- Adds 8 sample user profiles to Firebase
- Creates sample likes and matches
- Populates realistic user data with bios

#### Test Profile Discovery
- Loads profiles from Firebase
- Tests the matching algorithm
- Verifies data retrieval

## Sample User Profiles Created

The system creates 8 diverse user profiles:

1. **Nadee Silva** (28, Software Engineer, Colombo)
   - Hard of hearing
   - Interests: Reading, Travel, Photography, Cooking, Music

2. **Kasun Perera** (32, Teacher, Kandy)
   - Deaf
   - Interests: Art, Teaching, Nature, Sign Language, Movies

3. **Priya Rajapaksha** (26, Graphic Designer, Galle)
   - Cochlear implant user
   - Interests: Design, Beach, Yoga, Dancing, Coffee

4. **Saman Fernando** (30, Business Owner, Negombo)
   - Hard of hearing
   - Interests: Business, Food, Family, Technology, Sports

5. **Dilani Wickramasinghe** (29, Nurse, Matara)
   - Hearing
   - Interests: Healthcare, Gardening, Volunteering, Reading, Meditation

6. **Ravi Jayawardena** (35, Accountant, Jaffna)
   - Deaf
   - Interests: Cricket, Finance, Family Time, Movies, Travel

7. **Maya Gunasekara** (27, Veterinarian, Anuradhapura)
   - Hard of hearing
   - Interests: Animals, Nature, Hiking, Photography, Volunteering

8. **Chaminda Rathnayake** (33, Mechanic, Kurunegala)
   - Cochlear implant user
   - Interests: Mechanics, Fishing, Outdoors, Family, Music

## Firebase Collections Structure

### Users Collection (`/users/{uid}`)
```json
{
  "uid": "string",
  "email": "string",
  "displayName": "string",
  "photoURL": "string",
  "age": "number",
  "location": "string",
  "bio": "string",
  "occupation": "string",
  "interests": ["array", "of", "strings"],
  "gender": "string",
  "hearingStatus": "string",
  "latitude": "number",
  "longitude": "number",
  "isProfileComplete": "boolean",
  "createdAt": "timestamp",
  "updatedAt": "timestamp"
}
```

### Likes Collection (`/likes/{uid}`)
```json
{
  "likedUsers": ["array", "of", "user", "ids"],
  "superLikedUsers": ["array", "of", "user", "ids"],
  "skippedUsers": ["array", "of", "user", "ids"],
  "updatedAt": "timestamp"
}
```

### Matches Collection (`/matches/{matchId}`)
```json
{
  "users": ["user1_id", "user2_id"],
  "createdAt": "timestamp",
  "isActive": "boolean",
  "isSuperMatch": "boolean"
}
```

## Testing Authentication

### Email/Password Authentication
1. Use the "Test Email Sign Up" button
2. Creates a unique test account
3. Automatically creates user profile in Firestore
4. Check authentication state in the test screen

### Google Sign-In (Web)
- Configured for web platform
- Uses Firebase Auth with Google provider
- Automatically creates user profile

## Troubleshooting

### Common Issues

#### Firebase Not Initialized
- Check `firebase_options.dart` configuration
- Verify project ID: `heartogether-d783e`
- Ensure Firebase SDK is properly imported

#### Authentication Errors
- Check Firebase Auth is enabled in console
- Verify email/password provider is enabled
- Check Firestore security rules

#### Profile Discovery Issues
- Ensure sample data is populated
- Check Firestore security rules allow reading
- Verify user is authenticated

### Firestore Security Rules
Current rules allow:
- Authenticated users to read all user profiles
- Users to create/update their own profiles
- Public browsing of profiles collection

## Next Steps

After successful testing:
1. Clear sample data using "Clear Sample Data" button
2. Deploy to production Firebase project
3. Configure proper security rules for production
4. Set up proper user onboarding flow

## Firebase Console Access
- Project: `heartogether-d783e`
- Console: https://console.firebase.google.com/project/heartogether-d783e
- Authentication, Firestore, and Storage configured
