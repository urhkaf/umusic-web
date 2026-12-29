import 'package:flutter/material.dart';

import '../widgets/liquid_glass.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.themeModeIndex, required this.onThemeChanged, required this.onOpenEqualizer});
  final int themeModeIndex;
  final ValueChanged<int> onThemeChanged;
  final VoidCallback onOpenEqualizer;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 22),
      children: <Widget>[
        const Text('Kamu', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
        const SizedBox(height: 18),
        LiquidGlass(
          child: Row(children: <Widget>[
            const CircleAvatar(radius: 28, backgroundColor: Color(0xFFE33A50), child: Icon(Icons.person_rounded, color: Colors.white, size: 29)),
            const SizedBox(width: 13),
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
              Text('Pendengar U-Music', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
              SizedBox(height: 3), Text('Mode Guest • Data tersimpan di perangkat', style: TextStyle(fontSize: 11)),
            ])),
            const Icon(Icons.edit_rounded, size: 18),
          ]),
        ),
        const SizedBox(height: 22),
        const Text('Tampilan', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 10),
        LiquidGlass(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            const Text('Tema aplikasi', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            SegmentedButton<int>(
              segments: const <ButtonSegment<int>>[
                ButtonSegment<int>(value: 0, label: Text('Otomatis'), icon: Icon(Icons.schedule_rounded)),
                ButtonSegment<int>(value: 1, label: Text('Terang'), icon: Icon(Icons.light_mode_rounded)),
                ButtonSegment<int>(value: 2, label: Text('Gelap'), icon: Icon(Icons.dark_mode_rounded)),
              ],
              selected: <int>{themeModeIndex},
              onSelectionChanged: (Set<int> value) => onThemeChanged(value.first),
            ),
          ]),
        ),
        const SizedBox(height: 22),
        const Text('Audio', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        const SizedBox(height: 10),
        LiquidGlass(
          onTap: onOpenEqualizer,
          child: const Row(children: <Widget>[
            Icon(Icons.equalizer_rounded, color: Color(0xFFE23C53), size: 25),
            SizedBox(width: 12),
            Expanded(child: Text('Equalizer & Bass Booster', style: TextStyle(fontWeight: FontWeight.w700))),
            Icon(Icons.chevron_right_rounded),
          ]),
        ),
        const SizedBox(height: 10),
        LiquidGlass(
          child: const Row(children: <Widget>[
            Icon(Icons.data_saver_on_rounded, color: Color(0xFFE23C53), size: 25),
            SizedBox(width: 12),
            Expanded(child: Text('Data Saver', style: TextStyle(fontWeight: FontWeight.w700))),
            Text('Tidak aktif', style: TextStyle(fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 10),
        LiquidGlass(
          child: const Row(children: <Widget>[
            Icon(Icons.cloud_done_rounded, color: Color(0xFFE23C53), size: 25),
            SizedBox(width: 12),
            Expanded(child: Text('Backup & Restore', style: TextStyle(fontWeight: FontWeight.w700))),
            Text('Lokal', style: TextStyle(fontSize: 11)),
          ]),
        ),
        const SizedBox(height: 22),
        Text('U-Music • Build 1.0.0', style: Theme.of(context).textTheme.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}
