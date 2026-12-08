import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:telephony/telephony.dart';
import '../models/bkash_transaction.dart';
import 'sms_controller.dart';

class BkashController extends GetxController
    with GetSingleTickerProviderStateMixin {
  final SmsController _smsController = Get.find<SmsController>();

  late final TabController tabController;
  final Rx<BkashTimeFilter> selectedFilter = BkashTimeFilter.oneYear.obs;
  final Rx<BkashTxType> activeType = BkashTxType.cashIn.obs;

  @override
  void onInit() {
    super.onInit();
    tabController = TabController(length: 3, vsync: this)
      ..addListener(_onTabChanged);
  }

  void _onTabChanged() {
    if (!tabController.indexIsChanging) {
      setTabIndex(tabController.index);
    }
  }

  @override
  void onClose() {
    tabController.removeListener(_onTabChanged);
    tabController.dispose();
    super.onClose();
  }

  bool get isLoading => _smsController.isLoading.value;

  void setFilter(BkashTimeFilter filter) {
    selectedFilter.value = filter;
  }

  void setTabIndex(int index) {
    if (index >= 0 && index < BkashTxType.values.length) {
      activeType.value = BkashTxType.values[index];
    }
  }

  Future<void> refreshMessages() => _smsController.loadMessages();

  List<BkashTransaction> _filtered(
    List<SmsMessage> source,
    BkashTxType type,
  ) {
    final now = DateTime.now();
    final filter = selectedFilter.value;
    return source
        .map((m) => BkashTransaction.tryParse(m, type))
        .whereType<BkashTransaction>()
        .where((tx) => filter.matches(tx.date, now))
        .toList();
  }

  List<BkashTransaction> get cashInList =>
      _filtered(_smsController.bkashCashInMessages, BkashTxType.cashIn);

  List<BkashTransaction> get cashOutList =>
      _filtered(_smsController.bkashCashOutMessages, BkashTxType.cashOut);

  List<BkashTransaction> get receivedList =>
      _filtered(_smsController.bkashReceivedMessages, BkashTxType.received);

  double _sum(List<BkashTransaction> list) =>
      list.fold(0.0, (acc, tx) => acc + tx.amount);

  double get totalCashIn => _sum(cashInList);
  double get totalCashOut => _sum(cashOutList);
  double get totalReceived => _sum(receivedList);

  double get activeTotal {
    switch (activeType.value) {
      case BkashTxType.cashIn:
        return totalCashIn;
      case BkashTxType.cashOut:
        return totalCashOut;
      case BkashTxType.received:
        return totalReceived;
    }
  }

  int get activeCount {
    switch (activeType.value) {
      case BkashTxType.cashIn:
        return cashInList.length;
      case BkashTxType.cashOut:
        return cashOutList.length;
      case BkashTxType.received:
        return receivedList.length;
    }
  }

  String get heroTitle {
    switch (activeType.value) {
      case BkashTxType.cashIn:
        return 'Total Cash In';
      case BkashTxType.cashOut:
        return 'Total Cash Out';
      case BkashTxType.received:
        return 'Total Received';
    }
  }

  String get activeTabLabel => heroTitle.replaceFirst('Total ', '');

  String partyLabelFor(BkashTxType type) {
    switch (type) {
      case BkashTxType.cashIn:
      case BkashTxType.received:
        return 'From';
      case BkashTxType.cashOut:
        return 'At';
    }
  }

  String emptyLabelFor(BkashTxType type) {
    switch (type) {
      case BkashTxType.cashIn:
        return 'No Cash In transactions in this range';
      case BkashTxType.cashOut:
        return 'No Cash Out transactions in this range';
      case BkashTxType.received:
        return 'No Received transactions in this range';
    }
  }

  List<BkashChartPoint> get chartPoints {
    final now = DateTime.now();
    final filter = selectedFilter.value;
    final all = [...cashInList, ...cashOutList, ...receivedList];

    switch (filter) {
      case BkashTimeFilter.weekly:
        return List.generate(7, (i) {
          final dayOffset = 6 - i;
          final target = now.subtract(Duration(days: dayOffset));
          final label =
              dayOffset == 0 ? 'Today' : '${target.day}/${target.month}';
          return _sumBucket(
            label: label,
            items: all.where((tx) {
              final d = tx.date;
              return d.year == target.year &&
                  d.month == target.month &&
                  d.day == target.day;
            }),
          );
        });

      case BkashTimeFilter.monthly:
        return List.generate(4, (i) {
          final startDaysAgo = (3 - i) * 7 + 7;
          final endDaysAgo = (3 - i) * 7;
          final start = now.subtract(Duration(days: startDaysAgo));
          final end = now.subtract(Duration(days: endDaysAgo));
          return _sumBucket(
            label: 'W${i + 1}',
            items: all.where((tx) {
              final d = tx.date;
              return !d.isBefore(start) &&
                  d.isBefore(end.add(const Duration(seconds: 1)));
            }),
          );
        });

      case BkashTimeFilter.year:
        return List.generate(4, (i) {
          final startMonth = i * 3 + 1;
          final endMonth = startMonth + 2;
          return _sumBucket(
            label: 'Q${i + 1}',
            items: all.where((tx) {
              final d = tx.date;
              return d.year == now.year &&
                  d.month >= startMonth &&
                  d.month <= endMonth;
            }),
          );
        });

      case BkashTimeFilter.oneYear:
        return List.generate(6, (i) {
          final startDaysAgo = (5 - i) * 60 + 65;
          final endDaysAgo = (5 - i) * 60;
          final start = now.subtract(Duration(days: startDaysAgo));
          final end = now.subtract(Duration(days: endDaysAgo));
          return _sumBucket(
            label: '${(5 - i) * 2 + 2}M',
            items: all.where((tx) {
              final d = tx.date;
              return !d.isBefore(start) && !d.isAfter(end);
            }),
          );
        });

      case BkashTimeFilter.twoYears:
        const labels = ['2Y', '1.5Y', '1Y', '6M'];
        return List.generate(4, (i) {
          final startDaysAgo = (3 - i) * 182 + 184;
          final endDaysAgo = (3 - i) * 182;
          final start = now.subtract(Duration(days: startDaysAgo));
          final end = now.subtract(Duration(days: endDaysAgo));
          return _sumBucket(
            label: labels[i],
            items: all.where((tx) {
              final d = tx.date;
              return !d.isBefore(start) && !d.isAfter(end);
            }),
          );
        });
    }
  }

  double chartMaxY(List<BkashChartPoint> points, BkashTxType type) {
    double maxY = 0;
    for (final p in points) {
      final v = p.amountFor(type);
      if (v > maxY) maxY = v;
    }
    return maxY <= 0 ? 5000.0 : maxY * 1.25;
  }

  List<FlSpot> chartSpots(List<BkashChartPoint> points, BkashTxType type) {
    return List.generate(
      points.length,
      (i) => FlSpot(i.toDouble(), points[i].amountFor(type)),
    );
  }

  BkashChartPoint _sumBucket({
    required String label,
    required Iterable<BkashTransaction> items,
  }) {
    double inSum = 0;
    double outSum = 0;
    double recSum = 0;
    for (final tx in items) {
      switch (tx.type) {
        case BkashTxType.cashIn:
          inSum += tx.amount;
        case BkashTxType.cashOut:
          outSum += tx.amount;
        case BkashTxType.received:
          recSum += tx.amount;
      }
    }
    return BkashChartPoint(
      label: label,
      cashIn: inSum,
      cashOut: outSum,
      received: recSum,
    );
  }

  String formatMoney(double value) {
    final fixed = value.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]}';
  }

  String formatCompactMoney(double value) {
    if (value >= 1000) {
      final k = value / 1000;
      return '${k.toStringAsFixed(k >= 10 ? 0 : 1)}k';
    }
    return value.toStringAsFixed(0);
  }

  String formatDateTime(DateTime date) {
    final hh = date.hour.toString().padLeft(2, '0');
    final mm = date.minute.toString().padLeft(2, '0');
    return '${date.day}/${date.month}/${date.year}  $hh:$mm';
  }
}
