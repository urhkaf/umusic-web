import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';

import '../services/music_player_service.dart';
import '../widgets/liquid_glass.dart';

class EqualizerScreen extends StatefulWidget {
  const EqualizerScreen({super.key});
  @override
  State<EqualizerScreen> createState() => _EqualizerScreenState();
}

class _EqualizerScreenState extends State<EqualizerScreen> {
  final MusicPlayerService music = MusicPlayerService.instance;
  AndroidEqualizerParameters? parameters;
  String preset = 'Normal';
  bool enabled = false;
  bool loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final AndroidEqualizerParameters data = await music.equalizer.parameters.timeout(const Duration(seconds: 4));
      if (!mounted) return;
      setState(() { parameters = data; loading = false; });
    } catch (_) {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const List<String> presets = <String>['Normal', 'Bass Booster', 'Pop', 'Rock', 'Dangdut', 'Galau'];
    return Scaffold(
      appBar: AppBar(title: const Text('Equalizer'), backgroundColor: Colors.transparent),
      body: SafeArea(child: ListView(padding: const EdgeInsets.fromLTRB(20, 8, 20, 28), children: <Widget>[
        LiquidGlass(child: Row(children: <Widget>[
          const Expanded(child: Text('Audio enhancement', style: TextStyle(fontWeight: FontWeight.w700))),
          Switch(value: enabled, onChanged: (bool value) async {
            final bool ok = await music.setEqualizerEnabled(value);
            if (mounted) setState(() => enabled = ok && value);
          }),
        ])),
        const SizedBox(height: 18),
        Text('PRESET', style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 1.3)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: presets.map((String item) => ChoiceChip(
          label: Text(item), selected: preset == item,
          onSelected: (_) async {
            setState(() => preset = item);
            await music.applyEqualizerPreset(item);
            if (mounted) setState(() => enabled = item != 'Normal');
            await _load();
          },
        )).toList()),
        const SizedBox(height: 22),
        Text('FREQUENCY BANDS', style: Theme.of(context).textTheme.labelLarge?.copyWith(letterSpacing: 1.3)),
        const SizedBox(height: 10),
        if (loading)
          const Center(child: Padding(padding: EdgeInsets.all(28), child: CircularProgressIndicator()))
        else if (parameters == null)
          const LiquidGlass(child: Text('Putar satu lagu terlebih dahulu. Beberapa perangkat baru menyediakan band equalizer setelah audio aktif.'))
        else
          LiquidGlass(child: SizedBox(
            height: 265,
            child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: parameters!.bands.map((AndroidEqualizerBand band) => Expanded(child: Column(children: <Widget>[
              Text(_frequencyLabel(band.centerFrequency), style: const TextStyle(fontSize: 10)),
              Expanded(child: RotatedBox(quarterTurns: 3, child: Slider(
                min: parameters!.minDecibels,
                max: parameters!.maxDecibels,
                value: band.gain.clamp(parameters!.minDecibels, parameters!.maxDecibels).toDouble(),
                onChanged: enabled ? (double value) => band.setGain(value) : null,
              ))),
              Text('${band.gain.toStringAsFixed(0)} dB', style: const TextStyle(fontSize: 9)),
            ]))).toList()),
          )),
        const SizedBox(height: 14),
        Text('Jumlah band dan rentang gain mengikuti equalizer bawaan tiap perangkat Android.', style: Theme.of(context).textTheme.bodySmall),
      ])),
    );
  }

  String _frequencyLabel(double frequency) => frequency >= 1000 ? '${(frequency / 1000).toStringAsFixed(1)}k' : '${frequency.round()}';
}
