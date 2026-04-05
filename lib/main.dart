import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'splash_screen.dart';
import 'signup_screen.dart';
import 'signin_screen.dart';
import 'admin_dashboard.dart';
import 'manage_monuments.dart';
import 'manage_quiz.dart';
import 'upload_media.dart';
import 'manage_hotspots.dart';
import 'publish_content.dart';
import 'admin_settings.dart';
import 'seed_data.dart';

const String _firestoreDatabaseId = 'newdatabase';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Use the named Firestore database that contains app data.
  final firestore = FirebaseFirestore.instanceFor(
    app: Firebase.app(),
    databaseId: _firestoreDatabaseId,
  );

  // Let Firestore use its default caching (persistence enabled).
  // This allows writes to be queued locally and confirmed quickly,
  // preventing timeout errors on slow connections.

  // Seed monument and hotspot data into Firebase (idempotent - safe to re-run)
  try {
    final seeder = DataSeeder();
    final result = await seeder.seedAllData();
    print('[Main] Seed result: ${result['message']}');
  } catch (e) {
    print('[Main] Seeder error (non-blocking): $e');
  }
  
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VirtuHeritage',
      debugShowCheckedModeBanner: false,
      initialRoute: '/', // splash
      routes: {
        '/': (context) => SplashScreen(),
        '/signup': (context) => SignUpScreen(),
        '/signin': (context) => SignInScreen(),
        '/admindashboard': (context) =>  AdminDashboard(),
        '/managemonuments': (context) => ManageMonumentsScreen(),
        '/managequiz': (context) => ManageQuizScreen(),
        '/uploadMedia': (context) => const UploadMediaScreen(),
        '/managehotspots': (context) => const ManageHotspotsScreen(),
        '/publishcontent': (context) => const PublishContentScreen(),
        '/adminsettings': (context) => const AdminSettingsScreen(),
      },
    );
  }
}

