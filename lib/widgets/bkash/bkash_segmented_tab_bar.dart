import 'package:flutter/material.dart';
import '../../theme/bkash_palette.dart';

class BkashSegmentedTabBar extends StatelessWidget {
  final TabController tabController;

  const BkashSegmentedTabBar({super.key, required this.tabController});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: BkashPalette.cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: BkashPalette.borderLight),
      ),
      child: TabBar(
        controller: tabController,
        dividerColor: Colors.transparent,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: BkashPalette.brandPink,
        ),
        labelColor: Colors.white,
        unselectedLabelColor: BkashPalette.textSecondary,
        labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
        tabs: const [
          Tab(text: 'Cash In'),
          Tab(text: 'Cash Out'),
          Tab(text: 'Received'),
        ],
      ),
    );
  }
}
