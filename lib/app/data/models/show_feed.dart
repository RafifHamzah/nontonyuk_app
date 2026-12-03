import 'show_model.dart';

/// Hasil daftar serial beserta asalnya (API langsung atau cache Hive offline).
class ShowFeed {
  final List<ShowModel> shows;
  final bool fromCache;

  const ShowFeed(this.shows, {this.fromCache = false});
}
