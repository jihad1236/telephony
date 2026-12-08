import 'package:flutter/material.dart';
import '../models/bkash_transaction.dart';

class BkashPalette {
  BkashPalette._();

  static const Color brandPink = Color(0xFFE2136E);
  static const Color brandDeep = Color(0xFF9E0B4B);
  static const Color surfaceBg = Color(0xFFF5F6FA);
  static const Color cardBg = Colors.white;
  static const Color cashInGreen = Color(0xFF10B981);
  static const Color receivedBlue = Color(0xFF2563EB);
  static const Color textPrimary = Color(0xFF111827);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color borderLight = Color(0xFFE5E7EB);

  static Color accentFor(BkashTxType type) {
    switch (type) {
      case BkashTxType.cashIn:
        return cashInGreen;
      case BkashTxType.cashOut:
        return brandPink;
      case BkashTxType.received:
        return receivedBlue;
    }
  }
}
