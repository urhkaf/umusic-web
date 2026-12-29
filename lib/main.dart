import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:permission_handler/permission_handler.dart';

import 'screens/equalizer_screen.dart';
import 'screens/home_screen.dart';
import 'screens/library_screen.dart';
import 'screens/player_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'services/music_player_service.dart';
import 'widgets/liquid_glass.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();
  final Box<dynamic> libraryBox = await Hive.openBox<dynamic>('umusic_library');
  final Box<dynamic> settingsBox = await Hive.openBox<dynamic>('umusic_settings');

  // Notification, lockscreen and headset controls are registered before the UI.
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.umusic.app.channel.audio',
    androidNotificationChannelName: 'U-Music Playback',
    androidNotificationOngoing: true,
  );
  await MusicPlayerService.instance.initialize(libraryBox);
  try { await dotenv.load(fileName: '.env'); } catch (_) { /* Optional in local builds. */ }

  runApp(UMusicApp(settingsBox: settingsBox));
}

class UMusicApp extends StatefulWidget {
  const UMusicApp({super.key, required this.settingsBox});
  final Box<dynamic> settingsBox;
  @override
  State<UMusicApp> createState() => _UMusicAppState();
}

class _UMusicAppState extends State<UMusicApp> {
  late int themeModeIndex;
  bool splashVisible = true;
  Timer? splashTimer;

  @override
  void initState() {
    super.initState();
    themeModeIndex = (widget.settingsBox.get('theme_mode', defaultValue: 0) as num).toInt();
    splashTimer = Timer(const Duration(milliseconds: 1450), () {
      if (mounted) setState(() => splashVisible = false);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Permission.notification.request();
    });
  }

  @override
  void dispose() { splashTimer?.cancel(); super.dispose(); }

  bool get useDarkTheme {
    if (themeModeIndex == 2) return true;
    if (themeModeIndex == 1) return false;
    final int hour = DateTime.now().hour;
    return hour >= 18 || hour < 6;
  }

  Future<void> changeTheme(int value) async {
    setState(() => themeModeIndex = value);
    await widget.settingsBox.put('theme_mode', value);
  }

