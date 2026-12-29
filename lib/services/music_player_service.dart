import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:just_audio/just_audio.dart';
import 'package:path_provider/path_provider.dart';

import '../models/song_model.dart';

/// Single-player service. just_audio_background internally registers the
/// audio_service handler used by Android notifications, lockscreen and media keys.
class MusicPlayerService {
  MusicPlayerService._();
  static final MusicPlayerService instance = MusicPlayerService._();

  final AndroidEqualizer equalizer = AndroidEqualizer();
  late final AudioPlayer player = AudioPlayer(
    audioPipeline: AudioPipeline(androidAudioEffects: <AndroidAudioEffect>[equalizer]),
    handleAudioSessionActivation: true,
  );

  Box<dynamic>? _libraryBox;
  final List<Song> _importedSongs = <Song>[];
  List<Song> _queue = <Song>[];
  bool _initialized = false;

  List<Song> get songs => <Song>[...demoSongs, ..._importedSongs];
  List<Song> get queue => List<Song>.unmodifiable(_queue);

  Song? get currentSong {
    final int? index = player.currentIndex;
    if (index == null || index < 0 || index >= _queue.length) return null;
    return _queue[index];
  }

  Future<void> initialize(Box<dynamic> libraryBox) async {
    if (_initialized) return;
    _libraryBox = libraryBox;
    final dynamic saved = libraryBox.get('imported_songs', defaultValue: <dynamic>[]);
    if (saved is List) {
      for (final dynamic item in saved) {
        if (item is Map) {
          try {
            final Song song = Song.fromMap(item);
            if (await File(song.source).exists()) _importedSongs.add(song);
          } catch (_) {
            // Ignore stale or malformed records rather than blocking startup.
          }
        }
      }
    }
    final AudioSession session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());
    _initialized = true;
  }

  Future<void> playSong(Song song, {List<Song>? fromList}) async {
    final List<Song> selection = fromList ?? songs;
    final int index = selection.indexWhere((Song item) => item.id == song.id);
    await playQueue(selection, startIndex: index < 0 ? 0 : index);
  }

  Future<void> playQueue(List<Song> songsToPlay, {int startIndex = 0}) async {
    if (songsToPlay.isEmpty) return;
    final int safeIndex = startIndex.clamp(0, songsToPlay.length - 1).toInt();
    _queue = List<Song>.of(songsToPlay);
    final List<AudioSource> sources = <AudioSource>[];
    for (final Song song in _queue) {
      final String? artPath = await _artworkPath(song);
      final MediaItem mediaItem = MediaItem(
        id: song.id,
        title: song.title,
        artist: song.artist,
        album: song.album,
        artUri: artPath == null ? null : Uri.file(artPath),
      );
      sources.add(song.isAsset
          ? AudioSource.asset(song.source, tag: mediaItem)
          : AudioSource.uri(Uri.file(song.source), tag: mediaItem));
    }
    await player.setAudioSources(
      sources,
      initialIndex: safeIndex,
      initialPosition: Duration.zero,
    );
    unawaited(player.play());
  }

  Future<String?> _artworkPath(Song song) async {
    if (song.coverAsset == null) return null;
    try {
      final Directory artDirectory = Directory(
        '${(await getApplicationSupportDirectory()).path}/umusic_artwork',
      );
      if (!await artDirectory.exists()) await artDirectory.create(recursive: true);
      final File output = File('${artDirectory.path}/${song.id}.png');
      if (!await output.exists()) {
        final ByteData data = await rootBundle.load(song.coverAsset!);
        await output.writeAsBytes(
          data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
          flush: true,
        );
      }
      return output.path;
    } catch (_) {
      return null;
    }
  }

  Future<void> togglePlayPause() async {
    if (player.playing) {
      await player.pause();
    } else if (player.audioSource != null) {
      unawaited(player.play());
    }
  }

  Future<void> next() async {
    if (player.hasNext) {
      await player.seekToNext();
    } else if (_queue.isNotEmpty) {
      await player.seek(Duration.zero, index: 0);
    }
  }

  Future<void> previous() async {
    if (player.position > const Duration(seconds: 3)) {
      await player.seek(Duration.zero);
    } else if (player.hasPrevious) {
      await player.seekToPrevious();
    } else if (_queue.isNotEmpty) {
      await player.seek(Duration.zero, index: _queue.length - 1);
    }
  }

  Future<void> seek(Duration position) => player.seek(position);

  Future<void> setShuffle(bool enabled) => player.setShuffleModeEnabled(enabled);

  Future<void> cycleRepeat() async {
    final LoopMode nextMode = switch (player.loopMode) {
      LoopMode.off => LoopMode.all,
      LoopMode.all => LoopMode.one,
      LoopMode.one => LoopMode.off,
    };
    await player.setLoopMode(nextMode);
  }

  Future<void> addToQueue(Song song) async {
    if (_queue.isEmpty || player.audioSource == null) {
      await playQueue(<Song>[song]);
      return;
    }
    final String? artPath = await _artworkPath(song);
    final MediaItem tag = MediaItem(
      id: song.id,
      title: song.title,
      artist: song.artist,
      album: song.album,
      artUri: artPath == null ? null : Uri.file(artPath),
    );
    final AudioSource source = song.isAsset
        ? AudioSource.asset(song.source, tag: tag)
        : AudioSource.uri(Uri.file(song.source), tag: tag);
    await player.addAudioSource(source);
    _queue.add(song);
  }

  Future<int> importMp3Files() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: true,
      withData: false,
    );
    if (result == null || result.files.isEmpty) return 0;
    final Directory documents = await getApplicationDocumentsDirectory();
    final Directory musicDirectory = Directory('${documents.path}/U-Music');
    if (!await musicDirectory.exists()) await musicDirectory.create(recursive: true);

    int count = 0;
    for (final PlatformFile picked in result.files) {
      final String? originalPath = picked.path;
      if (originalPath == null) continue;
      final String extension = (picked.extension ?? '').toLowerCase();
      if (!<String>{'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg'}.contains(extension)) continue;
      final String id = 'local_${DateTime.now().microsecondsSinceEpoch}_$count';
      final String safeName = picked.name.replaceAll(RegExp(r'[^a-zA-Z0-9._-]'), '_');
      final String destination = '${musicDirectory.path}/${id}_$safeName';
      final File copied = await File(originalPath).copy(destination);
      _importedSongs.add(Song(
        id: id,
        title: picked.name.replaceFirst(RegExp(r'\.[^.]+$'), ''),
        artist: 'Local audio',
        source: copied.path,
        isAsset: false,
        coverHue: (350 + count * 23) % 360,
        album: 'Imported from device',
      ));
      count++;
    }
    await _persistImportedSongs();
    return count;
  }

  Future<void> _persistImportedSongs() async {
    await _libraryBox?.put(
      'imported_songs',
      _importedSongs.map((Song song) => song.toMap()).toList(),
    );
  }

  Future<bool> setEqualizerEnabled(bool enabled) async {
    try {
      await equalizer.setEnabled(enabled);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> applyEqualizerPreset(String preset) async {
    try {
      final AndroidEqualizerParameters parameters = await equalizer.parameters.timeout(const Duration(seconds: 4));
      final List<double> gains = switch (preset) {
        'Bass Booster' => <double>[6, 5, 3, 1, 0, 0, 1, 2],
        'Pop' => <double>[1, 3, 4, 2, 0, 1, 3, 3],
        'Rock' => <double>[5, 3, -1, 2, 4, 5, 6, 5],
        'Dangdut' => <double>[5, 4, 2, 3, 4, 3, 1, 0],
        'Galau' => <double>[-1, 0, 2, 3, 2, 1, 0, -1],
        _ => List<double>.filled(parameters.bands.length, 0),
      };
      for (int i = 0; i < parameters.bands.length; i++) {
        final double raw = i < gains.length ? gains[i] : 0;
        final double gain = raw.clamp(parameters.minDecibels, parameters.maxDecibels).toDouble();
        await parameters.bands[i].setGain(gain);
      }
      await equalizer.setEnabled(preset != 'Normal');
    } catch (_) {
      // Hardware equalizer support varies by Android device.
    }
  }
}