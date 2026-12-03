import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app/core/services/auth_service.dart';
import 'app/core/services/theme_service.dart';
import 'app/core/theme/app_theme.dart';
import 'app/data/local/show_local_datasource.dart';
import 'app/routes/app_pages.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await _connectFirebaseEmulatorIfRequested();
  await _preloadFonts();

  final authService = Get.put(AuthService().init(), permanent: true);
  final themeService = await Get.putAsync(
    () => ThemeService().init(),
    permanent: true,
  );
  await Get.putAsync<ShowLocalDataSource>(
    ShowLocalDataSourceImpl.init,
    permanent: true,
  );

  runApp(
    GetMaterialApp(
      title: 'NontonYuk',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeService.themeMode,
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

/// Muat font Poppins lebih dulu (dari cache perangkat atau internet) agar
/// ukuran teks tidak berubah setelah layar pertama tampil.
Future<void> _preloadFonts() async {
  try {
    GoogleFonts.poppinsTextTheme();
    await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 3));
  } catch (_) {
    // Offline / timeout: pakai font cadangan bawaan sistem.
  }
}