  ThemeData _theme(bool dark) {
    final Color background = dark ? const Color(0xFF0B0B11) : const Color(0xFFF4F4F8);
    final Color foreground = dark ? const Color(0xFFF5F5F7) : const Color(0xFF19191F);
    return ThemeData(
      useMaterial3: true,
      brightness: dark ? Brightness.dark : Brightness.light,
      scaffoldBackgroundColor: background,
      colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFE53950), brightness: dark ? Brightness.dark : Brightness.light, surface: dark ? const Color(0xFF17171E) : Colors.white),
      textTheme: ThemeData(brightness: dark ? Brightness.dark : Brightness.light).textTheme.apply(bodyColor: foreground, displayColor: foreground),
      appBarTheme: AppBarTheme(foregroundColor: foreground, elevation: 0, centerTitle: false),
      sliderTheme: const SliderThemeData(trackHeight: 4, thumbShape: RoundSliderThumbShape(enabledThumbRadius: 6)),
      navigationBarTheme: NavigationBarThemeData(backgroundColor: Colors.transparent, indicatorColor: const Color(0xFFE53950).withOpacity(0.12)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'U-Music',
      debugShowCheckedModeBanner: false,
      theme: _theme(false),
      darkTheme: _theme(true),
      themeMode: useDarkTheme ? ThemeMode.dark : ThemeMode.light,
      routes: <String, WidgetBuilder>{
        '/player': (_) => const PlayerScreen(),
        '/equalizer': (_) => const EqualizerScreen(),
      },
      home: splashVisible
          ? const SplashScreen()
          : MainShell(themeModeIndex: themeModeIndex, onThemeChanged: changeTheme),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: dark ? const <Color>[Color(0xFF15131A), Color(0xFF09090E)] : const <Color>[Color(0xFFFFF9FA), Color(0xFFEDEDF3)])),
        child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
          Container(
            width: 112, height: 112,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(36),
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: <Color>[Color(0xFFFF7882), Color(0xFFEA1D3D), Color(0xFF9B0A25)]),
              border: Border.all(color: Colors.white.withOpacity(0.72), width: 2),
              boxShadow: <BoxShadow>[BoxShadow(color: const Color(0xFFE51B3A).withOpacity(0.38), blurRadius: 34, spreadRadius: 5)],
            ),
            child: const Center(child: Text('U', style: TextStyle(fontSize: 76, fontWeight: FontWeight.w900, height: 1, color: Colors.white, shadows: <Shadow>[Shadow(color: Color(0x66FFFFFF), blurRadius: 14, offset: Offset(0, -2))]))),
          ),
          const SizedBox(height: 20),
          const Text('U-Music', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, letterSpacing: -0.7)),
          const SizedBox(height: 7),
          Text('YOUR SOUND. YOUR SPACE.', style: TextStyle(fontSize: 9, letterSpacing: 3, color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.65))),
        ])),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.themeModeIndex, required this.onThemeChanged});
  final int themeModeIndex;
  final ValueChanged<int> onThemeChanged;
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int selectedIndex = 0;

  void openPlayer() => Navigator.pushNamed(context, '/player');
  void openEqualizer() => Navigator.pushNamed(context, '/equalizer');

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = <Widget>[
      HomeScreen(onOpenPlayer: openPlayer),
      LibraryScreen(onOpenPlayer: openPlayer),
      ProfileScreen(themeModeIndex: widget.themeModeIndex, onThemeChanged: widget.onThemeChanged, onOpenEqualizer: openEqualizer),
      SearchScreen(onOpenPlayer: openPlayer),
    ];
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: Theme.of(context).brightness == Brightness.dark
              ? const <Color>[Color(0xFF101018), Color(0xFF08080D)]
              : const <Color>[Color(0xFFFAFAFC), Color(0xFFEDEEF4)]),
        ),
        child: SafeArea(child: Column(children: <Widget>[
          Expanded(child: IndexedStack(index: selectedIndex, children: pages)),
          StreamBuilder<int?>(
            stream: MusicPlayerService.instance.player.currentIndexStream,
            builder: (BuildContext context, AsyncSnapshot<int?> snapshot) {
              final MusicPlayerService music = MusicPlayerService.instance;
              if (music.currentSong == null) return const SizedBox.shrink();
              return Padding(padding: const EdgeInsets.fromLTRB(14, 0, 14, 8), child: MiniPlayer(onTap: openPlayer));
            },
          ),
          Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 8), child: FloatingGlassNavigation(
            selectedIndex: selectedIndex,
            onSelected: (int index) => setState(() => selectedIndex = index),
          )),
        ])),
      ),
    );
  }
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key, required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final MusicPlayerService music = MusicPlayerService.instance;
    final song = music.currentSong;
    if (song == null) return const SizedBox.shrink();
    return LiquidGlass(
      radius: 21,
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
      onTap: onTap,
      child: Row(children: <Widget>[
        SongArtwork(song: song, size: 43),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
          Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          Text(song.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10)),
        ])),
        StreamBuilder<bool>(
          stream: music.player.playingStream,
          builder: (_, AsyncSnapshot<bool> state) => IconButton(
            onPressed: music.togglePlayPause,
            icon: Icon(state.data == true ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 28),
          ),
        ),
        IconButton(onPressed: music.next, icon: const Icon(Icons.skip_next_rounded, size: 25)),
      ]),
    );
  }
}

class FloatingGlassNavigation extends StatelessWidget {
  const FloatingGlassNavigation({super.key, required this.selectedIndex, required this.onSelected});
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    const List<(IconData, String)> items = <(IconData, String)>[
      (Icons.home_rounded, 'Beranda'),
      (Icons.library_music_rounded, 'Pustaka'),
      (Icons.person_rounded, 'Kamu'),
      (Icons.search_rounded, 'Cari'),
    ];
    return LiquidGlass(
      radius: 34,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
      child: Row(children: List<Widget>.generate(items.length, (int index) {
        final bool active = index == selectedIndex;
        return Expanded(child: InkWell(
          borderRadius: BorderRadius.circular(25),
          onTap: () => onSelected(index),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(vertical: 7),
            decoration: BoxDecoration(color: active ? const Color(0xFFE53950).withOpacity(0.13) : Colors.transparent, borderRadius: BorderRadius.circular(24)),
            child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
              AnimatedScale(scale: active ? 1.16 : 1, duration: const Duration(milliseconds: 220), child: Icon(items[index].$1, color: active ? const Color(0xFFE53950) : Theme.of(context).iconTheme.color?.withOpacity(0.65), size: 22)),
              const SizedBox(height: 3),
              Text(items[index].$2, style: TextStyle(fontSize: 9, fontWeight: active ? FontWeight.w800 : FontWeight.w500, color: active ? const Color(0xFFE53950) : null)),
            ]),
          ),
        ));
      })),
    );
  }
}