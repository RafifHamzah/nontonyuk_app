import 'package:flutter_test/flutter_test.dart';
import 'package:nontonyuk_app/app/data/models/show_model.dart';

void main() {
  test('ShowModel.fromJson aman untuk field null dari TVMaze', () {
    final show = ShowModel.fromJson({
      'id': 99,
      'name': 'Serial Tanpa Gambar',
      'genres': [],
      'rating': {'average': null},
      'image': null,
      'summary': null,
      'network': null,
      'webChannel': {'name': 'Netflix'},
      'schedule': {'time': '', 'days': []},
    });

    expect(show.id, 99);
    expect(show.hasImage, isFalse);
    expect(show.ratingLabel, '-');
    expect(show.genreLabel, 'Umum');
    expect(show.network, 'Netflix');
    expect(show.summary, isEmpty);
    expect(show.scheduleLabel, 'Jadwal belum tersedia');
  });

  test('ShowModel.fromJson membersihkan HTML & menerjemahkan jadwal', () {
    final show = ShowModel.fromJson({
      'id': 1,
      'name': 'Under the Dome',
      'genres': ['Drama', 'Science-Fiction', 'Thriller'],
      'premiered': '2013-06-24',
      'rating': {'average': 6.6},
      'image': {'medium': 'm.jpg', 'original': 'o.jpg'},
      'summary': '<p><b>Under the Dome</b> is the story.</p>',
      'schedule': {
        'time': '22:00',
        'days': ['Thursday'],
      },
    });

    expect(show.summary, 'Under the Dome is the story.');
    expect(show.year, '2013');
    expect(show.ratingLabel, '6.6');
    expect(show.scheduleLabel, 'Kamis, 22:00');
  });
}
