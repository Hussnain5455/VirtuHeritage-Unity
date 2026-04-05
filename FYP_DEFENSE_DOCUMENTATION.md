# 🏛️ VirtuHeritage - FYP Defense Documentation

## Complete System Architecture & Firebase Integration Guide

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [Firebase Services Used](#2-firebase-services-used)
3. [Firebase Connection Setup](#3-firebase-connection-setup)
4. [Firestore Database Structure](#4-firestore-database-structure)
5. [Authentication Flow](#5-authentication-flow)
6. [Manage Monuments Flow](#6-manage-monuments-flow)
7. [Manage Quiz Flow](#7-manage-quiz-flow)
8. [Upload Media Flow](#8-upload-media-flow)
9. [CRUD Operations Summary](#9-crud-operations-summary)
10. [Security & Error Handling](#10-security--error-handling)
11. [App Navigation Flow](#11-app-navigation-flow)
12. [Key Technical Points](#12-key-technical-points)
13. [Potential Defense Questions & Answers](#13-potential-defense-questions--answers)

---

## 1. Project Overview

**VirtuHeritage** is a Flutter-based Heritage Preservation application that allows administrators to manage historical monuments, educational quizzes, and panoramic media content. The application uses Firebase as the complete backend solution.

### Key Features:
- Admin authentication and dashboard
- Monument management (CRUD operations)
- Quiz management system
- Panoramic media upload for VR/AR experiences
- Real-time data synchronization
- Cross-platform support (Web, Android, iOS, Windows, macOS)

### Technology Stack:
| Component | Technology |
|-----------|------------|
| Frontend | Flutter (Dart) |
| Backend | Firebase |
| Database | Cloud Firestore |
| Storage | Firebase Storage |
| Authentication | Firebase Auth + Custom Admin Auth |

---

## 2. Firebase Services Used

The application utilizes **3 core Firebase services**:

### 2.1 Firebase Authentication
- **Purpose:** User registration and login
- **Methods Used:**
  - `createUserWithEmailAndPassword()` - For user signup
  - `signInWithEmailAndPassword()` - For user signin
  - `signOut()` - For logout
  - `authStateChanges()` - For monitoring auth state

### 2.2 Cloud Firestore
- **Purpose:** NoSQL database for storing all application data
- **Database Name:** `newdatabase` (custom named database)
- **Collections:**
  - `admin` - Admin credentials
  - `users` - User profiles
  - `monuments` - Heritage site data
  - `quizzes` - Quiz questions and answers
  - `locations` - Panoramic media metadata

### 2.3 Firebase Storage
- **Purpose:** Store images and media files
- **Folders:**
  - `monuments/` - Monument images
  - Root folder - Panoramic images

---

## 3. Firebase Connection Setup

### 3.1 Firebase Initialization (main.dart)

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Disable Firestore persistence to avoid offline caching issues
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: false,
  );
  
  runApp(MyApp());
}
```

**Explanation:**
1. `WidgetsFlutterBinding.ensureInitialized()` - Ensures Flutter is ready before Firebase
2. `Firebase.initializeApp()` - Connects to Firebase project using platform-specific credentials
3. `persistenceEnabled: false` - Disables offline caching for consistent data

### 3.2 Platform-Specific Configuration (firebase_options.dart)

The app automatically selects the correct Firebase configuration based on the platform:

```dart
static FirebaseOptions get currentPlatform {
  if (kIsWeb) return web;
  switch (defaultTargetPlatform) {
    case TargetPlatform.android: return android;
    case TargetPlatform.iOS: return ios;
    case TargetPlatform.macOS: return macos;
    case TargetPlatform.windows: return windows;
    // ...
  }
}
```

**Firebase Project Details:**
- Project ID: `virtuheritage-4cbd9`
- Auth Domain: `virtuheritage-4cbd9.firebaseapp.com`
- Storage Bucket: `virtuheritage-4cbd9.firebasestorage.app`

### 3.3 FirebaseService Singleton Pattern

```dart
class FirebaseService {
  // Singleton instance - only ONE instance exists
  static final FirebaseService _instance = FirebaseService._internal();

  FirebaseService._internal();

  factory FirebaseService() {
    return _instance;
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: 'newdatabase',  // Custom database name
  );
  final FirebaseStorage _storage = FirebaseStorage.instance;
}
```

**Why Singleton Pattern?**
- Ensures only ONE instance of FirebaseService exists throughout the app lifecycle
- All screens share the same Firebase connection
- Maintains consistent admin login state across screens
- Efficient resource management

---

## 4. Firestore Database Structure

### 4.1 Collection Schema

#### `admin` Collection
```
admin/
  └── admin1 (document)
        ├── email: "admin@example.com"
        └── password: "adminpassword"
```

#### `users` Collection
```
users/
  └── {userId} (document)
        ├── uid: "user_unique_id"
        ├── name: "User Name"
        ├── email: "user@email.com"
        ├── createdAt: Timestamp
        └── updatedAt: Timestamp
```

#### `monuments` Collection
```
monuments/
  └── {documentId} (document)
        ├── name: "Badshahi Masjid"
        ├── description: "Historical mosque..."
        ├── imageUrl: "https://firebase-storage-url..."
        ├── createdAt: Timestamp
        └── updatedAt: Timestamp
```

#### `quizzes` Collection
```
quizzes/
  └── {documentId} (document)
        ├── question: "When was Lahore Fort built?"
        ├── options: ["1566", "1600", "1700", "1800"]
        ├── answer: "1566"
        ├── correctIndex: 0
        ├── userId: "admin"
        ├── createdAt: Timestamp
        └── updatedAt: Timestamp
```

#### `locations` Collection
```
locations/
  └── {documentName} (document)
        ├── name: "Lahore Fort Main Gate"
        └── pano_filename: "lahore_fort_360.jpg"
```

---

## 5. Authentication Flow

### 5.1 Admin Sign-In Flow

**File:** `signin_screen.dart` → `firebase_service.dart`

```
┌──────────────────────────────────────────────────────────────┐
│                    ADMIN SIGN-IN FLOW                        │
└──────────────────────────────────────────────────────────────┘

User enters email & password in SignInScreen
                    │
                    ▼
        _handleSignIn() is called
                    │
                    ▼
    _firebaseService.adminSignIn(email, password)
                    │
                    ▼
┌───────────────────────────────────────────────────────────────┐
│ FirebaseService.adminSignIn():                                │
│                                                               │
│ 1. Fetch admin document from Firestore                        │
│    DocumentSnapshot adminDoc = await _firestore               │
│        .collection('admin')                                   │
│        .doc('admin1')                                         │
│        .get();                                                │
│                                                               │
│ 2. Extract stored credentials                                 │
│    storedEmail = adminData['email']                           │
│    storedPassword = adminData['password']                     │
│                                                               │
│ 3. Compare with entered credentials                           │
│    if (email == storedEmail && password == storedPassword)    │
│                                                               │
│ 4. Set admin login status                                     │
│    _isAdminLoggedIn = true;                                   │
└───────────────────────────────────────────────────────────────┘
                    │
          ┌────────┴────────┐
          │                 │
    Success ✓          Failure ✗
          │                 │
          ▼                 ▼
Navigate to          Show error
AdminDashboard       SnackBar
```

**Code Implementation:**

```dart
Future<Map<String, dynamic>> adminSignIn({
  required String email,
  required String password,
}) async {
  try {
    // Read admin credentials from Firestore
    DocumentSnapshot adminDoc = await _firestore
        .collection('admin')
        .doc('admin1')
        .get();
    
    if (!adminDoc.exists) {
      return {'success': false, 'message': 'Admin credentials not found'};
    }
    
    final adminData = adminDoc.data() as Map<String, dynamic>;
    final storedEmail = adminData['email'] ?? '';
    final storedPassword = adminData['password'] ?? '';
    
    // Verify credentials
    if (email == storedEmail && password == storedPassword) {
      _isAdminLoggedIn = true;
      return {
        'success': true,
        'message': 'Admin signed in successfully',
      };
    } else {
      return {'success': false, 'message': 'Invalid email or password'};
    }
  } catch (e) {
    return {'success': false, 'message': 'Error: ${e.toString()}'};
  }
}
```

### 5.2 User Sign-Up Flow

**File:** `signup_screen.dart` → `firebase_service.dart`

```
┌──────────────────────────────────────────────────────────────┐
│                    USER SIGN-UP FLOW                         │
└──────────────────────────────────────────────────────────────┘

User fills signup form (name, email, password)
                    │
                    ▼
        _firebaseService.signUp()
                    │
                    ▼
┌───────────────────────────────────────────────────────────────┐
│ Step 1: Create Firebase Auth Account                          │
│                                                               │
│ UserCredential userCredential = await _auth                   │
│     .createUserWithEmailAndPassword(                          │
│         email: email,                                         │
│         password: password,                                   │
│     );                                                        │
└───────────────────────────────────────────────────────────────┘
                    │
                    ▼
┌───────────────────────────────────────────────────────────────┐
│ Step 2: Save User Profile to Firestore                        │
│                                                               │
│ await _firestore.collection('users').doc(user.uid).set({      │
│     'uid': user.uid,                                          │
│     'name': name,                                             │
│     'email': email,                                           │
│     'createdAt': FieldValue.serverTimestamp(),                │
│     'updatedAt': FieldValue.serverTimestamp(),                │
│ });                                                           │
└───────────────────────────────────────────────────────────────┘
                    │
                    ▼
            Return success/failure
```

---

## 6. Manage Monuments Flow

### 6.1 Complete Data Flow Diagram

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                        MANAGE MONUMENTS ARCHITECTURE                         │
└─────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────┐          ┌─────────────────────┐          ┌─────────────────────┐
│  ManageMonuments    │          │   FirebaseService   │          │   Firebase Cloud    │
│      Screen         │ -------> │    (Singleton)      │ -------> │     Services        │
│                     │          │                     │          │                     │
│ • titleController   │          │ • uploadImage()     │          │ ┌─────────────────┐ │
│ • descController    │          │ • saveMonument()    │          │ │ Firebase Storage│ │
│ • _selectedImage    │          │ • getMonuments()    │          │ │  (Images)       │ │
│ • _pickImage()      │          │ • updateMonument()  │          │ └─────────────────┘ │
│ • _saveMonument()   │          │ • deleteMonument()  │          │                     │
└─────────────────────┘          └─────────────────────┘          │ ┌─────────────────┐ │
                                                                   │ │ Cloud Firestore │ │
                                                                   │ │  (Data)         │ │
                                                                   │ └─────────────────┘ │
                                                                   └─────────────────────┘
```

### 6.2 Save Monument - Step by Step

**Step 1: User Picks Image**
```dart
// In manage_monuments.dart
Future<void> _pickImage() async {
  final XFile? photo = await _imagePicker.pickImage(
    source: ImageSource.gallery,
  );
  if (photo != null) {
    final bytes = await photo.readAsBytes();
    setState(() {
      _selectedImageBytes = bytes;
      _selectedImage = File(photo.path);
      _imagePlaceholder = photo.name;
    });
  }
}
```

**Step 2: Upload Image to Firebase Storage**
```dart
// In firebase_service.dart
Future<String?> uploadMonumentImage({
  required File imageFile,
  required String monumentName,
}) async {
  try {
    // Generate unique filename
    String fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(imageFile.path)}';
    
    // Create storage reference
    Reference ref = _storage.ref().child('monuments/$fileName');
    
    // Set content type
    String contentType = _getContentType(imageFile.path);
    SettableMetadata metadata = SettableMetadata(contentType: contentType);
    
    // Upload file
    TaskSnapshot uploadTask = await ref.putFile(imageFile, metadata);
    
    // Get download URL
    String downloadUrl = await uploadTask.ref.getDownloadURL();
    return downloadUrl;
  } catch (e) {
    return null;
  }
}
```

**Step 3: Save Monument Data to Firestore**
```dart
// In firebase_service.dart
Future<Map<String, dynamic>> saveMonument({
  required String name,
  required String description,
  required String? imageUrl,
}) async {
  try {
    // Check admin authentication
    if (!_isAdminLoggedIn) {
      return {'success': false, 'message': 'Admin not logged in'};
    }

    // Add document to monuments collection
    DocumentReference docRef = await _firestore.collection('monuments').add({
      'name': name,
      'description': description,
      'imageUrl': imageUrl ?? '',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return {
      'success': true,
      'id': docRef.id,
      'message': 'Monument saved successfully',
    };
  } catch (e) {
    return {'success': false, 'message': 'Error: ${e.toString()}'};
  }
}
```

### 6.3 Get Monuments (Real-time Stream)

```dart
// Returns real-time stream of monuments
Stream<QuerySnapshot> getMonumentsStream() {
  return _firestore
      .collection('monuments')
      .orderBy('createdAt', descending: true)  // Newest first
      .snapshots();  // Real-time updates
}
```

**Usage in UI:**
```dart
StreamBuilder<QuerySnapshot>(
  stream: _firebaseService.getMonumentsStream(),
  builder: (context, snapshot) {
    if (snapshot.hasData) {
      final monuments = snapshot.data!.docs;
      return ListView.builder(
        itemCount: monuments.length,
        itemBuilder: (context, index) {
          final data = monuments[index].data() as Map<String, dynamic>;
          return MonumentCard(
            name: data['name'],
            description: data['description'],
            imageUrl: data['imageUrl'],
          );
        },
      );
    }
    return CircularProgressIndicator();
  },
)
```

---

## 7. Manage Quiz Flow

### 7.1 Quiz Management Architecture

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          MANAGE QUIZ ARCHITECTURE                            │
└─────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────┐          ┌─────────────────────┐          ┌─────────────────────┐
│   ManageQuizScreen  │          │   FirebaseService   │          │  Cloud Firestore    │
│                     │ -------> │                     │ -------> │                     │
│ • _questionCtrl     │          │ • saveQuiz()        │          │  quizzes collection │
│ • _answerCtrl       │          │ • getQuizzesStream()│          │                     │
│ • _optionCtrls[]    │          │ • updateQuiz()      │          │  Document Structure:│
│ • _correctIndex     │          │ • deleteQuiz()      │          │  {                  │
│                     │          │                     │          │    question: String │
│ UI Components:      │          │                     │          │    options: Array   │
│ • Question TextField│          │                     │          │    answer: String   │
│ • Options List      │          │                     │          │    correctIndex: Int│
│ • Radio Buttons     │          │                     │          │    createdAt: Time  │
│ • Save Button       │          │                     │          │  }                  │
└─────────────────────┘          └─────────────────────┘          └─────────────────────┘
```

### 7.2 Save Quiz Implementation

```dart
// In manage_quiz.dart - Called when user clicks Save
Future<void> _saveQuiz() async {
  final q = _questionCtrl.text.trim();
  final answer = _answerCtrl.text.trim();
  final options = _optionCtrls
      .map((c) => c.text.trim())
      .where((s) => s.isNotEmpty)
      .toList();

  // Validation
  if (q.isEmpty || options.length < 2) {
    setState(() => _message = 'Provide a question and at least 2 options.');
    return;
  }

  // Call FirebaseService
  final result = await _firebaseService.saveQuiz(
    question: q,
    options: options,
    answer: answer,
    correctIndex: _correctIndex,
  );

  if (result['success']) {
    // Clear form and show success
    _questionCtrl.clear();
    _answerCtrl.clear();
    for (final c in _optionCtrls) { c.clear(); }
  }
}
```

```dart
// In firebase_service.dart
Future<Map<String, dynamic>> saveQuiz({
  required String question,
  required List<String> options,
  required String answer,
  required int correctIndex,
}) async {
  try {
    // Admin authentication check
    if (!_isAdminLoggedIn) {
      return {'success': false, 'message': 'Admin not logged in'};
    }
    
    // Save to Firestore with timeout
    DocumentReference docRef = await _firestore.collection('quizzes').add({
      'question': question,
      'options': options,
      'answer': answer,
      'correctIndex': correctIndex,
      'userId': _auth.currentUser?.uid ?? 'admin',
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }).timeout(Duration(seconds: 8));

    return {
      'success': true,
      'id': docRef.id,
      'message': 'Quiz saved successfully',
    };
  } catch (e) {
    return {'success': false, 'message': 'Error: ${e.toString()}'};
  }
}
```

### 7.3 Delete Quiz Implementation

```dart
// In manage_quiz.dart
void _deleteQuiz(String quizId) async {
  // Show confirmation dialog
  final confirm = await showDialog<bool>(
    context: context,
    builder: (BuildContext context) {
      return AlertDialog(
        title: Text('Delete Quiz'),
        content: Text('Are you sure you want to delete this quiz?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Delete'),
          ),
        ],
      );
    },
  );

  if (confirm == true) {
    final result = await _firebaseService.deleteQuiz(quizId);
    // Show result message
  }
}
```

```dart
// In firebase_service.dart
Future<Map<String, dynamic>> deleteQuiz(String quizId) async {
  try {
    await _firestore.collection('quizzes').doc(quizId).delete();
    return {'success': true, 'message': 'Quiz deleted successfully'};
  } catch (e) {
    return {'success': false, 'message': 'Error: ${e.toString()}'};
  }
}
```

---

## 8. Upload Media Flow

### 8.1 Purpose
Upload 360° panoramic images for VR/AR heritage viewing experiences.

### 8.2 Implementation

```dart
// For Mobile/Desktop platforms
Future<Map<String, dynamic>> uploadMedia({
  required String documentName,
  required String name,
  required String panoFilename,
  required File imageFile,
}) async {
  try {
    if (!_isAdminLoggedIn) {
      return {'success': false, 'message': 'Admin not logged in'};
    }

    // Step 1: Upload image to Storage ROOT folder
    String fileName = panoFilename;
    Reference ref = _storage.ref().child(fileName);
    
    String contentType = _getContentType(imageFile.path);
    SettableMetadata metadata = SettableMetadata(contentType: contentType);
    
    await ref.putFile(imageFile, metadata);

    // Step 2: Save metadata to Firestore locations collection
    await _firestore.collection('locations').doc(documentName).set({
      'name': name,
      'pano_filename': panoFilename,
    });

    return {'success': true, 'message': 'Media uploaded successfully'};
  } catch (e) {
    return {'success': false, 'message': 'Error: ${e.toString()}'};
  }
}

// For Web platform (uses bytes instead of File)
Future<Map<String, dynamic>> uploadMediaWeb({
  required String documentName,
  required String name,
  required String panoFilename,
  required Uint8List imageBytes,
  required String imageName,
}) async {
  // Similar implementation using putData() instead of putFile()
  TaskSnapshot uploadTask = await ref.putData(imageBytes, metadata);
}
```

---

## 9. CRUD Operations Summary

| Feature | Create | Read | Update | Delete |
|---------|--------|------|--------|--------|
| **Monuments** | `saveMonument()` | `getMonumentsStream()` | `updateMonument()` | `deleteMonument()` |
| **Quizzes** | `saveQuiz()` | `getQuizzesStream()` | `updateQuiz()` | `deleteQuiz()` |
| **Media** | `uploadMedia()` | Via locations collection | - | - |
| **Users** | `signUp()` | `getUserData()` | - | - |
| **Admin** | - | `adminSignIn()` (reads) | - | - |

---

## 10. Security & Error Handling

### 10.1 Admin Authentication Check

All CRUD operations include admin verification:

```dart
if (!_isAdminLoggedIn) {
  return {'success': false, 'message': 'Admin not logged in'};
}
```

### 10.2 Timeout Handling

Network operations include timeouts to prevent hanging:

```dart
await _auth.createUserWithEmailAndPassword(
  email: email,
  password: password,
).timeout(
  const Duration(seconds: 15),
  onTimeout: () {
    throw TimeoutException('Firebase auth request timed out after 15 seconds');
  },
);
```

### 10.3 Error Codes Handled

| Error Code | Meaning | User Message |
|------------|---------|--------------|
| `weak-password` | Password < 6 chars | "Password is too weak (minimum 6 characters)" |
| `email-already-in-use` | Duplicate email | "Email is already in use" |
| `invalid-email` | Bad email format | "Invalid email format" |
| `user-not-found` | Email not registered | "No user found with this email" |
| `wrong-password` | Incorrect password | "Wrong password" |
| `permission-denied` | Firestore rules | "Permission denied. Check your Firestore security rules." |

### 10.4 Content Type Detection

Automatic MIME type detection for image uploads:

```dart
String _getContentType(String filePath) {
  final extension = filePath.toLowerCase().split('.').last;
  switch (extension) {
    case 'jpg':
    case 'jpeg': return 'image/jpeg';
    case 'png': return 'image/png';
    case 'gif': return 'image/gif';
    case 'webp': return 'image/webp';
    default: return 'image/jpeg';
  }
}
```

---

## 11. App Navigation Flow

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           APP NAVIGATION FLOW                                │
└─────────────────────────────────────────────────────────────────────────────┘

                              ┌─────────────────┐
                              │  SplashScreen   │
                              │      (/)        │
                              └────────┬────────┘
                                       │
                                       ▼
                     ┌─────────────────────────────────┐
                     │                                 │
                     ▼                                 ▼
            ┌─────────────────┐              ┌─────────────────┐
            │  SignInScreen   │◄────────────►│  SignUpScreen   │
            │   (/signin)     │              │   (/signup)     │
            └────────┬────────┘              └─────────────────┘
                     │
                     │ Admin Login Success
                     ▼
            ┌─────────────────┐
            │ AdminDashboard  │
            │(/admindashboard)│
            └────────┬────────┘
                     │
       ┌─────────────┼─────────────┬─────────────┐
       │             │             │             │
       ▼             ▼             ▼             ▼
┌──────────────┐ ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
│   Manage     │ │    Manage    │ │    Upload    │ │    Other     │
│  Monuments   │ │     Quiz     │ │    Media     │ │   Features   │
│(/managemonu- │ │ (/managequiz)│ │(/uploadMedia)│ │  (Coming     │
│   ments)     │ │              │ │              │ │   Soon)      │
└──────────────┘ └──────────────┘ └──────────────┘ └──────────────┘
```

### Route Definitions (main.dart):

```dart
routes: {
  '/': (context) => SplashScreen(),
  '/signup': (context) => SignUpScreen(),
  '/signin': (context) => SignInScreen(),
  '/admindashboard': (context) => AdminDashboard(),
  '/managemonuments': (context) => ManageMonumentsScreen(),
  '/managequiz': (context) => ManageQuizScreen(),
  '/uploadMedia': (context) => UploadMediaScreen(),
}
```

---

## 12. Key Technical Points

### 12.1 Design Patterns Used

| Pattern | Usage | Benefit |
|---------|-------|---------|
| **Singleton** | FirebaseService | Single instance, shared state |
| **Factory** | FirebaseService() | Controlled instantiation |
| **Observer** | Stream snapshots | Real-time updates |

### 12.2 Flutter Features Used

- **StatefulWidget** - For screens with changing data
- **setState()** - Local state management
- **AnimationController** - Smooth UI transitions
- **StreamBuilder** - Real-time Firestore data
- **FadeTransition/SlideTransition** - Animated transitions

### 12.3 Cross-Platform Support

| Platform | Image Upload Method | Notes |
|----------|---------------------|-------|
| Android/iOS | `putFile(File)` | Direct file access |
| Web | `putData(Uint8List)` | Bytes-based upload |
| Windows/macOS | `putFile(File)` | Desktop file access |

---

## 13. Potential Defense Questions & Answers

### Q1: Why use Singleton pattern for FirebaseService?

**Answer:** 
The Singleton pattern ensures only ONE instance of FirebaseService exists throughout the application lifecycle. This provides:
- Consistent admin login state (`_isAdminLoggedIn`) across all screens
- Efficient resource usage - no duplicate Firebase connections
- Centralized Firebase operations management

### Q2: How is admin authentication different from user authentication?

**Answer:**
- **User Authentication:** Uses Firebase Auth's built-in `signInWithEmailAndPassword()` method, which validates against Firebase's secure authentication system.
- **Admin Authentication:** Uses custom Firestore-based verification. Admin credentials are stored in `admin/admin1` document and compared manually. This allows admin access without creating a Firebase Auth account.

### Q3: How does real-time data synchronization work?

**Answer:**
Firestore's `snapshots()` method returns a Stream that automatically emits new data whenever the collection changes:
```dart
_firestore.collection('quizzes').snapshots()
```
The UI uses `StreamBuilder` to listen to this stream and rebuild when data changes. No manual refresh needed.

### Q4: Why are there separate methods for web and mobile image upload?

**Answer:**
Web browsers have security restrictions that prevent direct file system access. The differences:
- **Mobile/Desktop:** Can use `File` object with `putFile()`
- **Web:** Must use `Uint8List` bytes with `putData()`

### Q5: What happens if Firestore write fails during signup?

**Answer:**
The signup process is designed to be resilient:
```dart
try {
  await _firestore.collection('users').doc(user.uid).set({...});
} catch (firestoreError) {
  // Don't block signup if Firestore fails
  // User can still sign in with Firebase Auth
}
```
Firebase Auth account creation is prioritized; Firestore profile storage is optional.

### Q6: How do you ensure data consistency?

**Answer:**
- `FieldValue.serverTimestamp()` ensures consistent timestamps across devices
- Timeout handling prevents hanging operations
- Error handling with specific error codes
- Admin check before write operations

### Q7: What is the purpose of the custom database name 'newdatabase'?

**Answer:**
```dart
final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
  app: Firebase.app(),
  databaseId: 'newdatabase',
);
```
This connects to a specific named Firestore database instead of the default `(default)` database. This allows:
- Separate security rules
- Isolated data from other applications
- Different configuration options

---

## Project Files Summary

| File | Purpose |
|------|---------|
| `main.dart` | App entry point, Firebase initialization, routes |
| `firebase_options.dart` | Platform-specific Firebase configuration |
| `firebase_service.dart` | All Firebase operations (Auth, Firestore, Storage) |
| `signin_screen.dart` | Admin login UI |
| `signup_screen.dart` | User registration UI |
| `admin_dashboard.dart` | Admin control panel |
| `manage_monuments.dart` | Monument CRUD UI |
| `manage_quiz.dart` | Quiz CRUD UI |
| `upload_media.dart` | Panoramic media upload UI |
| `splash_screen.dart` | App loading screen |

---

## Conclusion

VirtuHeritage demonstrates a complete Flutter application with Firebase backend integration, featuring:
- Secure authentication (both Firebase Auth and custom admin auth)
- Real-time database operations with Cloud Firestore
- Media storage with Firebase Storage
- Cross-platform support
- Clean architecture with Singleton pattern
- Comprehensive error handling

The application successfully preserves and presents cultural heritage through digital means, making historical monuments accessible to users through an interactive mobile/web experience.

---

*Document prepared for FYP Defense - VirtuHeritage Project*
*Date: December 2025*
