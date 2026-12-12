import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat;

import '../../core/theme/app_icons.dart';
import '../../core/utils/animation_utils.dart';
import '../../core/utils/digits.dart';
import '../../data/models/sales_summary.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/common/paper_header.dart';

const _barColorLight = Color(0xFFECE7DB);
const _barColorDark = Color(0xFF2C2823);
const _highlightLight = Color(0xFF3E5C48);
const _highlightDark = Color(0xFF8FB996);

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
    final slot = width / widget.points.length;
    final dx = details.localPosition.dx;
    final rawIndex = isRtl
        ? ((width - dx) / slot).floor()
        : (dx / slot).floor();
    final index = rawIndex.clamp(0, widget.points.length - 1);
    if (index != _selectedIndex) setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final paper = PaperPalette.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final locale = Localizations.localeOf(context).toLanguageTag();
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    final selected = widget.points.isEmpty
        ? DailySalesPoint(date: DateTime.now(), revenue: 0, salesCount: 0)
        : widget.points[_selectedIndex];
    final maximum = widget.points.fold<double>(
      0,
      (value, point) => math.max(value, point.revenue),
    );
    final weekTotal = widget.points.fold<double>(
      0,
      (sum, point) => sum + point.revenue,
    );
    final peak = widget.points.isEmpty
        ? null
        : widget.points.reduce(
            (best, point) => point.revenue > best.revenue ? point : best,
          );
    final duration = context.reduceMotion ? Duration.zero : AppDurations.slow;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: paper.card,
        border: Border.all(color: paper.border),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.dailyRevenue,
                      style: paperDisplayStyle(
                        context,
                        size: 21,
                        weight: FontWeight.w600,
                        color: paper.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.lastSevenDays,
                      style: paperBodyStyle(
                        context,
                        size: 13,
                        weight: FontWeight.w400,
                        color: paper.muted,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                widget.formatCurrency(weekTotal),
                style: paperBodyStyle(
                  context,
                  size: 13,
                  weight: FontWeight.w500,
                  color: paper.muted,
                ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (maximum <= 0)
            SizedBox(
              height: 150,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      AppIcons.statistics,
                      size: 32,
                      color: paper.muted.withValues(alpha: 0.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.noSalesData,
                      textAlign: TextAlign.center,
                      style: paperBodyStyle(
                        context,
                        size: 14,
                        weight: FontWeight.w400,
                        color: paper.muted,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Semantics(
              label: l10n.dailyRevenue,
              value:
                  '${DateFormat.yMMMd(locale).format(selected.date)}, ${widget.formatCurrency(selected.revenue)}, ${l10n.saleCountLabel(selected.salesCount)}',
              child: SizedBox(
                height: 150,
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
                              barColor: dark ? _barColorDark : _barColorLight,
                              highlightColor: dark
                                  ? _highlightDark
                                  : _highlightLight,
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
            Row(
              children: [
                for (final point in widget.points)
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        Digits.toLatin(DateFormat.E(locale).format(point.date)),
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        style: paperBodyStyle(
                          context,
                          size: 11.5,
                          weight: FontWeight.w400,
                          color: paper.muted,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.peakDay(DateFormat.EEEE(locale).format(peak!.date)),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: paperBodyStyle(
                      context,
                      size: 13.5,
                      weight: FontWeight.w500,
                      color: paper.ink,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  widget.formatCurrency(peak.revenue),
                  style:
                      paperBodyStyle(
                        context,
                        size: 13.5,
                        weight: FontWeight.w600,
                        color: paper.ink,
                      ).copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RevenueBarsPainter extends CustomPainter {
  final List<DailySalesPoint> points;
  final int selectedIndex;
  final double maximum;
  final double progress;
  final Color barColor;
  final Color highlightColor;
  final bool isRtl;

  const _RevenueBarsPainter({
    required this.points,
    required this.selectedIndex,
    required this.maximum,
    required this.progress,
    required this.barColor,
    required this.highlightColor,
    required this.isRtl,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    const top = 6.0;
    const bottom = 2.0;
    final plotHeight = size.height - top - bottom;
    final slot = size.width / points.length;

    for (var index = 0; index < points.length; index++) {
      final fraction = maximum <= 0 ? 0.0 : points[index].revenue / maximum;
      final barHeight = plotHeight * fraction * progress;
      if (barHeight <= 0) continue;
      final visualIndex = isRtl ? points.length - 1 - index : index;
      final center = slot * (visualIndex + 0.5);
      final width = math.min(34.0, slot * 0.62);
      final rect = Rect.fromLTWH(
        center - width / 2,
        top + plotHeight - barHeight,
        width,
        barHeight,
      );
      final paint = Paint()
        ..color = index == selectedIndex ? highlightColor : barColor;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(10),
          topRight: const Radius.circular(10),
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RevenueBarsPainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.maximum != maximum ||
        oldDelegate.progress != progress ||
        oldDelegate.barColor != barColor ||
        oldDelegate.highlightColor != highlightColor ||
        oldDelegate.isRtl != isRtl;
  }
}
