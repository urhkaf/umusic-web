import 'package:flutter/material.dart';

import '../models/song_model.dart';
import '../services/music_player_service.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/song_tile.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.onOpenPlayer});
  final VoidCallback onOpenPlayer;
  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final MusicPlayerService music = MusicPlayerService.instance;
  bool importing = false;

  @override
  Widget build(BuildContext context) {
    final List<Song> songs = music.songs;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      children: <Widget>[
        const Text('Pustaka', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text('Semua musik yang tersimpan di perangkatmu.', style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 18),
        LiquidGlass(
          tint: const Color(0xFFFFE8EB),
          padding: const EdgeInsets.all(17),
          child: Row(children: <Widget>[
            const Icon(Icons.folder_copy_rounded, color: Color(0xFFE13950), size: 30),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text('Impor MP3 dari HP', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF912638))),
              SizedBox(height: 4),
              Text('Tambahkan audio milikmu untuk diputar offline.', style: TextStyle(fontSize: 11, color: Color(0xFF912638))),
            ])),
            IconButton(
              onPressed: importing ? null : _import,
              icon: importing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.add_circle_rounded, color: Color(0xFFE13950), size: 30),
            ),
          ]),
        ),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
          const Text('Lagu offline', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19)),
          Text('${songs.length} lagu', style: Theme.of(context).textTheme.bodySmall),
        ]),
        const SizedBox(height: 12),
        ...songs.map((Song song) => SongTile(
          song: song,
          onTap: () async { await music.playSong(song, fromList: songs); widget.onOpenPlayer(); },
          trailing: IconButton(icon: const Icon(Icons.more_horiz_rounded), onPressed: () => music.addToQueue(song)),
        )),
      ],
    );
  }

  Future<void> _import() async {
    setState(() => importing = true);
    try {
      final int count = await music.importMp3Files();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(count == 0 ? 'Tidak ada file audio yang ditambahkan.' : '$count file berhasil diimpor ke Pustaka.')));
      setState(() {});
    } catch (error) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Impor gagal: $error')));
    } finally {
      if (mounted) setState(() => importing = false);
    }
  }
}
