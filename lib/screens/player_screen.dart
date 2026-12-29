import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../models/song_model.dart';
import '../services/music_player_service.dart';
import '../widgets/liquid_glass.dart';

class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MusicPlayerService music = MusicPlayerService.instance;
    return StreamBuilder<int?>(
      stream: music.player.currentIndexStream,
      builder: (BuildContext context, AsyncSnapshot<int?> _) {
        final Song? song = music.currentSong;
        final Color accent = song == null
            ? const Color(0xFFE53945)
            : HSLColor.fromAHSL(1, song.coverHue.toDouble(), 0.72, 0.50).toColor();
        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          body: Container(
            decoration: BoxDecoration(gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[accent.withOpacity(0.24), Theme.of(context).scaffoldBackgroundColor, Theme.of(context).scaffoldBackgroundColor],
            )),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
                child: Column(children: <Widget>[
                  Row(children: <Widget>[
                    IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 30)),
                    const Expanded(child: Center(child: Text('SEDANG DIPUTAR', style: TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w700)))),
                    IconButton(onPressed: () => _showQueue(context, music), icon: const Icon(Icons.queue_music_rounded)),
                  ]),
                  const Spacer(),
                  if (song != null)
                    Container(
                      width: 270,
                      height: 270,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(34),
                        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: <Color>[accent, accent.withOpacity(0.4), const Color(0xFF13131B)]),
                        boxShadow: <BoxShadow>[BoxShadow(color: accent.withOpacity(0.30), blurRadius: 50, spreadRadius: 3)],
                      ),
                      child: const Icon(Icons.graphic_eq_rounded, color: Colors.white, size: 104),
                    )
                  else
                    const Icon(Icons.music_note_rounded, size: 150),
                  const SizedBox(height: 34),
                  Row(children: <Widget>[
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                      Text(song?.title ?? 'Belum ada lagu', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800), maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 5),
                      Text(song?.artist ?? 'Tambahkan MP3 dari Pustaka', style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.7))),
                    ])),
                    IconButton(onPressed: () {}, icon: const Icon(Icons.favorite_border_rounded, size: 27)),
                  ]),
                  const SizedBox(height: 20),
                  StreamBuilder<Duration>(
                    stream: music.player.positionStream,
                    builder: (BuildContext context, AsyncSnapshot<Duration> positionSnap) {
                      final Duration position = positionSnap.data ?? Duration.zero;
                      final Duration duration = music.player.duration ?? Duration.zero;
                      final double max = duration.inMilliseconds.toDouble() <= 0 ? 1 : duration.inMilliseconds.toDouble();
                      final double value = position.inMilliseconds.toDouble().clamp(0, max).toDouble();
                      return Column(children: <Widget>[
                        Slider(value: value, max: max, activeColor: accent, onChanged: duration == Duration.zero ? null : (double v) => music.seek(Duration(milliseconds: v.round()))),
                        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: <Widget>[
                          Text(_time(position), style: const TextStyle(fontSize: 11)),
                          Text(_time(duration), style: const TextStyle(fontSize: 11)),
                        ]),
                      ]);
                    },
                  ),
                  const SizedBox(height: 18),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: <Widget>[
                    StreamBuilder<bool>(
                      stream: music.player.shuffleModeEnabledStream,
                      builder: (_, AsyncSnapshot<bool> snapshot) => IconButton(
                        onPressed: () => music.setShuffle(!(snapshot.data ?? false)),
                        icon: Icon(Icons.shuffle_rounded, color: (snapshot.data ?? false) ? accent : null),
                      ),
                    ),
                    IconButton(onPressed: music.previous, icon: const Icon(Icons.skip_previous_rounded, size: 42)),
                    StreamBuilder<PlayerState>(
                      stream: music.player.playerStateStream,
                      builder: (BuildContext context, AsyncSnapshot<PlayerState> state) => GestureDetector(
                        onTap: music.togglePlayPause,
                        child: Container(
                          width: 76, height: 76,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: accent.withOpacity(0.9), border: Border.all(color: Colors.white.withOpacity(0.72), width: 2), boxShadow: <BoxShadow>[BoxShadow(color: accent.withOpacity(0.42), blurRadius: 22, spreadRadius: 2)]),
                          child: Icon(state.data?.playing == true ? Icons.pause_rounded : Icons.play_arrow_rounded, color: Colors.white, size: 44),
                        ),
                      ),
                    ),
                    IconButton(onPressed: music.next, icon: const Icon(Icons.skip_next_rounded, size: 42)),
                    StreamBuilder<LoopMode>(
                      stream: music.player.loopModeStream,
                      builder: (_, AsyncSnapshot<LoopMode> snapshot) => IconButton(
                        onPressed: music.cycleRepeat,
                        icon: Icon(snapshot.data == LoopMode.one ? Icons.repeat_one_rounded : Icons.repeat_rounded, color: snapshot.data == LoopMode.off ? null : accent),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 20),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: <Widget>[
                    TextButton.icon(onPressed: () => _showQueue(context, music), icon: const Icon(Icons.queue_music_rounded), label: const Text('Antrian')),
                    TextButton.icon(onPressed: () => Navigator.pushNamed(context, '/equalizer'), icon: const Icon(Icons.equalizer_rounded), label: const Text('Equalizer')),
                  ]),
                  const Spacer(),
                ]),
              ),
            ),
          ),
        );
      },
    );
  }

  static String _time(Duration duration) {
    final String minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final String seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  static void _showQueue(BuildContext context, MusicPlayerService music) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) => DraggableScrollableSheet(
        initialChildSize: 0.65,
        maxChildSize: 0.9,
        minChildSize: 0.35,
        builder: (BuildContext context, ScrollController controller) => LiquidGlass(
          radius: 28,
          padding: const EdgeInsets.all(18),
          child: Column(children: <Widget>[
            const Text('Antrian Putar', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Expanded(child: ListView.builder(
              controller: controller,
              itemCount: music.queue.length,
              itemBuilder: (BuildContext context, int index) {
                final Song item = music.queue[index];
                return ListTile(
                  leading: SongArtwork(song: item, size: 42),
                  title: Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Text(item.artist),
                  trailing: index == music.player.currentIndex ? const Icon(Icons.graphic_eq_rounded) : null,
                  onTap: () => music.player.seek(Duration.zero, index: index),
                );
              },
            )),
          ]),
        ),
      ),
    );
  }
}
