import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/bkash_controller.dart';
import '../models/bkash_transaction.dart';
import '../theme/bkash_palette.dart';
import '../widgets/bkash/bkash_analysis_chart_card.dart';
import '../widgets/bkash/bkash_filter_chip_bar.dart';
import '../widgets/bkash/bkash_hero_summary_card.dart';
import '../widgets/bkash/bkash_segmented_tab_bar.dart';
import '../widgets/bkash/bkash_top_banner.dart';
import '../widgets/bkash/bkash_transaction_list.dart';

class BkashCashInView extends StatelessWidget {
  const BkashCashInView({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BkashController>(
      init: BkashController(),
      builder: (controller) => Scaffold(
        backgroundColor: BkashPalette.surfaceBg,
        body: NestedScrollView(
          physics: const BouncingScrollPhysics(),
          headerSliverBuilder: (_, _) => [
            SliverToBoxAdapter(
              child: Column(
                children: [
                  BkashTopBanner(controller: controller),
                  const SizedBox(height: 14),
                  BkashFilterChipBar(controller: controller),
                  const SizedBox(height: 14),
                  BkashHeroSummaryCard(controller: controller),
                  const SizedBox(height: 14),
                  BkashAnalysisChartCard(controller: controller),
                  const SizedBox(height: 14),
                  BkashSegmentedTabBar(
                    tabController: controller.tabController,
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ],
          body: Obx(() {
            if (controller.isLoading) {
              return const Center(
                child: CircularProgressIndicator(
                  color: BkashPalette.brandPink,
                ),
              );
            }
            return TabBarView(
              controller: controller.tabController,
              children: [
                BkashTransactionList(
                  controller: controller,
                  transactions: controller.cashInList,
                  type: BkashTxType.cashIn,
                ),
                BkashTransactionList(
                  controller: controller,
                  transactions: controller.cashOutList,
                  type: BkashTxType.cashOut,
                ),
                BkashTransactionList(
                  controller: controller,
                  transactions: controller.receivedList,
                  type: BkashTxType.received,
                ),
              ],
            );
          }),
        ),
      ),
    );
  }
}
