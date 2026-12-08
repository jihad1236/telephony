import 'package:flutter/material.dart';
import '../../controllers/bkash_controller.dart';
import '../../models/bkash_transaction.dart';
import '../../theme/bkash_palette.dart';

class BkashTransactionList extends StatelessWidget {
  final BkashController controller;
  final List<BkashTransaction> transactions;
  final BkashTxType type;

  const BkashTransactionList({
    super.key,
    required this.controller,
    required this.transactions,
    required this.type,
  });

  @override
  Widget build(BuildContext context) {
    final accent = BkashPalette.accentFor(type);

    if (transactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.receipt_long_outlined,
                size: 52,
                color: accent.withValues(alpha: 0.45),
              ),
              const SizedBox(height: 12),
              Text(
                controller.emptyLabelFor(type),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: BkashPalette.textSecondary,
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final partyLabel = controller.partyLabelFor(type);

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
      itemCount: transactions.length,
      itemBuilder: (context, index) => BkashTransactionCard(
        transaction: transactions[index],
        accentColor: accent,
        partyLabel: partyLabel,
        formattedDate: controller.formatDateTime(transactions[index].date),
      ),
    );
  }
}

class BkashTransactionCard extends StatelessWidget {
  final BkashTransaction transaction;
  final Color accentColor;
  final String partyLabel;
  final String formattedDate;

  const BkashTransactionCard({
    super.key,
    required this.transaction,
    required this.accentColor,
    required this.partyLabel,
    required this.formattedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: BkashPalette.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: BkashPalette.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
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
                'Tk ${transaction.amountFormatted}',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  color: accentColor,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: BkashPalette.surfaceBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  formattedDate,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: BkashPalette.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (transaction.party.isNotEmpty)
            BkashInfoRow(label: partyLabel, value: transaction.party),
          if (transaction.balance.isNotEmpty)
            BkashInfoRow(label: 'Balance', value: 'Tk ${transaction.balance}'),
          if (transaction.trxId.isNotEmpty)
            BkashInfoRow(label: 'TrxID', value: transaction.trxId),
        ],
      ),
    );
  }
}

class BkashInfoRow extends StatelessWidget {
  final String label;
  final String value;

  const BkashInfoRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                color: BkashPalette.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: BkashPalette.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
