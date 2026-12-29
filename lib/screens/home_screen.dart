import 'package:flutter/material.dart';

import '../models/song_model.dart';
import '../services/music_player_service.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/song_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onOpenPlayer});
  final VoidCallback onOpenPlayer;

  @override
  Widget build(BuildContext context) {
    final MusicPlayerService music = MusicPlayerService.instance;
    final List<Song> songs = music.songs;
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 22),
      children: <Widget>[
        Row(children: <Widget>[
          Container(
            width: 42, height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              gradient: const LinearGradient(colors: <Color>[Color(0xFFFF6470), Color(0xFFD30D27)]),
              boxShadow: <BoxShadow>[BoxShadow(color: const Color(0xFFE51C3B).withOpacity(0.22), blurRadius: 16, offset: const Offset(0, 6))],
            ),
            child: const Center(child: Text('U', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w900))),
          ),
          const SizedBox(width: 11),
          const Expanded(child: Text('U-Music', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, letterSpacing: -0.7))),
          IconButton(onPressed: onOpenPlayer, icon: const Icon(Icons.graphic_eq_rounded)),
          CircleAvatar(radius: 19, backgroundColor: dark ? Colors.white12 : Colors.black.withOpacity(0.05), child: const Icon(Icons.person_rounded, size: 20)),
        ]),
        const SizedBox(height: 18),
        LiquidGlass(
          tint: const Color(0xFFFFE5E8),
          opacity: dark ? 0.20 : 0.76,
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 15),
          child: Row(children: <Widget>[
            Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFE53950).withOpacity(0.13), shape: BoxShape.circle), child: const Icon(Icons.celebration_rounded, color: Color(0xFFD92742))),
            const SizedBox(width: 12),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text('Menuju Tahun Baru!', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF9E2035))),
              SizedBox(height: 3),
              Text('3 hari lagi Tahun Baru 2027', style: TextStyle(fontSize: 12, color: Color(0xFF9E2035))),
            ])),
            const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFFB63A4E), size: 15),
          ]),
        ),
        const SizedBox(height: 23),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
          const Text('Putar lagu teratas 2026', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          Text('Lihat semua', style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
        ]),
        const SizedBox(height: 12),
        LiquidGlass(
          radius: 28,
          padding: const EdgeInsets.all(14),
          onTap: () async { await music.playQueue(songs); onOpenPlayer(); },
          child: Row(children: <Widget>[
            SongArtwork(song: songs.first, size: 92),
            const SizedBox(width: 14),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text('U-Music Charts', style: TextStyle(fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700)),
              SizedBox(height: 6),
              Text('Suara terbaik\ntahun ini', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, height: 1.05)),
              SizedBox(height: 7),
              Text('10 track demo • Putar offline', style: TextStyle(fontSize: 11)),
            ])),
            Container(width: 46, height: 46, decoration: const BoxDecoration(color: Color(0xFFE82E48), shape: BoxShape.circle), child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 31)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: <Widget>[
          Expanded(child: LiquidGlass(
            padding: const EdgeInsets.fromLTRB(15, 14, 14, 14),
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Row(children: <Widget>[Icon(Icons.local_fire_department_rounded, color: Color(0xFFF07831)), SizedBox(width: 6), Text('Streak', style: TextStyle(fontWeight: FontWeight.w800))]),
              SizedBox(height: 12),
              Text('🔥  7 hari', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
              SizedBox(height: 3),
              Text('Terus dengarkan musikmu', style: TextStyle(fontSize: 10)),
            ]),
          )),
          const SizedBox(width: 12),
          Expanded(child: LiquidGlass(
            padding: const EdgeInsets.fromLTRB(15, 14, 14, 14),
            tint: const Color(0xFFFFE9EC),
            opacity: dark ? 0.2 : 0.75,
            child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Row(children: <Widget>[Icon(Icons.bolt_rounded, color: Color(0xFFE12C47)), SizedBox(width: 6), Text('Putar sekarang', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF9D2638)))]),
              SizedBox(height: 12),
              Text('Mood kamu,\nalur musikmu.', style: TextStyle(fontSize: 17, height: 1.1, fontWeight: FontWeight.w900, color: Color(0xFF9D2638))),
              SizedBox(height: 3),
              Text('Pilih lagu dan mulai', style: TextStyle(fontSize: 10, color: Color(0xFF9D2638))),
            ]),
          )),
        ]),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
          const Text('Lagu jam segini', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
          const Icon(Icons.auto_awesome_rounded, color: Color(0xFFE44A62), size: 19),
        ]),
        const SizedBox(height: 6),
        Text(_timeGreeting(), style: TextStyle(fontSize: 12, color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7))),
        const SizedBox(height: 12),
        SizedBox(
          height: 148,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: songs.length > 5 ? 5 : songs.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (BuildContext context, int index) {
              final Song song = songs[index];
              return SizedBox(
                width: 118,
                child: GestureDetector(
                  onTap: () async { await music.playSong(song, fromList: songs); onOpenPlayer(); },
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                    SongArtwork(song: song, size: 112),
                    const SizedBox(height: 8),
                    Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                    Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 20),
        const Text('Koleksi pilihan', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        ...songs.take(3).map((Song song) => SongTile(
          song: song,
          onTap: () async { await music.playSong(song, fromList: songs); onOpenPlayer(); },
          trailing: const Icon(Icons.play_circle_fill_rounded, color: Color(0xFFE53950), size: 28),
        )),
      ],
    );
  }

  String _timeGreeting() {
    final int hour = DateTime.now().hour;
    if (hour >= 5 && hour < 11) return 'Pagi yang pas untuk memulai hari dengan energi baru.';
    if (hour >= 11 && hour < 16) return 'Temani aktivitas siangmu dengan irama yang ringan.';
    if (hour >= 16 && hour < 21) return 'Waktunya santai dan menikmati suasana sore.';
    return 'Putar sesuatu yang tenang untuk menemani malammu.';
  }
}
