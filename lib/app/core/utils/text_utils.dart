/// Utilitas teks untuk data TVMaze.
class TextUtils {
  TextUtils._();

  static final _htmlTag = RegExp(r'<[^>]*>');

  /// Ringkasan TVMaze berformat HTML (`<p><b>...</b></p>`) → teks polos.
  static String stripHtml(String? html) {
    if (html == null || html.trim().isEmpty) return '';
    return html
        .replaceAll(_htmlTag, '')
        .replaceAll('&amp;', '&')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&nbsp;', ' ')
        .trim();
  }

  static const _days = {
    'Monday': 'Senin',
    'Tuesday': 'Selasa',
    'Wednesday': 'Rabu',
    'Thursday': 'Kamis',
    'Friday': 'Jumat',
    'Saturday': 'Sabtu',
    'Sunday': 'Minggu',
  };

  static String translateDay(String day) => _days[day] ?? day;

  static const _status = {
    'Running': 'Masih Tayang',
    'Ended': 'Tamat',
    'To Be Determined': 'Belum Pasti',
    'In Development': 'Dalam Produksi',
  };

  static String translateStatus(String status) => _status[status] ?? status;
}
