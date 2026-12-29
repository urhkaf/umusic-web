import 'dart:ui';

import 'package:flutter/material.dart';

import '../models/song_model.dart';

class LiquidGlass extends StatelessWidget {
  const LiquidGlass({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 26,
    this.opacity,
    this.tint,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double? opacity;
  final Color? tint;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool dark = Theme.of(context).brightness == Brightness.dark;
    final Color base = tint ?? (dark ? const Color(0xFF202026) : Colors.white);
    final Widget glass = ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            color: base.withOpacity(opacity ?? (dark ? 0.58 : 0.68)),
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: Colors.white.withOpacity(dark ? 0.18 : 0.74), width: 1.1),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Colors.white.withOpacity(dark ? 0.13 : 0.62),
                base.withOpacity(dark ? 0.42 : 0.22),
                base.withOpacity(dark ? 0.28 : 0.42),
              ],
              stops: const <double>[0, 0.35, 1],
            ),
            boxShadow: <BoxShadow>[
              BoxShadow(color: Colors.black.withOpacity(dark ? 0.22 : 0.06), blurRadius: 24, offset: const Offset(0, 10)),
            ],
          ),
          child: Stack(children: <Widget>[
            Positioned(
              left: 5, right: 5, top: 0,
              child: IgnorePointer(child: Container(
                height: 1.3,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(99),
                  gradient: LinearGradient(colors: <Color>[
                    Colors.white.withOpacity(0),
                    Colors.white.withOpacity(dark ? 0.5 : 0.98),
                    Colors.white.withOpacity(0),
                  ]),
                ),
              )),
            ),
            child,
          ]),
        ),
      ),
    );
    if (onTap == null) return glass;
    return Material(color: Colors.transparent, child: InkWell(borderRadius: BorderRadius.circular(radius), onTap: onTap, child: glass));
  }
}

class SongArtwork extends StatelessWidget {
  const SongArtwork({super.key, required this.song, this.size = 56});
  final Song song;
  final double size;

  @override
  Widget build(BuildContext context) {
    final Color color = HSLColor.fromAHSL(1, song.coverHue.toDouble(), 0.72, 0.52).toColor();
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[color.withOpacity(0.95), color.withOpacity(0.48), const Color(0xFF171720)],
        ),
        boxShadow: <BoxShadow>[BoxShadow(color: color.withOpacity(0.24), blurRadius: 14, offset: const Offset(0, 5))],
      ),
      child: Icon(Icons.graphic_eq_rounded, color: Colors.white.withOpacity(0.92), size: size * 0.46),
    );
  }
}
