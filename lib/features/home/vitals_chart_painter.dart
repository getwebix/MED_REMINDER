import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/constants/app_colors.dart';
import 'vitals_chart_data.dart';
import 'vitals_data.dart';

/// The line chart of one vital: a line (two for blood pressure), a shaded
/// reference band, a grid with values, three dates underneath, and a tap
/// that picks the nearest reading. Drawn left to right in every language (it
/// is a time axis); the dates are written in the app language.
class VitalsLineChart extends StatelessWidget {
  const VitalsLineChart({
    super.key,
    required this.type,
    required this.readings,
    required this.selected,
    required this.onSelected,
    this.semanticsLabel,
  });

  final VitalType type;
  final List<VitalChartReading> readings;
  final VitalChartReading? selected;
  final ValueChanged<VitalChartReading> onSelected;
  final String? semanticsLabel;

  static const double _left = _VitalsPainter.left;
  static const double _right = _VitalsPainter.right;

  void _pick(Offset position, Size size) {
    if (readings.isEmpty) return;
    final usable = math.max(1.0, size.width - _left - _right);
    final x = (position.dx - _left).clamp(0.0, usable);
    final index = ((x / usable) * (readings.length - 1)).round().clamp(
      0,
      readings.length - 1,
    );
    onSelected(readings[index]);
  }

  @override
  Widget build(BuildContext context) {
    final dates = DateFormat.MMMd(Localizations.localeOf(context).toString());

    return Semantics(
      label: semanticsLabel,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTapDown: (details) => _pick(details.localPosition, size),
              child: CustomPaint(
                size: size,
                painter: _VitalsPainter(
                  type: type,
                  readings: readings,
                  referenceRange: VitalsChartData.referenceRange(type),
                  selected: selected,
                  dateLabel: (date) => dates.format(date),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _VitalsPainter extends CustomPainter {
  const _VitalsPainter({
    required this.type,
    required this.readings,
    required this.referenceRange,
    required this.selected,
    required this.dateLabel,
  });

  final VitalType type;
  final List<VitalChartReading> readings;
  final VitalReferenceRange? referenceRange;
  final VitalChartReading? selected;
  final String Function(DateTime) dateLabel;

  static const double left = 34;
  static const double right = 10;
  static const double _top = 10;
  static const double _bottom = 28;

  @override
  void paint(Canvas canvas, Size size) {
    if (readings.isEmpty) return;

    final values = <double>[
      ...readings.map((r) => r.primaryValue),
      ...readings.map((r) => r.secondaryValue).whereType<double>(),
      if (referenceRange != null) ...[
        referenceRange!.minimum,
        referenceRange!.maximum,
      ],
    ];

    var minValue = values.reduce(math.min);
    var maxValue = values.reduce(math.max);
    final padding = math.max((maxValue - minValue) * 0.20, 5.0);
    minValue -= padding;
    maxValue += padding;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - _top - _bottom;

    double xFor(int index) {
      if (readings.length == 1) return left + chartWidth / 2;
      return left + (index / (readings.length - 1)) * chartWidth;
    }

    double yFor(double value) {
      final ratio = (value - minValue) / (maxValue - minValue);
      return _top + chartHeight - (ratio * chartHeight);
    }

    final reference = referenceRange;
    if (reference != null) {
      canvas.drawRect(
        Rect.fromLTRB(
          left,
          yFor(reference.maximum),
          size.width - right,
          yFor(reference.minimum),
        ),
        Paint()..color = AppColors.successBackground.withValues(alpha: 0.75),
      );
    }

    final grid = Paint()
      ..color = AppColors.outline.withValues(alpha: 0.85)
      ..strokeWidth = 1;
    const gridLines = 4;
    for (var i = 0; i <= gridLines; i++) {
      final y = _top + (chartHeight / gridLines) * i;
      canvas.drawLine(Offset(left, y), Offset(size.width - right, y), grid);

      final value = maxValue - ((maxValue - minValue) / gridLines) * i;
      final painter = TextPainter(
        text: TextSpan(
          text: type == VitalType.weight
              ? value.toStringAsFixed(1)
              : value.round().toString(),
          style: const TextStyle(color: AppColors.formSubtitle, fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, Offset(0, y - painter.height / 2));
    }

    final isPressure = type == VitalType.bloodPressure;
    _series(
      canvas,
      xFor,
      yFor,
      isPressure ? AppColors.headerDark : AppColors.formAccent,
      (r) => r.primaryValue,
    );
    if (isPressure) {
      _series(
        canvas,
        xFor,
        yFor,
        AppColors.formAccent,
        (r) => r.secondaryValue ?? r.primaryValue,
      );
    }

    _dates(canvas, size, xFor);

    final pick = selected;
    if (pick != null) {
      final index = readings.indexOf(pick);
      if (index >= 0) {
        final x = xFor(index);
        canvas.drawLine(
          Offset(x, _top),
          Offset(x, _top + chartHeight),
          Paint()
            ..color = AppColors.formAccent.withValues(alpha: 0.35)
            ..strokeWidth = 1,
        );
      }
    }
  }

  void _series(
    Canvas canvas,
    double Function(int) xFor,
    double Function(double) yFor,
    Color color,
    double Function(VitalChartReading) valueFor,
  ) {
    final line = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;
    final point = Paint()..color = color;

    final path = Path();
    for (var i = 0; i < readings.length; i++) {
      final x = xFor(i);
      final y = yFor(valueFor(readings[i]));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, line);

    for (var i = 0; i < readings.length; i++) {
      final center = Offset(xFor(i), yFor(valueFor(readings[i])));
      final isSelected = identical(readings[i], selected);
      if (isSelected) {
        canvas.drawCircle(center, 6, Paint()..color = AppColors.surface);
      }
      canvas.drawCircle(center, isSelected ? 4 : 3, point);
    }
  }

  void _dates(Canvas canvas, Size size, double Function(int) xFor) {
    final indexes = <int>{0, readings.length ~/ 2, readings.length - 1}.toList()
      ..sort();

    for (final index in indexes) {
      final painter = TextPainter(
        text: TextSpan(
          text: dateLabel(readings[index].recordedAt),
          style: const TextStyle(
            color: AppColors.formAccent,
            fontSize: 9,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      final x = (xFor(index) - painter.width / 2).clamp(
        left,
        math.max(left, size.width - right - painter.width),
      );
      painter.paint(canvas, Offset(x.toDouble(), size.height - painter.height));
    }
  }

  @override
  bool shouldRepaint(covariant _VitalsPainter old) {
    return old.readings != readings ||
        old.selected != selected ||
        old.type != type ||
        old.referenceRange != referenceRange;
  }
}
