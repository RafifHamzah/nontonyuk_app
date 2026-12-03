import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/services/auth_service.dart';
import '../controllers/home_controller.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NontonYuk'),
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: AuthService.to.logout,
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: const Center(child: Text('Katalog serial TV segera hadir')),
    );
  }
}
