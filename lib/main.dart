import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/core/services/auth_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _connectFirebaseEmulatorIfRequested();

  final authService = Get.put(AuthService().init(), permanent: true);

  runApp(
    GetMaterialApp(
      title: 'NontonYuk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.light,
      initialRoute: AppPages.initialRoute(isLoggedIn: authService.isLoggedIn),
      getPages: AppPages.routes,
    ),
  );
}

/// Khusus pengujian lokal (mode debug):
/// `flutter run --dart-define=USE_FIREBASE_EMULATOR=true`
/// menghubungkan Auth & Firestore ke Firebase Emulator Suite di komputer.
Future<void> _connectFirebaseEmulatorIfRequested() async {
  const useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');
  if (!kDebugMode || !useEmulator) return;
  const host = '10.0.2.2'; // alamat localhost komputer dari Android Emulator
  await FirebaseAuth.instance.useAuthEmulator(host, 9099);
  FirebaseFirestore.instance.useFirestoreEmulator(host, 8080);
}
