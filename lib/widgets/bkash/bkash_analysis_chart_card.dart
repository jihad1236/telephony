import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/bkash_controller.dart';
import '../../theme/bkash_palette.dart';

class BkashAnalysisChartCard extends StatelessWidget {
  final BkashController controller;

  const BkashAnalysisChartCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final type = controller.activeType.value;
      final filter = controller.selectedFilter.value;
      final points = controller.chartPoints;
      final accent = BkashPalette.accentFor(type);
      final chartMaxY = controller.chartMaxY(points, type);
      final spots = controller.chartSpots(points, type);

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        decoration: BoxDecoration(
          color: BkashPalette.cardBg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: BkashPalette.borderLight),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${filter.label} Analysis Chart',
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: BkashPalette.textPrimary,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accent.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    controller.activeTabLabel,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 160,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (points.length - 1).toDouble(),
                  minY: 0,
                  maxY: chartMaxY,
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: chartMaxY / 3,
                    getDrawingHorizontalLine: (_) => const FlLine(
                      color: BkashPalette.borderLight,
                      strokeWidth: 1,
                      dashArray: [4, 4],
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: chartMaxY / 3,
                        getTitlesWidget: (value, _) => Text(
                          controller.formatCompactMoney(value),
                          style: const TextStyle(
                            color: BkashPalette.textSecondary,
                            fontSize: 10.5,
                          ),
                        ),
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: 1,
                        reservedSize: 24,
                        getTitlesWidget: (value, _) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= points.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              points[idx].label,
                              style: const TextStyle(
                                color: BkashPalette.textSecondary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => BkashPalette.textPrimary,
                      getTooltipItems: (touched) => touched.map((s) {
                        final idx = s.x.toInt();
                        final label = (idx >= 0 && idx < points.length)
                            ? points[idx].label
                            : '';
                        return LineTooltipItem(
                          '$label\nTk ${controller.formatMoney(s.y)}',
                          const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      curveSmoothness: 0.35,
                      preventCurveOverShooting: true,
                      color: accent,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                          radius: 3.5,
                          color: Colors.white,
                          strokeWidth: 2,
                          strokeColor: accent,
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            accent.withValues(alpha: 0.28),
                            accent.withValues(alpha: 0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _BreakdownPill(
                    label: 'Cash In',
                    amount: controller.formatCompactMoney(controller.totalCashIn),
                    color: BkashPalette.cashInGreen,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BreakdownPill(
                    label: 'Cash Out',
                    amount: controller.formatCompactMoney(
                      controller.totalCashOut,
                    ),
                    color: BkashPalette.brandPink,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _BreakdownPill(
                    label: 'Received',
                    amount: controller.formatCompactMoney(
                      controller.totalReceived,
                    ),
                    color: BkashPalette.receivedBlue,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _BreakdownPill extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;

  const _BreakdownPill({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: BkashPalette.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            'Tk $amount',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
