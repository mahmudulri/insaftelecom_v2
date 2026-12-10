import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../controllers/wallets_controller.dart';
import '../models/wallets_model.dart';

/// Resolves display amounts/currencies for multi-wallet API payloads.
class MoneyCurrency {
  MoneyCurrency._();

  static String activeWalletCurrencyCode({String? fallback}) {
    try {
      if (Get.isRegistered<WalletsController>()) {
        final wallets = Get.find<WalletsController>();
        final selected = wallets.selectedWallet;
        final code = selected?.currency?.code;
        if (code != null && code.isNotEmpty) return code;

        final active = wallets.allwallets.value.data?.activeWallet;
        final activeCode = active?.currencyCode ?? active?.currency?.code;
        if (activeCode != null && activeCode.isNotEmpty) return activeCode;
      }
    } catch (_) {}

    final stored = GetStorage().read('currency_code')?.toString();
    if (stored != null && stored.isNotEmpty) return stored;
    return fallback ?? '';
  }

  static String? _nonEmpty(dynamic value) {
    if (value == null) return null;
    final text = value.toString().trim();
    return text.isEmpty ? null : text;
  }

  /// Buy amount for an order/history row (snapshot-first).
  static String? orderBuyAmount({
    String? paidPrice,
    String? discountedPrice,
    String? walletDeductedAmount,
    String? chargedAmount,
    String? bundleBuyingPrice,
  }) {
    return _nonEmpty(paidPrice) ??
        _nonEmpty(discountedPrice) ??
        _nonEmpty(walletDeductedAmount) ??
        _nonEmpty(chargedAmount) ??
        _nonEmpty(bundleBuyingPrice);
  }

  static String? orderBuyCurrency({
    String? priceCurrencyCode,
    String? chargedCurrencyCode,
    String? bundleCurrencyCode,
  }) {
    return _nonEmpty(priceCurrencyCode) ??
        _nonEmpty(chargedCurrencyCode) ??
        _nonEmpty(bundleCurrencyCode);
  }

  static String? orderSellAmount({
    String? listSellingPrice,
    String? bundleSellingPrice,
  }) {
    return _nonEmpty(listSellingPrice) ?? _nonEmpty(bundleSellingPrice);
  }

  static String? orderSellCurrency({
    String? listSellingCurrencyCode,
    String? priceCurrencyCode,
    String? chargedCurrencyCode,
    String? bundleCurrencyCode,
  }) {
    return _nonEmpty(listSellingCurrencyCode) ??
        _nonEmpty(priceCurrencyCode) ??
        _nonEmpty(chargedCurrencyCode) ??
        _nonEmpty(bundleCurrencyCode);
  }

  /// Convenience for order-like objects that expose the multi-wallet fields.
  static String? buyAmountOf(dynamic order) {
    if (order == null) return null;
    try {
      return orderBuyAmount(
        paidPrice: order.paidPrice?.toString(),
        discountedPrice: order.discountedPrice?.toString(),
        walletDeductedAmount: order.walletDeductedAmount?.toString(),
        chargedAmount: order.chargedAmount?.toString(),
        bundleBuyingPrice: order.bundle?.buyingPrice?.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  static String? buyCurrencyOf(dynamic order) {
    if (order == null) return null;
    try {
      return orderBuyCurrency(
        priceCurrencyCode: order.priceCurrencyCode?.toString(),
        chargedCurrencyCode: order.chargedCurrency?.code?.toString(),
        bundleCurrencyCode: order.bundle?.currency?.code?.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  static String? sellAmountOf(dynamic order) {
    if (order == null) return null;
    try {
      return orderSellAmount(
        listSellingPrice: order.listSellingPrice?.toString(),
        bundleSellingPrice: order.bundle?.sellingPrice?.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  static String? sellCurrencyOf(dynamic order) {
    if (order == null) return null;
    try {
      return orderSellCurrency(
        listSellingCurrencyCode: order.listSellingCurrencyCode?.toString(),
        priceCurrencyCode: order.priceCurrencyCode?.toString(),
        chargedCurrencyCode: order.chargedCurrency?.code?.toString(),
        bundleCurrencyCode: order.bundle?.currency?.code?.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  static String currencyCodeFromWallet(Wallet? wallet, {String? fallback}) {
    final code = wallet?.currency?.code;
    if (code != null && code.isNotEmpty) return code;
    return fallback ?? activeWalletCurrencyCode();
  }
}
