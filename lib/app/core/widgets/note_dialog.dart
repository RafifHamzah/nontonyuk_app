import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Dialog input catatan pribadi watchlist. Mengembalikan teks catatan,
/// atau `null` jika dibatalkan.
class NoteDialog {
  NoteDialog._();

  static Future<String?> show({
    required String title,
    String initialNote = '',
    String confirmLabel = 'Simpan',
  }) {
    final controller = TextEditingController(text: initialNote);
    return Get.dialog<String>(
      AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 200,
          maxLines: 3,
          textCapitalization: TextCapitalization.sentences,
          decoration: const InputDecoration(
            hintText: 'Catatan pribadi, mis. "Tonton bareng adik akhir pekan"',
          ),
        ),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('Batal')),
          FilledButton(
            onPressed: () => Get.back(result: controller.text.trim()),
            child: Text(confirmLabel),
          ),
        ],
      ),
    ).whenComplete(controller.dispose);
  }
}
