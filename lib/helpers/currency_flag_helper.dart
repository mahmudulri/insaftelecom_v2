import 'package:flutter/material.dart';

/// Mirrors reseller-site `resolveCurrencyFlag` (manshorpay-multiwallet).
const Map<String, String> kCurrencyFlagByCode = {
  'AFN': 'https://flagcdn.com/w80/af.png',
  'USD': 'https://flagcdn.com/w80/us.png',
  'EUR': 'https://flagcdn.com/w80/eu.png',
  'GBP': 'https://flagcdn.com/w80/gb.png',
  'PKR': 'https://flagcdn.com/w80/pk.png',
  'IRR': 'https://flagcdn.com/w80/ir.png',
  'TMN': 'https://flagcdn.com/w80/ir.png',
  'IRT': 'https://flagcdn.com/w80/ir.png',
  'INR': 'https://flagcdn.com/w80/in.png',
  'TRY': 'https://flagcdn.com/w80/tr.png',
  'LIR': 'https://flagcdn.com/w80/tr.png',
  'TL': 'https://flagcdn.com/w80/tr.png',
  'AED': 'https://flagcdn.com/w80/ae.png',
  'SAR': 'https://flagcdn.com/w80/sa.png',
  'CNY': 'https://flagcdn.com/w80/cn.png',
  'BDT': 'https://flagcdn.com/w80/bd.png',
};

String resolveCurrencyFlag({
  String? code,
  String? flagImageUrl,
  String? countryFlagImageUrl,
}) {
  final direct = (flagImageUrl ?? '').trim();
  if (direct.isNotEmpty) return direct;

  final country = (countryFlagImageUrl ?? '').trim();
  if (country.isNotEmpty) return country;

  final normalized = (code ?? '').trim().toUpperCase();
  if (normalized.isEmpty) return '';
  return kCurrencyFlagByCode[normalized] ?? '';
}

String resolveCurrencyFlagFromDynamic(dynamic currency) {
  if (currency == null) return '';

  if (currency is Map) {
    return resolveCurrencyFlag(
      code: currency['code']?.toString(),
      flagImageUrl: currency['flag_image_url']?.toString() ??
          currency['flagImageUrl']?.toString(),
      countryFlagImageUrl: currency['country'] is Map
          ? currency['country']['country_flag_image_url']?.toString()
          : currency['country_flag_image_url']?.toString(),
    );
  }

  try {
    final code = currency.code?.toString();
    String? flagImageUrl;
    String? countryFlagImageUrl;
    try {
      flagImageUrl = currency.flagImageUrl?.toString();
    } catch (_) {}
    try {
      flagImageUrl ??= currency.flag_image_url?.toString();
    } catch (_) {}
    try {
      final country = currency.country;
      countryFlagImageUrl = country?.countryFlagImageUrl?.toString() ??
          country?.country_flag_image_url?.toString();
    } catch (_) {}
    try {
      countryFlagImageUrl ??= currency.countryFlagImageUrl?.toString();
    } catch (_) {}
    return resolveCurrencyFlag(
      code: code,
      flagImageUrl: flagImageUrl,
      countryFlagImageUrl: countryFlagImageUrl,
    );
  } catch (_) {
    return '';
  }
}

/// Compact flag image with code fallback (site-style chip).
class CurrencyFlagImage extends StatelessWidget {
  const CurrencyFlagImage({
    super.key,
    this.code,
    this.flagUrl,
    this.width = 28,
    this.height = 20,
    this.borderRadius = 4,
  });

  final String? code;
  final String? flagUrl;
  final double width;
  final double height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = (flagUrl != null && flagUrl!.trim().isNotEmpty)
        ? flagUrl!.trim()
        : resolveCurrencyFlag(code: code);
    final label = (code ?? '?').trim().toUpperCase();
    final short = label.isEmpty
        ? '?'
        : (label.length <= 3 ? label : label.substring(0, 3));

    Widget fallback() => Container(
          width: width,
          height: height,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFFE8EEF5),
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: Colors.black.withOpacity(0.08)),
          ),
          child: Text(
            short,
            style: TextStyle(
              fontSize: height < 18 ? 8 : 9,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF475467),
            ),
          ),
        );

    if (url.isEmpty) return fallback();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Image.network(
        url,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          return SizedBox(
            width: width,
            height: height,
            child: fallback(),
          );
        },
      ),
    );
  }
}
