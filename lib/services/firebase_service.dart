import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_core/firebase_core.dart';
import 'dart:io';
import 'dart:async';
import 'dart:typed_data';
import 'package:path/path.dart' as path;

const String _firestoreDatabaseId = 'newdatabase';

class FirebaseService {
  // Singleton instance
  static final FirebaseService _instance = FirebaseService._internal();

  FirebaseService._internal();

  factory FirebaseService() {
    return _instance;
  }

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: _firestoreDatabaseId,
  );
  final FirebaseStorage _storage = FirebaseStorage.instance;

  // Track admin login status
  bool _isAdminLoggedIn = false;
  bool get isAdminLoggedIn => _isAdminLoggedIn;

  bool _ensureAdminSession() {
    if (_isAdminLoggedIn) {
      return true;
    }
    if (_auth.currentUser != null) {
      _isAdminLoggedIn = true;
      return true;
    }
    return false;
  }

  // Get current user
  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Helper function to get content type from file extension
  String _getContentType(String filePath) {
    final extension = filePath.toLowerCase().split('.').last;
    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'webp':
        return 'image/webp';
      case 'bmp':
        return 'image/bmp';
      case 'svg':
        return 'image/svg+xml';
      case 'ico':
        return 'image/x-icon';
      case 'tiff':
      case 'tif':
        return 'image/tiff';
      case 'heic':
      case 'heif':
        return 'image/heic';
      default:
        return 'image/jpeg'; // Default fallback
    }
  }

  /// Retry logic for Firebase operations with exponential backoff
  Future<T> _retryOperation<T>(
    Future<T> Function() operation, {
    int maxRetries = 3,
    Duration initialDelay = const Duration(seconds: 1),
    bool Function(Object error)? shouldRetry,
  }) async {
    int retryCount = 0;
    Duration delay = initialDelay;

    while (true) {
      try {
        return await operation();
      } catch (e) {
        final canRetry = shouldRetry?.call(e) ?? _isRetryableError(e);
        if (!canRetry) {
          rethrow;
        }
        retryCount++;
        if (retryCount >= maxRetries) {
          rethrow;
        }
        print('[Firebase] Retry attempt $retryCount after delay ${delay.inSeconds}s due to: $e');
        await Future.delayed(delay);
        delay *= 2; // Exponential backoff
      }
    }
  }

  bool _isRetryableError(Object error) {
    if (error is TimeoutException) {
      return true;
    }

    if (error is FirebaseException) {
      const nonRetryableCodes = {
        'permission-denied',
        'unauthenticated',
        'invalid-argument',
        'failed-precondition',
        'not-found',
      };
      return !nonRetryableCodes.contains(error.code);
    }

    return true;
  }

  // ===== AUTHENTICATION METHODS =====

  /// Sign up with email and password
  Future<Map<String, dynamic>> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      print('[Firebase] Starting signup for email: $email');
      // Create user account with timeout
      print('[Firebase] Calling createUserWithEmailAndPassword...');
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Firebase auth request timed out after 15 seconds');
        },
      );
      print('[Firebase] User created successfully: ${userCredential.user?.uid}');

      User? user = userCredential.user;
      if (user != null) {
        print('[Firebase] Saving user data to Firestore...');
        // Store user data in Firestore with timeout (non-blocking)
        try {
          await _firestore.collection('users').doc(user.uid).set({
            'uid': user.uid,
            'name': name,
            'email': email,
            'createdAt': FieldValue.serverTimestamp(),
            'updatedAt': FieldValue.serverTimestamp(),
          }).timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw TimeoutException('Firestore write timed out after 10 seconds');
            },
          );
          print('[Firebase] User data saved successfully');
        } catch (firestoreError) {
          print('[Firebase] Warning: Could not save user data to Firestore: $firestoreError');
          // Don't block signup if Firestore fails - user can still sign in
        }
        return {'success': true, 'user': user, 'message': 'Account created successfully'};
      }
      return {'success': false, 'message': 'Failed to create account'};
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuthException: ${e.code} - ${e.message}');
      String message = 'An error occurred';
      if (e.code == 'weak-password') {
        message = 'Password is too weak (minimum 6 characters)';
      } else if (e.code == 'email-already-in-use') {
        message = 'Email is already in use';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email format';
      } else if (e.code == 'operation-not-allowed') {
        message = 'Email/password authentication is not enabled';
      } else {
        message = 'Error: ${e.message}';
      }
      return {'success': false, 'message': message};
    } on TimeoutException catch (e) {
      print('Timeout: $e');
      return {'success': false, 'message': 'Request timed out. Check your Firestore security rules.'};
    } on FirebaseException catch (e) {
      print('FirebaseException: ${e.code} - ${e.message}');
      String message = 'Error: ${e.message}';
      if (e.code == 'permission-denied') {
        message = 'Permission denied. Check your Firestore security rules.';
      }
      return {'success': false, 'message': message};
    } catch (e) {
      print('Signup error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Sign in as admin using Firebase Authentication
  Future<Map<String, dynamic>> adminSignIn({
    required String email,
    required String password,
  }) async {
    try {
      print('[Firebase] Starting admin signin for email: $email');
      
      // Use Firebase Auth to sign in
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Firebase auth request timed out after 15 seconds');
        },
      );

      User? user = userCredential.user;
      if (user != null) {
        print('[Firebase] Admin login successful, UID: ${user.uid}');
        _isAdminLoggedIn = true;
        return {
          'success': true,
          'message': 'Admin signed in successfully',
          'adminData': {
            'email': user.email,
            'uid': user.uid,
          },
        };
      }
      return {'success': false, 'message': 'Sign in failed'};
    } on FirebaseAuthException catch (e) {
      print('[Firebase] Admin signin FirebaseAuthException: ${e.code} - ${e.message}');
      String message = 'An error occurred';
      if (e.code == 'user-not-found') {
        message = 'No account found with this email';
      } else if (e.code == 'wrong-password') {
        message = 'Incorrect password';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email format';
      } else if (e.code == 'user-disabled') {
        message = 'This account has been disabled';
      } else if (e.code == 'invalid-credential') {
        message = 'Invalid email or password';
      } else {
        message = 'Error: ${e.message}';
      }
      return {'success': false, 'message': message};
    } on TimeoutException catch (e) {
      print('[Firebase] Admin signin timeout: $e');
      return {'success': false, 'message': 'Connection timed out. Please try again.'};
    } on FirebaseException catch (e) {
      print('[Firebase] Admin signin Firebase error: ${e.code} - ${e.message}');
      return {'success': false, 'message': 'Error: ${e.message}'};
    } catch (e) {
      print('[Firebase] Admin signin error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Sign in with email and password (Firebase Auth)
  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      print('[Firebase] Starting signin for email: $email');
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Firebase auth request timed out after 15 seconds');
        },
      );

      User? user = userCredential.user;
      if (user != null) {
        print('[Firebase] Auth successful, user UID: ${user.uid}');
        print('[Firebase] Attempting to fetch user data from Firestore...');
        try {
          // Try to fetch user data from Firestore (optional, don't block signin)
          DocumentSnapshot userDoc = await _firestore.collection('users').doc(user.uid).get().timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw TimeoutException('Firestore read timed out');
            },
          );
          if (userDoc.exists) {
            print('[Firebase] User data found in Firestore');
            return {'success': true, 'user': user, 'userData': userDoc.data(), 'message': 'Signed in successfully'};
          }
        } catch (firestoreError) {
          print('[Firebase] Firestore error (non-blocking): $firestoreError');
          // Even if Firestore fails, signin was successful, so allow login
          return {'success': true, 'user': user, 'userData': null, 'message': 'Signed in successfully'};
        }
        return {'success': true, 'user': user, 'userData': null, 'message': 'Signed in successfully'};
      }
      return {'success': false, 'message': 'Sign in failed'};
    } on FirebaseAuthException catch (e) {
      print('[Firebase] SignIn FirebaseAuthException - Code: ${e.code}, Message: ${e.message}');
      String message = 'An error occurred';
      if (e.code == 'user-not-found') {
        message = 'No user found with this email';
      } else if (e.code == 'wrong-password') {
        message = 'Wrong password';
      } else if (e.code == 'invalid-email') {
        message = 'Invalid email format';
      } else if (e.code == 'user-disabled') {
        message = 'User account has been disabled';
      } else {
        message = 'Error: ${e.message}';
      }
      return {'success': false, 'message': message};
    } on TimeoutException catch (e) {
      print('[Firebase] Signin Timeout: $e');
      return {'success': false, 'message': 'Request timed out. Check your internet connection.'};
    } on FirebaseException catch (e) {
      print('[Firebase] Signin FirebaseException - Code: ${e.code}, Message: ${e.message}');
      return {'success': false, 'message': 'Error: ${e.message}'};
    } catch (e) {
      print('[Firebase] Signin unknown error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
    _isAdminLoggedIn = false;
  }

  /// Get user data from Firestore
  Future<Map<String, dynamic>?> getUserData(String uid) async {
    try {
      DocumentSnapshot doc = await _firestore.collection('users').doc(uid).get();
      return doc.data() as Map<String, dynamic>?;
    } catch (e) {
      print('Error getting user data: $e');
      return null;
    }
  }

  // ===== MONUMENT METHODS =====

  /// Upload monument image to Firebase Storage
  Future<String?> uploadMonumentImage({
    required File imageFile,
    required String monumentName,
  }) async {
    try {
      String fileName = '${DateTime.now().millisecondsSinceEpoch}_${path.basename(imageFile.path)}';
      Reference ref = _storage.ref().child('monuments/$fileName');
      
      // Get content type based on file extension
      String contentType = _getContentType(imageFile.path);
      SettableMetadata metadata = SettableMetadata(contentType: contentType);
      
      TaskSnapshot uploadTask = await ref.putFile(imageFile, metadata);
      String downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image: $e');
      return null;
    }
  }

  /// Upload monument image to Firebase Storage (Web version using bytes)
  Future<String?> uploadMonumentImageWeb({
    required Uint8List imageBytes,
    required String monumentName,
    required String fileName,
  }) async {
    try {
      String storageName = '${DateTime.now().millisecondsSinceEpoch}_$fileName';
      Reference ref = _storage.ref().child('monuments/$storageName');
      
      // Get content type based on file extension
      String contentType = _getContentType(fileName);
      SettableMetadata metadata = SettableMetadata(contentType: contentType);
      
      TaskSnapshot uploadTask = await ref.putData(imageBytes, metadata);
      String downloadUrl = await uploadTask.ref.getDownloadURL();
      return downloadUrl;
    } catch (e) {
      print('Error uploading image (web): $e');
      return null;
    }
  }

  /// Save monument to Firestore
  Future<Map<String, dynamic>> saveMonument({
    required String name,
    required String description,
    required String? imageUrl,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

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

  /// Get all monuments
  Stream<QuerySnapshot> getMonumentsStream() {
    return _firestore
        .collection('monuments')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get monuments by user
  Stream<QuerySnapshot> getUserMonumentsStream(String userId) {
    return _firestore
        .collection('monuments')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Update monument
  Future<Map<String, dynamic>> updateMonument({
    required String monumentId,
    required String name,
    required String description,
    String? imageUrl,
  }) async {
    try {
      await _firestore.collection('monuments').doc(monumentId).update({
        'name': name,
        'description': description,
        if (imageUrl != null) 'imageUrl': imageUrl,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {'success': true, 'message': 'Monument updated successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Delete monument
  Future<Map<String, dynamic>> deleteMonument(String monumentId) async {
    try {
      await _firestore.collection('monuments').doc(monumentId).delete();
      return {'success': true, 'message': 'Monument deleted successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ===== UPLOAD MEDIA METHODS =====

  /// Upload media (image to Storage, data to Firestore locations collection)
  /// For mobile/desktop platforms
  Future<Map<String, dynamic>> uploadMedia({
    required String documentName,
    required String name,
    required String panoFilename,
    required File imageFile,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      print('[Firebase] Starting media upload...');
      print('[Firebase] Document: $documentName, Name: $name, Pano: $panoFilename');

      // Upload image to Storage root folder
      String fileName = panoFilename;
      Reference ref = _storage.ref().child(fileName);
      
      // Get content type based on file extension
      String contentType = _getContentType(imageFile.path);
      SettableMetadata metadata = SettableMetadata(contentType: contentType);
      
      print('[Firebase] Uploading image to Storage with content type: $contentType');
      await ref.putFile(imageFile, metadata).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Image upload timed out');
        },
      );
      print('[Firebase] Image uploaded successfully');

      // Save data to Firestore locations collection
      print('[Firebase] Saving location data to Firestore...');
      await _firestore.collection('locations').doc(documentName).set({
        'name': name,
        'pano_filename': panoFilename,
      }).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Firestore write timed out');
        },
      );
      print('[Firebase] Location data saved successfully');

      return {
        'success': true,
        'message': 'Media uploaded successfully',
      };
    } on TimeoutException catch (e) {
      print('[Firebase] Upload timeout: $e');
      return {'success': false, 'message': 'Upload timed out. Please try again.'};
    } on FirebaseException catch (e) {
      print('[Firebase] Upload Firebase error: ${e.code} - ${e.message}');
      return {'success': false, 'message': 'Error: ${e.message}'};
    } catch (e) {
      print('[Firebase] Upload error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Upload media for Web platform (using bytes)
  Future<Map<String, dynamic>> uploadMediaWeb({
    required String documentName,
    required String name,
    required String panoFilename,
    required Uint8List imageBytes,
    required String imageName,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      print('[Firebase] Starting web media upload...');
      print('[Firebase] Document: $documentName, Name: $name, Pano: $panoFilename');
      print('[Firebase] Image size: ${imageBytes.length} bytes');

      // Upload image to Storage root folder
      String fileName = panoFilename;
      Reference ref = _storage.ref().child(fileName);
      
      // Get content type based on file extension
      String contentType = _getContentType(imageName);
      
      print('[Firebase] Uploading image to Storage with content type: $contentType');
      
      // Use putData without timeout - let it complete naturally
      TaskSnapshot uploadTask = await ref.putData(
        imageBytes,
        SettableMetadata(contentType: contentType),
      );
      
      print('[Firebase] Image uploaded successfully');
      print('[Firebase] Download URL: ${await uploadTask.ref.getDownloadURL()}');

      // Save data to Firestore locations collection
      print('[Firebase] Saving location data to Firestore...');
      await _firestore.collection('locations').doc(documentName).set({
        'name': name,
        'pano_filename': panoFilename,
      });
      print('[Firebase] Location data saved successfully');

      return {
        'success': true,
        'message': 'Media uploaded successfully',
      };
    } on FirebaseException catch (e) {
      print('[Firebase] Upload Firebase error: ${e.code} - ${e.message}');
      return {'success': false, 'message': 'Firebase Error: ${e.message}'};
    } catch (e) {
      print('[Firebase] Upload error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ===== QUIZ SECTION METHODS =====

  /// Create a new quiz section (monument)
  Future<Map<String, dynamic>> createQuizSection({
    required String sectionName,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      print('[Firebase] Creating quiz section: $sectionName');

      // Create the section document directly — no nested retries/timeouts.
      // With persistence enabled, Firestore SDK queues the write locally
      // and syncs in the background, so this returns almost instantly.
      DocumentReference sectionRef = _firestore.collection('quiz_sections').doc();

      await sectionRef.set({
        'name': sectionName,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'quizCount': 0,
      }).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Creating section timed out');
        },
      );

      print('[Firebase] Quiz section created with ID: ${sectionRef.id}');
      return {
        'success': true,
        'id': sectionRef.id,
        'message': 'Section created successfully',
      };
    } on TimeoutException catch (e) {
      print('[Firebase] Section creation timeout: $e');
      return {'success': false, 'message': 'Could not create section right now. Please retry.'};
    } on FirebaseException catch (e) {
      print('[Firebase] Section creation error: ${e.code} - ${e.message}');
      if (e.code == 'permission-denied') {
        return {
          'success': false,
          'code': e.code,
          'message': 'Permission denied. Check Firestore security rules.',
        };
      }
      return {
        'success': false,
        'code': e.code,
        'message': 'Firebase error: ${e.message}',
      };
    } catch (e) {
      print('[Firebase] Section creation error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Delete a quiz section and all its quizzes (subcollection)
  Future<Map<String, dynamic>> deleteQuizSection(String sectionId) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      print('[Firebase] Deleting quiz section: $sectionId');

      // First delete all quizzes in the subcollection
      final quizzes = await _firestore
          .collection('quiz_sections')
          .doc(sectionId)
          .collection('quizzes')
          .get()
          .timeout(
            const Duration(seconds: 20),
            onTimeout: () {
              throw TimeoutException('Fetch quizzes for deletion timed out');
            },
          );

      for (var quiz in quizzes.docs) {
        await quiz.reference.delete();
      }

      // Then delete the section document itself
      await _firestore
          .collection('quiz_sections')
          .doc(sectionId)
          .delete()
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw TimeoutException('Delete section request timed out');
            },
          );

      print('[Firebase] Quiz section deleted successfully');
      return {'success': true, 'message': 'Section and all quizzes deleted successfully'};
    } on TimeoutException catch (e) {
      print('[Firebase] Section deletion timeout: $e');
      return {'success': false, 'message': 'Operation timed out. Please try again.'};
    } on FirebaseException catch (e) {
      print('[Firebase] Section deletion error: ${e.code} - ${e.message}');
      return {'success': false, 'message': 'Firebase error: ${e.message}'};
    } catch (e) {
      print('[Firebase] Section deletion error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Get all quiz sections stream
  Stream<QuerySnapshot> getQuizSectionsStream() {
    return _firestore
        .collection('quiz_sections')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  /// Save quiz to a specific section (as subcollection)
  Future<Map<String, dynamic>> saveQuizToSection({
    required String sectionId,
    required String question,
    required List<String> options,
    required String answer,
    required int correctIndex,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      print('[Firebase] Saving quiz to section: $sectionId');

      // Store quiz as a subcollection document inside the section:
      // quiz_sections/{sectionId}/quizzes/{autoId}
      // This keeps each monument's quizzes grouped together in Firebase.
      DocumentReference quizRef = _firestore
          .collection('quiz_sections')
          .doc(sectionId)
          .collection('quizzes')
          .doc();

      await quizRef.set({
        'question': question,
        'options': options,
        'answer': answer,
        'correctIndex': correctIndex,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Save quiz request timed out');
        },
      );

      print('[Firebase] Quiz saved successfully with ID: ${quizRef.id}');

      // Update quiz count atomically (non-blocking)
      _updateQuizCount(sectionId, 1);

      return {
        'success': true,
        'id': quizRef.id,
        'message': 'Quiz saved successfully',
      };
    } on TimeoutException catch (e) {
      print('[Firebase] Quiz save timeout: $e');
      return {
        'success': false,
        'message': 'Could not save quiz. Check your internet and try again.',
      };
    } on FirebaseException catch (e) {
      print('[Firebase] Quiz save error: ${e.code} - ${e.message}');
      if (e.code == 'permission-denied') {
        return {
          'success': false,
          'code': e.code,
          'message': 'Permission denied. Check Firestore security rules.',
        };
      }
      return {
        'success': false,
        'code': e.code,
        'message': 'Firebase error: ${e.message}',
      };
    } catch (e) {
      print('[Firebase] Quiz save error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Helper method to update quiz count atomically (non-blocking)
  void _updateQuizCount(String sectionId, int increment) async {
    try {
      print('[Firebase] Updating quiz count: sectionId=$sectionId, increment=$increment');
      // Use FieldValue.increment for atomic update — single write, no read needed.
      await _firestore.collection('quiz_sections').doc(sectionId).update({
        'quizCount': FieldValue.increment(increment),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('[Firebase] Quiz count updated successfully');
    } catch (e) {
      print('[Firebase] Warning: Quiz count update failed (non-blocking): $e');
      // Don't throw - this is a background operation
    }
  }

  /// Get quizzes for a specific section (from subcollection)
  Stream<QuerySnapshot> getQuizzesForSectionStream(String sectionId) {
    return _firestore
        .collection('quiz_sections')
        .doc(sectionId)
        .collection('quizzes')
        .orderBy('createdAt', descending: false)
        .snapshots();
  }

  /// Update an existing quiz in a section (subcollection)
  Future<Map<String, dynamic>> updateQuizInSection({
    required String sectionId,
    required String quizId,
    required String question,
    required List<String> options,
    required String answer,
    required int correctIndex,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      print('[Firebase] Updating quiz $quizId in section: $sectionId');

      await _firestore
          .collection('quiz_sections')
          .doc(sectionId)
          .collection('quizzes')
          .doc(quizId)
          .update({
        'question': question,
        'options': options,
        'answer': answer,
        'correctIndex': correctIndex,
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw TimeoutException('Update quiz request timed out');
        },
      );

      print('[Firebase] Quiz updated successfully');
      return {'success': true, 'message': 'Quiz updated successfully'};
    } on TimeoutException catch (e) {
      print('[Firebase] Quiz update timeout: $e');
      return {
        'success': false,
        'message': 'Could not update quiz. Check your internet and try again.',
      };
    } on FirebaseException catch (e) {
      print('[Firebase] Quiz update error: ${e.code} - ${e.message}');
      if (e.code == 'permission-denied') {
        return {
          'success': false,
          'code': e.code,
          'message': 'Permission denied. Check Firestore security rules.',
        };
      }
      return {
        'success': false,
        'code': e.code,
        'message': 'Firebase error: ${e.message}',
      };
    } catch (e) {
      print('[Firebase] Quiz update error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Delete quiz from a section (from subcollection)
  Future<Map<String, dynamic>> deleteQuizFromSection({
    required String sectionId,
    required String quizId,
  }) async {
    try {
      print('[Firebase] Deleting quiz: $quizId from section: $sectionId');
      
      // Delete from the subcollection: quiz_sections/{sectionId}/quizzes/{quizId}
      await _firestore
          .collection('quiz_sections')
          .doc(sectionId)
          .collection('quizzes')
          .doc(quizId)
          .delete()
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw TimeoutException('Delete quiz request timed out');
            },
          );

      print('[Firebase] Quiz deleted successfully');

      // Update quiz count atomically (non-blocking)
      _updateQuizCount(sectionId, -1);

      return {'success': true, 'message': 'Quiz deleted successfully'};
    } on TimeoutException catch (e) {
      print('[Firebase] Quiz delete timeout: $e');
      return {'success': false, 'message': 'Operation timed out: ${e.toString()}'};
    } on FirebaseException catch (e) {
      print('[Firebase] Quiz delete error: ${e.code} - ${e.message}');
      return {'success': false, 'message': 'Firebase error: ${e.message}'};
    } catch (e) {
      print('[Firebase] Quiz delete error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ===== LEGACY QUIZ METHODS (backward compatibility) =====

  /// Save quiz to Firestore (legacy - flat collection)
  Future<Map<String, dynamic>> saveQuiz({
    required String question,
    required List<String> options,
    required String answer,
    required int correctIndex,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }
      
      DocumentReference docRef = await _firestore.collection('quizzes').add({
        'question': question,
        'options': options,
        'answer': answer,
        'correctIndex': correctIndex,
        'userId': _auth.currentUser?.uid ?? 'admin',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      return {
        'success': true,
        'id': docRef.id,
        'message': 'Quiz saved successfully',
      };
    } on TimeoutException catch (e) {
      return {'success': false, 'message': 'Save timed out. Please try again.'};
    } on FirebaseException catch (e) {
      return {'success': false, 'message': 'Error: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Get all quizzes (legacy)
  Stream<QuerySnapshot> getQuizzesStream() {
    return _firestore
        .collection('quizzes')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Delete quiz (legacy)
  Future<Map<String, dynamic>> deleteQuiz(String quizId) async {
    try {
      await _firestore.collection('quizzes').doc(quizId).delete();
      return {'success': true, 'message': 'Quiz deleted successfully'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ===== HOTSPOT METHODS =====

  /// Save a hotspot linked to a monument
  Future<Map<String, dynamic>> saveHotspot({
    required String monumentId,
    required String title,
    required String description,
    required String type,
    required double positionX,
    required double positionY,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      print('[Firebase] Saving hotspot for monument: $monumentId');

      DocumentReference docRef = await _firestore.collection('hotspots').add({
        'monumentId': monumentId,
        'title': title,
        'description': description,
        'type': type,
        'positionX': positionX,
        'positionY': positionY,
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Save hotspot request timed out');
        },
      );

      print('[Firebase] Hotspot saved with ID: ${docRef.id}');
      return {
        'success': true,
        'id': docRef.id,
        'message': 'Hotspot saved successfully',
      };
    } on TimeoutException catch (e) {
      print('[Firebase] Hotspot save timeout: $e');
      return {'success': false, 'message': 'Request timed out. Try again.'};
    } on FirebaseException catch (e) {
      print('[Firebase] Hotspot save error: ${e.code} - ${e.message}');
      return {'success': false, 'message': 'Firebase error: ${e.message}'};
    } catch (e) {
      print('[Firebase] Hotspot save error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Get all hotspots stream
  Stream<QuerySnapshot> getHotspotsStream() {
    return _firestore
        .collection('hotspots')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Get hotspots for a specific monument
  Stream<QuerySnapshot> getHotspotsForMonumentStream(String monumentId) {
    return _firestore
        .collection('hotspots')
        .where('monumentId', isEqualTo: monumentId)
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  /// Update a hotspot
  Future<Map<String, dynamic>> updateHotspot({
    required String hotspotId,
    required String title,
    required String description,
    required String type,
    required double positionX,
    required double positionY,
  }) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      await _firestore.collection('hotspots').doc(hotspotId).update({
        'title': title,
        'description': description,
        'type': type,
        'positionX': positionX,
        'positionY': positionY,
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Update hotspot request timed out');
        },
      );

      return {'success': true, 'message': 'Hotspot updated successfully'};
    } on TimeoutException catch (e) {
      return {'success': false, 'message': 'Request timed out. Try again.'};
    } on FirebaseException catch (e) {
      return {'success': false, 'message': 'Firebase error: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Delete a hotspot
  Future<Map<String, dynamic>> deleteHotspot(String hotspotId) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      await _firestore.collection('hotspots').doc(hotspotId).delete().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Delete hotspot request timed out');
        },
      );

      return {'success': true, 'message': 'Hotspot deleted successfully'};
    } on TimeoutException catch (e) {
      return {'success': false, 'message': 'Request timed out. Try again.'};
    } on FirebaseException catch (e) {
      return {'success': false, 'message': 'Firebase error: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Toggle hotspot active status
  Future<Map<String, dynamic>> toggleHotspotActive(String hotspotId, bool isActive) async {
    try {
      await _firestore.collection('hotspots').doc(hotspotId).update({
        'isActive': isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return {'success': true, 'message': isActive ? 'Hotspot activated' : 'Hotspot deactivated'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ===== PUBLISH / UNPUBLISH METHODS =====

  /// Toggle the published status of a monument
  Future<Map<String, dynamic>> toggleMonumentPublishStatus(String monumentId, bool isPublished) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      print('[Firebase] Setting monument $monumentId published=$isPublished');

      await _firestore.collection('monuments').doc(monumentId).update({
        'isPublished': isPublished,
        'publishedAt': isPublished ? FieldValue.serverTimestamp() : null,
        'updatedAt': FieldValue.serverTimestamp(),
      }).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Toggle publish request timed out');
        },
      );

      return {
        'success': true,
        'message': isPublished ? 'Content published successfully' : 'Content unpublished successfully',
      };
    } on TimeoutException catch (e) {
      return {'success': false, 'message': 'Request timed out. Try again.'};
    } on FirebaseException catch (e) {
      return {'success': false, 'message': 'Firebase error: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Bulk publish/unpublish monuments
  Future<Map<String, dynamic>> bulkTogglePublishStatus(List<String> monumentIds, bool isPublished) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      WriteBatch batch = _firestore.batch();
      for (String id in monumentIds) {
        batch.update(_firestore.collection('monuments').doc(id), {
          'isPublished': isPublished,
          'publishedAt': isPublished ? FieldValue.serverTimestamp() : null,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit().timeout(
        const Duration(seconds: 20),
        onTimeout: () {
          throw TimeoutException('Bulk update timed out');
        },
      );

      return {
        'success': true,
        'message': '${monumentIds.length} items ${isPublished ? "published" : "unpublished"} successfully',
      };
    } on TimeoutException catch (e) {
      return {'success': false, 'message': 'Request timed out. Try again.'};
    } on FirebaseException catch (e) {
      return {'success': false, 'message': 'Firebase error: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // ===== ADMIN SETTINGS METHODS =====

  /// Get admin settings
  Future<Map<String, dynamic>> getAdminSettings() async {
    try {
      DocumentSnapshot doc = await _firestore.collection('settings').doc('admin_config').get();
      if (doc.exists) {
        return {'success': true, 'data': doc.data() as Map<String, dynamic>};
      }
      // Return defaults if no settings exist
      return {
        'success': true,
        'data': {
          'appName': 'VirtuHeritage',
          'maintenanceMode': false,
          'allowUserRegistration': true,
          'maxUploadSizeMB': 50,
          'defaultLanguage': 'English',
          'enableNotifications': true,
          'enableAnalytics': true,
          'contactEmail': '',
          'aboutText': 'VirtuHeritage - Preserving Pakistan\'s Heritage through Virtual Reality',
        },
      };
    } catch (e) {
      print('[Firebase] Get settings error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Save admin settings
  Future<Map<String, dynamic>> saveAdminSettings(Map<String, dynamic> settings) async {
    try {
      if (!_ensureAdminSession()) {
        return {'success': false, 'message': 'Admin not logged in'};
      }

      settings['updatedAt'] = FieldValue.serverTimestamp();
      settings['updatedBy'] = _auth.currentUser?.uid ?? 'admin';

      await _firestore.collection('settings').doc('admin_config').set(
        settings,
        SetOptions(merge: true),
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw TimeoutException('Save settings timed out');
        },
      );

      return {'success': true, 'message': 'Settings saved successfully'};
    } on TimeoutException catch (e) {
      return {'success': false, 'message': 'Request timed out. Try again.'};
    } on FirebaseException catch (e) {
      return {'success': false, 'message': 'Firebase error: ${e.message}'};
    } catch (e) {
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Get app statistics for admin dashboard
  Future<Map<String, dynamic>> getAppStatistics() async {
    try {
      final monuments = await _firestore.collection('monuments').get();
      final hotspots = await _firestore.collection('hotspots').get();
      final quizSections = await _firestore.collection('quiz_sections').get();
      final users = await _firestore.collection('users').get();

      int publishedCount = 0;
      int unpublishedCount = 0;
      for (var doc in monuments.docs) {
        final data = doc.data();
        if (data['isPublished'] == true) {
          publishedCount++;
        } else {
          unpublishedCount++;
        }
      }

      return {
        'success': true,
        'data': {
          'totalMonuments': monuments.docs.length,
          'publishedMonuments': publishedCount,
          'unpublishedMonuments': unpublishedCount,
          'totalHotspots': hotspots.docs.length,
          'totalQuizSections': quizSections.docs.length,
          'totalUsers': users.docs.length,
        },
      };
    } catch (e) {
      print('[Firebase] Get stats error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
