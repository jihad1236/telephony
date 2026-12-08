import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/bkash_controller.dart';
import '../../models/bkash_transaction.dart';
import '../../theme/bkash_palette.dart';

class BkashFilterChipBar extends StatelessWidget {
  final BkashController controller;

  const BkashFilterChipBar({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 38,
      child: Obx(() {
        final selected = controller.selectedFilter.value;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: BkashTimeFilter.values.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final filter = BkashTimeFilter.values[index];
            final isSelected = filter == selected;
            return GestureDetector(
              onTap: () => controller.setFilter(filter),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? BkashPalette.brandPink
                      : BkashPalette.cardBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected
                        ? BkashPalette.brandPink
                        : BkashPalette.borderLight,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: BkashPalette.brandPink.withValues(
                              alpha: 0.25,
                            ),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ]
                      : null,
                ),
                child: Center(
                  child: Text(
                    filter.label,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight:
                          isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected
                          ? Colors.white
                          : BkashPalette.textSecondary,
                    ),
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
