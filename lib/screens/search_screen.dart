import 'package:flutter/material.dart';

import '../models/song_model.dart';
import '../services/music_player_service.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/song_tile.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.onOpenPlayer});
  final VoidCallback onOpenPlayer;
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController controller = TextEditingController();
  final MusicPlayerService music = MusicPlayerService.instance;

  @override
  void dispose() { controller.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final String query = controller.text.trim().toLowerCase();
    final List<Song> matches = music.songs.where((Song song) => song.title.toLowerCase().contains(query) || song.artist.toLowerCase().contains(query)).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      children: <Widget>[
        const Text('Cari musik', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        LiquidGlass(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
          child: Row(children: <Widget>[
            const Icon(Icons.search_rounded),
            const SizedBox(width: 10),
            Expanded(child: TextField(
              controller: controller,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(border: InputBorder.none, hintText: 'Cari lagu di Pustaka lokal...'),
            )),
            IconButton(onPressed: () { controller.clear(); setState(() {}); }, icon: const Icon(Icons.close_rounded)),
          ]),
        ),
        const SizedBox(height: 20),
        Text(query.isEmpty ? 'Lagu yang tersedia offline' : 'Hasil pencarian', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        const SizedBox(height: 12),
        if (matches.isEmpty)
          const LiquidGlass(child: Text('Belum ada lagu yang cocok. Impor MP3 dari halaman Pustaka untuk menambah koleksi.'))
        else
          ...matches.map((Song song) => SongTile(song: song, onTap: () async { await music.playSong(song, fromList: matches); widget.onOpenPlayer(); })),
      ],
    );
  }
}
