import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_colors.dart';
import '../../l10n/app_localizations.dart';
import 'streaks_stats_data.dart';

/// The adherence trend line: one point per day, a dashed target line, and the
/// first, middle and last date underneath. Drawn left to right in every
/// language (it is a time axis), with the dates written in the app language.
class StreakTrendChart extends StatelessWidget {
  const StreakTrendChart({
    super.key,
    required this.points,
    this.targetPercent = StreaksStatsData.targetPercent,
  });

  final List<StreakTrendPoint> points;
  final int targetPercent;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    if (points.isEmpty) {
      return Center(
        child: Text(
          l10n.streaksTrendNoData,
          style: const TextStyle(color: AppColors.formSubtitle, fontSize: 12),
        ),
      );
    }

    final dates = DateFormat.MMMd(Localizations.localeOf(context).toString());

    return Semantics(
      label: l10n.streaksTrendSemantics(points.last.percent),
      child: ExcludeSemantics(
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: CustomPaint(
            painter: _TrendPainter(
              points: points,
              targetPercent: targetPercent,
              targetLabel: l10n.streaksTarget(targetPercent),
              firstLabel: dates.format(points.first.date),
              middleLabel: dates.format(points[points.length ~/ 2].date),
              lastLabel: dates.format(points.last.date),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _TrendPainter extends CustomPainter {
  const _TrendPainter({
    required this.points,
    required this.targetPercent,
    required this.targetLabel,
    required this.firstLabel,
    required this.middleLabel,
    required this.lastLabel,
  });

  final List<StreakTrendPoint> points;
  final int targetPercent;
  final String targetLabel;
  final String firstLabel;
  final String middleLabel;
  final String lastLabel;

  static const _left = 36.0;
  static const _right = 8.0;
  static const _top = 10.0;
  static const _bottom = 24.0;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width - _left - _right;
    final height = size.height - _top - _bottom;

    final grid = Paint()
      ..color = AppColors.streakTrendGrid
      ..strokeWidth = 1;
    final targetPaint = Paint()
      ..color = AppColors.streakTrendTarget
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final line = Paint()
      ..color = AppColors.streakTrend
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    for (final percent in const [50, 80, 100]) {
      final y = _y(percent, height);
      canvas.drawLine(Offset(_left, y), Offset(_left + width, y), grid);
    }

    final targetY = _y(targetPercent, height);
    for (var x = _left; x < _left + width; x += 7) {
      canvas.drawLine(
        Offset(x, targetY),
        Offset(math.min(x + 4, _left + width), targetY),
        targetPaint,
      );
    }

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final x = _x(i, width);
      final y = _y(points[i].percent, height);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, line);

    final latest = Offset(
      _x(points.length - 1, width),
      _y(points.last.percent, height),
    );
    canvas.drawCircle(latest, 4, Paint()..color = AppColors.surface);
    canvas.drawCircle(latest, 3, Paint()..color = AppColors.streakTrend);

    _text(canvas, '100%', const Offset(0, 2), AppColors.formSubtitle);
    _text(
      canvas,
      '$targetPercent%',
      Offset(3, targetY - 5),
      AppColors.streakTrendTarget,
    );
    _text(canvas, '50%', Offset(3, _y(50, height) - 5), AppColors.formSubtitle);
    _text(
      canvas,
      targetLabel,
      Offset(_left + width, targetY - 16),
      AppColors.streakTrendTarget,
      anchor: _Anchor.end,
    );

    final labelY = size.height - 14;
    _text(canvas, firstLabel, Offset(_left, labelY), AppColors.formSubtitle);
    _text(
      canvas,
      middleLabel,
      Offset(_left + width / 2, labelY),
      AppColors.formSubtitle,
      anchor: _Anchor.center,
    );
    _text(
      canvas,
      lastLabel,
      Offset(_left + width, labelY),
      AppColors.formSubtitle,
      anchor: _Anchor.end,
    );
  }

  double _x(int index, double width) {
    if (points.length == 1) return _left + width / 2;
    return _left + width * (index / (points.length - 1));
  }

  double _y(int percent, double height) {
    final value = percent.clamp(40, 100).toDouble();
    return _top + height * (1 - ((value - 40) / 60));
  }

  void _text(
    Canvas canvas,
    String text,
    Offset at,
    Color color, {
    _Anchor anchor = _Anchor.start,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.w500,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    final dx = switch (anchor) {
      _Anchor.start => at.dx,
      _Anchor.center => at.dx - painter.width / 2,
      _Anchor.end => at.dx - painter.width,
    };
    painter.paint(canvas, Offset(dx, at.dy));
  }

  @override
  bool shouldRepaint(covariant _TrendPainter old) {
    return old.points != points ||
        old.targetPercent != targetPercent ||
        old.targetLabel != targetLabel ||
        old.firstLabel != firstLabel ||
        old.middleLabel != middleLabel ||
        old.lastLabel != lastLabel;
  }
}

enum _Anchor { start, center, end }
