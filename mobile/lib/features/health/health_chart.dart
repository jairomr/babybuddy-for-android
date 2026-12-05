import 'dart:math' as math;
import '../summary/care_insights.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../l10n/app_localizations.dart';

class HealthPoint {
  const HealthPoint(this.at, this.value);
  final DateTime at;
  final double value;
}

List<HealthPoint> healthPoints(Map<String, dynamic> trace) {
  final dates = trace['x'] as List? ?? [];
  final values = trace['y'] as List? ?? [];
  final points = <HealthPoint>[];
  for (var i = 0; i < math.min(dates.length, values.length); i++) {
    final at = DateTime.tryParse('${dates[i]}');
    final value = double.tryParse('${values[i]}');
    if (at != null && value != null && value.isFinite) {
      points.add(HealthPoint(at, value));
    }
  }
  return points..sort((a, b) => a.at.compareTo(b.at));
}

/// Uses authoritative report series, including separate manual/calculated BMI series.
class HealthChart extends StatelessWidget {
  const HealthChart({super.key, required this.figure});
  final Map<String, dynamic> figure;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final traces = (figure['data'] as List? ?? []).cast<Map>();
    final unit = '${figure['layout']?['yaxis']?['title']?['text'] ?? ''}';
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.healthEvolution, style: Theme.of(context).textTheme.titleLarge),
        CareInsightSections(sections: figure['insights'] as List? ?? []),
        if (traces.isEmpty) Text(l.summaryNoRecord),
        for (final trace in traces)
          Builder(
            builder: (context) {
              final points = healthPoints(Map<String, dynamic>.from(trace));
              if (points.isEmpty) return const SizedBox.shrink();
              final min = points.map((p) => p.value).reduce(math.min);
              final max = points.map((p) => p.value).reduce(math.max);
              final number = NumberFormat.decimalPattern(locale)
                ..maximumFractionDigits = 2;
              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${trace['name'] ?? unit}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(unit, style: Theme.of(context).textTheme.bodySmall),
                      Text(number.format(max), textAlign: TextAlign.end),
                      Semantics(
                        label:
                            '${trace['name']}: ${points.map((p) => '${DateFormat.yMd(locale).format(p.at)}: ${number.format(p.value)}').join('; ')}',
                        child: SizedBox(
                          height: 140,
                          child: CustomPaint(
                            painter: _HealthPlot(
                              points,
                              colors.primary,
                              colors.outlineVariant,
                            ),
                          ),
                        ),
                      ),
                      Text(number.format(min), textAlign: TextAlign.end),
                      Wrap(
                        runSpacing: 8,
                        alignment: WrapAlignment.spaceBetween,
                        spacing: 16,
                        children: [
                          Text(DateFormat.yMd(locale).format(points.first.at)),
                          if (points.length > 1)
                            Text(DateFormat.yMd(locale).format(points.last.at)),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        if ((figure['unconverted'] as List? ?? []).isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(l.healthUnconverted),
          ),
      ],
    );
  }
}

class _HealthPlot extends CustomPainter {
  _HealthPlot(this.points, this.color, this.grid);
  final List<HealthPoint> points;
  final Color color, grid;
  @override
  void paint(Canvas canvas, Size size) {
    final min = points.map((p) => p.value).reduce(math.min);
    final max = points.map((p) => p.value).reduce(math.max);
    final range = max - min;
    final start = points.first.at.millisecondsSinceEpoch;
    final span = points.last.at.millisecondsSinceEpoch - start;
    final rect = Rect.fromLTWH(
      5,
      5,
      math.max(0, size.width - 10),
      math.max(0, size.height - 10),
    );
    final background = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (final fraction in [0.0, .5, 1.0]) {
      final y = rect.top + rect.height * fraction;
      canvas.drawLine(Offset(rect.left, y), Offset(rect.right, y), background);
    }
    final positions = points
        .map(
          (p) => Offset(
            rect.left +
                rect.width *
                    (span == 0
                        ? .5
                        : (p.at.millisecondsSinceEpoch - start) / span),
            rect.bottom -
                rect.height * (range == 0 ? .5 : (p.value - min) / range),
          ),
        )
        .toList();
    final pen = Paint()
      ..color = color
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke;
    final path = Path()..moveTo(positions.first.dx, positions.first.dy);
    for (final position in positions.skip(1)) {
      path.lineTo(position.dx, position.dy);
    }
    canvas.drawPath(path, pen);
    pen.style = PaintingStyle.fill;
    for (final position in positions) {
      canvas.drawCircle(position, 3.5, pen);
    }
  }

  @override
  bool shouldRepaint(covariant _HealthPlot oldDelegate) =>
      oldDelegate.points != points ||
      oldDelegate.color != color ||
      oldDelegate.grid != grid;
}
