# Firebase Setup Instructions

## Problem: "Missing or insufficient permissions" when saving workout sessions

This error occurs because Firestore security rules are not properly configured. Follow these steps to fix it:

## 1. Deploy Firestore Security Rules

### Option A: Using Firebase CLI (Recommended)
```bash
# Install Firebase CLI if not already installed
npm install -g firebase-tools

# Login to Firebase
firebase login

# Initialize Firebase in your project (if not already done)
firebase init firestore

# Deploy the security rules
firebase deploy --only firestore:rules
```

### Option B: Using Firebase Console (Manual)
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: `v02health`
3. Go to **Firestore Database** → **Rules**
4. Replace the existing rules with the content from `firestore.rules`
5. Click **Publish**

## 2. Deploy Storage Rules (for PDF uploads)
```bash
firebase deploy --only storage:rules
```

## 3. Deploy Firestore Indexes (for better performance)
```bash
firebase deploy --only firestore:indexes
```

## 4. Verify Authentication is Working

Make sure your app is properly authenticated:
- Check that `auth.currentUser?.uid` is not nil
- Verify the user is logged in before trying to save workouts

## 5. Test the Fix

After deploying the rules:
1. Run the app in simulator
2. Complete a workout session
3. Try to save it
4. The error should be resolved

## Security Rules Explanation

The rules in `firestore.rules` allow:
- Users to read/write their own user document
- Users to read/write their own workouts in subcollection
- Users to read/write their own lab tests
- Public read access to leaderboard (but only own writes)
- Proper friend relationship permissions

## Troubleshooting

If you still get permission errors:
1. Check Firebase Console → Authentication → Users (make sure user exists)
2. Check Firebase Console → Firestore → Data (verify structure)
3. Check Xcode console for detailed error messages
4. Verify `GoogleService-Info.plist` is properly added to the project

## Project Structure
```
VO2_Health/
├── firestore.rules          # Security rules
├── firestore.indexes.json   # Database indexes
├── storage.rules           # Storage security rules
├── firebase.json           # Firebase configuration
└── FIREBASE_SETUP.md       # This file
```
