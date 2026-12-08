import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/bkash_controller.dart';
import '../../models/bkash_transaction.dart';
import '../../theme/bkash_palette.dart';

class BkashHeroSummaryCard extends StatelessWidget {
  final BkashController controller;

  const BkashHeroSummaryCard({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final type = controller.activeType.value;
      final filter = controller.selectedFilter.value;
      final accent = BkashPalette.accentFor(type);

      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(16),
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
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                type == BkashTxType.cashOut
                    ? Icons.north_east_rounded
                    : Icons.south_west_rounded,
                color: accent,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${controller.heroTitle} (${filter.label})',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: BkashPalette.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tk ${controller.formatMoney(controller.activeTotal)}',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: accent,
                      letterSpacing: -0.4,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: BkashPalette.surfaceBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${controller.activeCount} tx',
                style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: BkashPalette.textPrimary,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
