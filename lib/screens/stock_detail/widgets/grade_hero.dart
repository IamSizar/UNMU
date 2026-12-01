// Top of the stock detail screen: logo, name, ticker and the grade ring
// with the Halal / Mixed / Not halal verdict.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../theme/halal_fintech_theme.dart';
import 'detail_style.dart';

class GradeHero extends StatelessWidget {
  final String name;
  final String ticker;
  final String exchange;
  final Widget logo;
  final String status;
  final String? grade;
  final int checksPassed;

  const GradeHero({
    super.key,
    required this.name,
    required this.ticker,
    required this.exchange,
    required this.logo,
    required this.status,
    required this.grade,
    required this.checksPassed,
  });

  @override
  Widget build(BuildContext context) {
    final s = DetailStyle.of(context);
    final color = grade != null
        ? HalalFintechTheme.getGradeColor(grade)
        : HalalFintechTheme.getStatusColor(status);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 14),
      padding: const EdgeInsets.all(20),
      decoration: s.cardDecoration().copyWith(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [color.withValues(alpha: s.isDark ? 0.16 : 0.10), s.card],
            ),
          ),
      child: Column(children: [
        Row(children: [
          SizedBox(width: 52, height: 52, child: ClipOval(child: logo)),
          const SizedBox(width: 14),
          Expanded(child: _titles(s)),
        ]),
        const SizedBox(height: 22),
        Row(children: [
          _GradeRing(grade: grade ?? '–', color: color, fill: checksPassed / 3, track: s.track),
          const SizedBox(width: 18),
          Expanded(child: _verdict(s, color)),
        ]),
      ]),
    );
  }

  Widget _titles(DetailStyle s) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: s.text, fontSize: 22, fontWeight: FontWeight.w700, height: 1.15)),
          const SizedBox(height: 4),
          Text('$ticker · $exchange',
              style: TextStyle(color: s.muted, fontSize: 14, letterSpacing: 0.3)),
        ],
      );

  Widget _verdict(DetailStyle s, Color color) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(statusLabel(status),
                style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 15)),
          ),
          const SizedBox(height: 10),
          Text('stockDetail.checksPassed'.trParams({'n': '$checksPassed'}),
              style: TextStyle(color: s.text, fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      );
}

/// Circular gauge showing the grade letter; the arc shows checks passed.
class _GradeRing extends StatelessWidget {
  final String grade;
  final Color color;
  final double fill;
  final Color track;
  const _GradeRing({required this.grade, required this.color, required this.fill, required this.track});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 92,
      child: CustomPaint(
        painter: _RingPainter(color: color, fill: fill, track: track),
        child: Center(
          child: Text(grade,
              style: TextStyle(color: color, fontSize: 38, fontWeight: FontWeight.w800)),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final Color color;
  final double fill;
  final Color track;
  _RingPainter({required this.color, required this.fill, required this.track});

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final arc = (Offset.zero & size).deflate(stroke / 2);
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final fg = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(arc, 0, 2 * math.pi, false, base);
    canvas.drawArc(arc, -math.pi / 2, 2 * math.pi * fill.clamp(0.0, 1.0), false, fg);
  }

  @override
  bool shouldRepaint(_RingPainter old) =>
      old.fill != fill || old.color != color || old.track != track;
}
