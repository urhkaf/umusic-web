import 'package:flutter_test/flutter_test.dart';
import 'package:umusic/models/song_model.dart';

void main() {
  test('imported Song round-trips through Hive-compatible map', () {
    const Song original = Song(
      id: 'local_test_1',
      title: 'Local Track',
      artist: 'Device Artist',
      source: '/data/user/0/com.umusic.app/files/track.mp3',
      isAsset: false,
      coverHue: 225,
      album: 'Imported from device',
    );

    final Song restored = Song.fromMap(original.toMap());
    expect(restored.id, original.id);
    expect(restored.title, original.title);
    expect(restored.artist, original.artist);
    expect(restored.source, original.source);
    expect(restored.coverHue, original.coverHue);
  });

  test('ten original offline demo tracks are bundled', () {
    expect(demoSongs, hasLength(10));
    expect(demoSongs.every((Song song) => song.isAsset), isTrue);
  });
}
