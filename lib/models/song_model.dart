class Song {
  const Song({
    required this.id,
    required this.title,
    required this.artist,
    required this.source,
    required this.isAsset,
    required this.coverHue,
    this.coverAsset,
    this.album = 'U-Music Collection',
  });

  final String id;
  final String title;
  final String artist;
  final String source;
  final bool isAsset;
  final int coverHue;
  final String? coverAsset;
  final String album;

  factory Song.fromMap(Map<dynamic, dynamic> map) => Song(
        id: map['id'] as String,
        title: map['title'] as String? ?? 'Unknown title',
        artist: map['artist'] as String? ?? 'Unknown artist',
        source: map['source'] as String,
        isAsset: false,
        coverHue: (map['coverHue'] as num?)?.toInt() ?? 350,
        album: map['album'] as String? ?? 'Imported from device',
      );

  Map<String, Object?> toMap() => <String, Object?>{
        'id': id,
        'title': title,
        'artist': artist,
        'source': source,
        'coverHue': coverHue,
        'album': album,
      };
}

final List<Song> demoSongs = List<Song>.generate(10, (int index) {
  const List<String> titles = <String>[
    'First Light', 'Glass Horizon', 'Midnight Drive', 'Hujan di Jendela',
    'Neon Pulse', 'Soft Afterglow', 'City of Echoes', 'Langit Senja',
    'Blue Reverie', 'New Beginning',
  ];
  const List<int> hues = <int>[350, 205, 260, 220, 285, 325, 190, 28, 215, 145];
  final String number = (index + 1).toString().padLeft(2, '0');
  return Song(
    id: 'demo_${index + 1}',
    title: titles[index],
    artist: 'U-Music Demo',
    source: 'assets/audio/demo_$number.mp3',
    isAsset: true,
    coverHue: hues[index],
    coverAsset: 'assets/covers/cover_$number.png',
    album: 'U-Music Original Demos',
  );
});
