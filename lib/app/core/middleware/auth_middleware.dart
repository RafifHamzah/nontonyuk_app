import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../routes/app_pages.dart';
import '../services/auth_service.dart';

/// Penjaga rute: halaman akun (Watchlist Saya) hanya bisa dibuka setelah login.
/// Jika belum login, pengguna dialihkan ke /login dan rute tujuan diingat
/// agar dibuka kembali setelah login berhasil.
class AuthMiddleware extends GetMiddleware {
  @override
  RouteSettings? redirect(String? route) {
    final auth = AuthService.to;
    if (auth.isLoggedIn) return null;

    auth.pendingRedirect = route;
    return RouteSettings(name: Routes.LOGIN, arguments: {'redirect': route});
  }
}
