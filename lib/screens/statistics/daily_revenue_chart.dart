import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;

import '../../core/utils/animation_utils.dart';
import '../../data/models/sales_summary.dart';
import '../../l10n/app_localizations.dart';

class DailyRevenueChart extends StatefulWidget {
  final List<DailySalesPoint> points;
  final String Function(double) formatCurrency;

  const DailyRevenueChart({
    super.key,
    required this.points,
    required this.formatCurrency,
  });

  @override
  State<DailyRevenueChart> createState() => _DailyRevenueChartState();
}

class _DailyRevenueChartState extends State<DailyRevenueChart> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = math.max(0, widget.points.length - 1);
  }

  @override
  void didUpdateWidget(covariant DailyRevenueChart oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_selectedIndex >= widget.points.length) {
      _selectedIndex = math.max(0, widget.points.length - 1);
    }
  }

  void _selectBar(TapDownDetails details, double width, bool isRtl) {
    if (widget.points.isEmpty) return;
    const axisSpace = 58.0;
    const edgeSpace = 12.0;
    final plotLeft = isRtl ? edgeSpace : axisSpace;
    final plotRight = width - (isRtl ? axisSpace : edgeSpace);
    final slot = (plotRight - plotLeft) / widget.points.length;
    final rawIndex = isRtl
        ? ((plotRight - details.localPosition.dx) / slot).floor()
        : ((details.localPosition.dx - plotLeft) / slot).floor();
    final index = rawIndex.clamp(0, widget.points.length - 1);
    if (index != _selectedIndex) setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final selected = widget.points.isEmpty
        ? DailySalesPoint(date: DateTime.now(), revenue: 0, salesCount: 0)
        : widget.points[_selectedIndex];
    final maximum = widget.points.fold<double>(
      0,
      (value, point) => math.max(value, point.revenue),
    );
    final compact = NumberFormat.compact(locale: locale);
    final duration = context.reduceMotion ? Duration.zero : AppDurations.slow;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.dailyRevenue,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                l10n.lastSevenDays,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _SelectedDaySummary(
            point: selected,
            formatCurrency: widget.formatCurrency,
          ),
          const SizedBox(height: 18),
          Semantics(
            label: l10n.dailyRevenue,
            value:
                '${DateFormat.yMMMd(locale).format(selected.date)}, ${widget.formatCurrency(selected.revenue)}, ${l10n.saleCountLabel(selected.salesCount)}',
            child: SizedBox(
              height: 210,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) =>
                        _selectBar(details, constraints.maxWidth, isRtl),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0, end: 1),
                      duration: duration,
                      curve: AppCurves.easeOut,
                      builder: (context, progress, _) {
                        return CustomPaint(
                          painter: _RevenueBarsPainter(
                            points: widget.points,
                            selectedIndex: _selectedIndex,
                            maximum: maximum,
                            progress: progress,
                            primary: theme.colorScheme.primary,
                            gridColor: theme.colorScheme.outlineVariant,
                            labelColor: theme.colorScheme.onSurfaceVariant,
                            maxLabel: compact.format(maximum),
                            middleLabel: compact.format(maximum / 2),
                            isRtl: isRtl,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 58, end: 12),
            child: Row(
              children: [
                for (final point in widget.points)
                  Expanded(
                    child: Text(
                      DateFormat.E(locale).format(point.date),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectedDaySummary extends StatelessWidget {
  final DailySalesPoint point;
  final String Function(double) formatCurrency;

  const _SelectedDaySummary({
    required this.point,
    required this.formatCurrency,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();

    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.end,
      spacing: 16,
      runSpacing: 6,
      children: [
        Text(
          DateFormat.yMMMMd(locale).format(point.date),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              formatCurrency(point.revenue),
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            Text(
              l10n.saleCountLabel(point.salesCount),
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RevenueBarsPainter extends CustomPainter {
  final List<DailySalesPoint> points;
  final int selectedIndex;
  final double maximum;
  final double progress;
  final Color primary;
  final Color gridColor;
  final Color labelColor;
  final String maxLabel;
  final String middleLabel;
  final bool isRtl;

  const _RevenueBarsPainter({
    required this.points,
    required this.selectedIndex,
    required this.maximum,
    required this.progress,
    required this.primary,
    required this.gridColor,
    required this.labelColor,
    required this.maxLabel,
    required this.middleLabel,
    required this.isRtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    const axisSpace = 58.0;
    const edgeSpace = 12.0;
    const top = 8.0;
    const bottom = 4.0;
    final plotLeft = isRtl ? edgeSpace : axisSpace;
    final plotRight = size.width - (isRtl ? axisSpace : edgeSpace);
    final plotHeight = size.height - top - bottom;
    final plotWidth = plotRight - plotLeft;
    final slot = plotWidth / points.length;

    _drawGrid(canvas, plotLeft, plotRight, top, plotHeight);
    for (var index = 0; index < points.length; index++) {
      final fraction = maximum <= 0 ? 0.0 : points[index].revenue / maximum;
      final height = plotHeight * fraction * progress;
      if (height <= 0) continue;
      final visualIndex = isRtl ? points.length - 1 - index : index;
      final center = plotLeft + slot * (visualIndex + 0.5);
      final width = math.min(30.0, slot * 0.56);
      final rect = Rect.fromLTWH(
        center - width / 2,
        top + plotHeight - height,
        width,
        height,
      );
      final paint = Paint()
        ..color = index == selectedIndex
            ? primary
            : primary.withValues(alpha: 0.26);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(4)),
        paint,
      );
    }
  }

  void _drawGrid(
    Canvas canvas,
    double plotLeft,
    double plotRight,
    double top,
    double plotHeight,
  ) {
    final paint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    final labels = [maxLabel, middleLabel, '0'];
    for (var index = 0; index < 3; index++) {
      final y = top + plotHeight * index / 2;
      canvas.drawLine(Offset(plotLeft, y), Offset(plotRight, y), paint);
      final painter = TextPainter(
        text: TextSpan(
          text: labels[index],
          style: TextStyle(color: labelColor, fontSize: 10),
        ),
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: 52);
      final x = isRtl ? plotRight + 6 : plotLeft - painter.width - 6;
      painter.paint(canvas, Offset(x, y - painter.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _RevenueBarsPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.maximum != maximum ||
        oldDelegate.progress != progress ||
        oldDelegate.primary != primary ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.labelColor != labelColor ||
        oldDelegate.isRtl != isRtl;
  }
}
