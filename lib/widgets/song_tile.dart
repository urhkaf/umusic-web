import 'package:flutter/material.dart';

import '../models/song_model.dart';
import 'liquid_glass.dart';

class SongTile extends StatelessWidget {
  const SongTile({super.key, required this.song, required this.onTap, this.trailing});
  final Song song;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: LiquidGlass(
        radius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        onTap: onTap,
        child: Row(children: <Widget>[
          SongArtwork(song: song, size: 52),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
            Text(song.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(song.artist, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color?.withOpacity(0.64), fontSize: 12)),
          ])),
          trailing ?? Icon(Icons.more_horiz_rounded, color: Theme.of(context).iconTheme.color?.withOpacity(0.7)),
        ]),
      ),
    );
  }
}
