import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Dialog input catatan pribadi watchlist. Mengembalikan teks catatan,
/// atau `null` jika dibatalkan.
class NoteDialog extends StatefulWidget {
  const NoteDialog._({
    required this.title,
    required this.initialNote,
    required this.confirmLabel,
  });

  final String title;
  final String initialNote;
  final String confirmLabel;

  static Future<String?> show({
    required String title,
    String initialNote = '',
    String confirmLabel = 'Simpan',
  }) {
    return Get.dialog<String>(
      NoteDialog._(
        title: title,
        initialNote: initialNote,
        confirmLabel: confirmLabel,
      ),
    );
  }

  @override
  State<NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<NoteDialog> {
  // Controller dimiliki State agar baru di-dispose setelah animasi dialog
  // selesai dan TextField benar-benar keluar dari widget tree.
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialNote,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _controller,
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
          onPressed: () => Get.back(result: _controller.text.trim()),
          child: Text(widget.confirmLabel),
        ),
      ],
    );
  }
}
