import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../global_controller/languages_controller.dart';

class PriceTextView extends StatelessWidget {
  final String? price;
  final TextStyle? textStyle;

  const PriceTextView({super.key, this.price, this.textStyle});

  @override
  Widget build(BuildContext context) {
    final double priceDouble = double.tryParse(price ?? '0') ?? 0;

    return Text(
      NumberFormat.currency(
        locale: 'en_US',
        symbol: '',
        decimalDigits: 2,
      ).format(priceDouble),
      style: textStyle,
    );
  }
}

bool hasBundleDiscount(String? original, String? price) {
  final o = double.tryParse(original?.toString() ?? '');
  final p = double.tryParse(price?.toString() ?? '');
  if (o == null || p == null) return false;
  return o > 0 && (o - p) > 0.0001;
}

String formatMoney(String? value) {
  final parsed = double.tryParse(value?.toString() ?? '') ?? 0;
  return NumberFormat.currency(
    locale: 'en_US',
    symbol: '',
    decimalDigits: 2,
  ).format(parsed);
}

/// Site-parity: strikethrough original buy + live buy + optional تخفیف badge.
class DiscountedPriceText extends StatelessWidget {
  final String? original;
  final String? price;
  final String? currencyCode;
  final TextStyle? priceStyle;
  final TextStyle? currencyStyle;
  final bool showBadge;

  const DiscountedPriceText({
    super.key,
    this.original,
    this.price,
    this.currencyCode,
    this.priceStyle,
    this.currencyStyle,
    this.showBadge = true,
  });

  @override
  Widget build(BuildContext context) {
    final discounted = hasBundleDiscount(original, price);
    String? discountLabel;
    if (Get.isRegistered<LanguagesController>()) {
      discountLabel = Get.find<LanguagesController>().tr("DISCOUNT");
    }
    discountLabel ??= "تخفیف";

    final o = double.tryParse(original?.toString() ?? '') ?? 0;
    final p = double.tryParse(price?.toString() ?? '') ?? 0;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 4,
      children: [
        if (discounted)
          Text(
            formatMoney(original),
            style: (priceStyle ?? const TextStyle()).copyWith(
              decoration: TextDecoration.lineThrough,
              color: Colors.grey,
              fontWeight: FontWeight.w400,
              fontSize: ((priceStyle?.fontSize) ?? 14) - 2,
            ),
          ),
        Text(formatMoney(price), style: priceStyle),
        if (currencyCode != null && currencyCode!.isNotEmpty)
          Text(currencyCode!, style: currencyStyle),
        if (discounted && showBadge)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFD1FAE5),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              "$discountLabel ${formatMoney((o - p).toString())}",
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: Color(0xFF047857),
              ),
            ),
          ),
      ],
    );
  }
}
