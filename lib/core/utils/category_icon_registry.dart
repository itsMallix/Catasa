import 'package:flutter_catasa/core/utils/app_symbols.dart';
import 'package:flutter_catasa/core/widgets/expressive_shapes.dart';
import 'package:material_ui/material_ui.dart';

/// Maps semantic string keys to Google Material Symbols Rounded + varied Expressive Shapes.
class CategoryIconRegistry {
  CategoryIconRegistry._();

  static IconData iconFor(String key) {
    switch (key) {
      case 'food':
        return AppSymbols.restaurant;
      case 'coffee':
        return AppSymbols.localCafe;
      case 'transport':
        return AppSymbols.directionsBus;
      case 'shopping':
        return AppSymbols.shoppingBag;
      case 'bills':
        return AppSymbols.receiptLong;
      case 'fun':
        return AppSymbols.sportsEsports;
      case 'health':
        return AppSymbols.healing;
      case 'edu':
        return AppSymbols.menuBook;
      case 'salary':
        return AppSymbols.payments;
      case 'freelance':
        return AppSymbols.laptopMac;
      case 'bonus':
        return AppSymbols.cardGiftcard;
      case 'invest':
        return AppSymbols.trendingUp;
      case 'transfer':
        return AppSymbols.swapHoriz;
      case 'cash':
        return AppSymbols.accountBalanceWallet;
      case 'bank':
        return AppSymbols.accountBalance;
      case 'ewallet':
        return AppSymbols.smartphone;
      case 'savings':
        return AppSymbols.savings;
      default:
        return AppSymbols.category;
    }
  }

  /// Assigns a distinct Material 3 Expressive shape per category/wallet key
  /// so lists and tiles feel lively, varied, and unmistakably Pixel-expressive.
  static ExpressiveShape shapeFor(String key) {
    switch (key) {
      case 'food':
        return ExpressiveShape.cookie;
      case 'coffee':
        return ExpressiveShape.arch;
      case 'transport':
        return ExpressiveShape.diamond;
      case 'shopping':
        return ExpressiveShape.clover;
      case 'bills':
        return ExpressiveShape.hexagon;
      case 'fun':
        return ExpressiveShape.sunburst;
      case 'health':
        return ExpressiveShape.flower;
      case 'edu':
        return ExpressiveShape.pentagon;
      case 'salary':
        return ExpressiveShape.sunburst;
      case 'freelance':
        return ExpressiveShape.diamond;
      case 'bonus':
        return ExpressiveShape.cookie;
      case 'invest':
        return ExpressiveShape.clover;
      case 'transfer':
        return ExpressiveShape.hexagon;
      case 'cash':
        return ExpressiveShape.diamond;
      case 'bank':
        return ExpressiveShape.arch;
      case 'ewallet':
        return ExpressiveShape.cookie;
      case 'savings':
        return ExpressiveShape.clover;
      default:
        return ExpressiveShape.squircle;
    }
  }
}
