import 'package:telephony/telephony.dart';

enum BkashTimeFilter {
  weekly('Weekly'),
  monthly('Monthly'),
  year('Year'),
  oneYear('1Y'),
  twoYears('2Y');

  final String label;
  const BkashTimeFilter(this.label);

  bool matches(DateTime date, DateTime now) {
    switch (this) {
      case BkashTimeFilter.weekly:
        return !date.isBefore(now.subtract(const Duration(days: 7)));
      case BkashTimeFilter.monthly:
        return !date.isBefore(now.subtract(const Duration(days: 30)));
      case BkashTimeFilter.year:
        return date.year == now.year;
      case BkashTimeFilter.oneYear:
        return !date.isBefore(now.subtract(const Duration(days: 365)));
      case BkashTimeFilter.twoYears:
        return !date.isBefore(now.subtract(const Duration(days: 365 * 2)));
    }
  }
}

enum BkashTxType { cashIn, cashOut, received }

class BkashTransaction {
  final SmsMessage raw;
  final BkashTxType type;
  final double amount;
  final String amountFormatted;
  final String party;
  final String trxId;
  final String balance;
  final DateTime date;

  const BkashTransaction({
    required this.raw,
    required this.type,
    required this.amount,
    required this.amountFormatted,
    required this.party,
    required this.trxId,
    required this.balance,
    required this.date,
  });

  static BkashTransaction? tryParse(SmsMessage msg, BkashTxType type) {
    final body = msg.body ?? '';
    String amountStr = '';
    String party = '';

    switch (type) {
      case BkashTxType.cashIn:
        amountStr =
            RegExp(r'Cash In Tk ([\d,]+\.?\d*)').firstMatch(body)?.group(1) ??
                '';
        party = RegExp(r'from (\S+)').firstMatch(body)?.group(1) ?? '';
      case BkashTxType.cashOut:
        amountStr = RegExp(r'^Cash Out Tk ([\d,]+\.?\d*)')
                .firstMatch(body)
                ?.group(1) ??
            '';
        party = RegExp(r'(?:at|from|to) ([A-Za-z0-9 ]+?)(?:\.|,|\sTrxID)')
                .firstMatch(body)
                ?.group(1)
                ?.trim() ??
            '';
      case BkashTxType.received:
        amountStr =
            RegExp(r'received Tk ([\d,]+\.?\d*)').firstMatch(body)?.group(1) ??
                '';
        party = RegExp(r'from (\S+)').firstMatch(body)?.group(1) ?? '';
    }

    final trxId = RegExp(r'TrxID (\S+)').firstMatch(body)?.group(1) ?? '';
    final balance =
        RegExp(r'Balance Tk ([\d,]+\.?\d*)').firstMatch(body)?.group(1) ?? '';
    final parsedAmount = double.tryParse(amountStr.replaceAll(',', '')) ?? 0.0;
    final date = msg.date != null
        ? DateTime.fromMillisecondsSinceEpoch(msg.date!).toLocal()
        : DateTime.now();

    return BkashTransaction(
      raw: msg,
      type: type,
      amount: parsedAmount,
      amountFormatted: amountStr.isEmpty ? '0.00' : amountStr,
      party: party,
      trxId: trxId,
      balance: balance,
      date: date,
    );
  }
}

class BkashChartPoint {
  final String label;
  final double cashIn;
  final double cashOut;
  final double received;

  const BkashChartPoint({
    required this.label,
    required this.cashIn,
    required this.cashOut,
    required this.received,
  });

  double amountFor(BkashTxType type) {
    switch (type) {
      case BkashTxType.cashIn:
        return cashIn;
      case BkashTxType.cashOut:
        return cashOut;
      case BkashTxType.received:
        return received;
    }
  }
}
