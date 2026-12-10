import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:insaftelecom/controllers/dashboard_controller.dart';
import 'package:insaftelecom/global_controller/languages_controller.dart';

import 'routes/routes.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const _background = Color(0xFFF4F9FD);
  static const _primary = Color(0xFF0055F5);
  static const _navy = Color(0xFF003072);
  static const _heading = Color(0xFF000021);
  static const _mutedText = Color(0xFF4B5C7A);
  static const _softBlue = Color(0xFFE9F3FF);

  final dashboardController = Get.find<DashboardController>();
  final box = GetStorage();
  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  late final AnimationController _introController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  late final Animation<Offset> _slideAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _introController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _fadeAnimation = _introController.drive(
      CurveTween(curve: const Interval(0.0, 0.75, curve: Curves.easeOut)),
    );
    _scaleAnimation = Tween<double>(
      begin: 0.92,
      end: 1.0,
    ).animate(_introController.drive(CurveTween(curve: Curves.easeOutCubic)));
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.035),
      end: Offset.zero,
    ).animate(_introController.drive(CurveTween(curve: Curves.easeOutCubic)));

    _introController.forward();

    // Keep the original two-second startup delay.
    _navigationTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) checkData();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) {
      _introController.value = 1.0;
    }
  }

  Future<void> checkData() async {
    if (!mounted) return;

    /// Default English if no language is saved
    final String languageShortName = box.read("language") ?? "En";

    final matchedLang = languagesController.alllanguagedata.firstWhere(
      (lang) => lang["name"] == languageShortName,
      orElse: () => {
        "name": "En",
        "fullname": "English",
        "isoCode": "en",
        "region": "US",
        "direction": "ltr",
      },
    );

    final String isoCode = matchedLang["isoCode"] ?? "en";
    final String region = matchedLang["region"] ?? "US";
    final String direction = matchedLang["direction"] ?? "ltr";

    /// Save only if not already stored
    if (box.read("language") == null) {
      await box.write("language", languageShortName);
    }

    if (box.read("language_iso") == null) {
      await box.write("language_iso", isoCode);
    }

    if (box.read("language_region") == null) {
      await box.write("language_region", region);
    }

    if (box.read("direction") == null) {
      await box.write("direction", direction);
    }

    /// Apply saved language
    languagesController.changeLanguage(languageShortName);

    final Locale locale = Locale(isoCode, region);

    if (!mounted) return;

    await EasyLocalization.of(context)!.setLocale(locale);

    if (!mounted) return;

    print("🌐 Selected Language: ${box.read("language")}");
    print("🌐 API Language: ${box.read("language_iso")}");
    print("🌐 Language Region: ${box.read("language_region")}");
    print("🌐 Direction: ${box.read("direction")}");

    /// Check authentication
    if (box.read("userToken") == null) {
      Get.offAllNamed(onboardingscreen);
    } else {
      Get.offAllNamed(basescreen);
      dashboardController.fetchDashboardData();
    }
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _introController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
        systemNavigationBarColor: _background,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: _background,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final compact = constraints.maxHeight < 500;
            final logoSize = (constraints.maxWidth * 0.52)
                .clamp(150.0, compact ? 170.0 : 210.0)
                .toDouble();

            return Stack(
              fit: StackFit.expand,
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [_background, Colors.white, _softBlue],
                      stops: [0.0, 0.55, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: -150,
                  right: -140,
                  child: _backgroundCircle(
                    size: 360,
                    color: _primary.withOpacity(0.045),
                  ),
                ),
                Positioned(
                  bottom: -180,
                  left: -170,
                  child: _backgroundCircle(
                    size: 400,
                    color: _navy.withOpacity(0.035),
                  ),
                ),
                Positioned(
                  top: constraints.maxHeight * 0.18,
                  left: 24,
                  child: ExcludeSemantics(
                    child: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _primary.withOpacity(0.07),
                          width: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
                SafeArea(
                  child: Column(
                    children: [
                      Expanded(
                        child: Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 28,
                              vertical: 24,
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 380),
                              child: FadeTransition(
                                opacity: _fadeAnimation,
                                child: SlideTransition(
                                  position: _slideAnimation,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ScaleTransition(
                                        scale: _scaleAnimation,
                                        child: _buildLogo(logoSize),
                                      ),
                                      SizedBox(height: compact ? 16 : 25),
                                      const FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          "انصاف تیلیکام",
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: _heading,
                                            fontSize: 32,
                                            fontWeight: FontWeight.w800,
                                            height: 1.45,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(height: 7),
                                      const Text(
                                        "INSAF TELECOM",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: _mutedText,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          letterSpacing: 3,
                                          height: 1.4,
                                        ),
                                      ),
                                      const SizedBox(height: 21),
                                      Container(
                                        width: 30,
                                        height: 3,
                                        decoration: BoxDecoration(
                                          color: _primary.withOpacity(0.75),
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          24,
                          12,
                          24,
                          compact ? 18 : 34,
                        ),
                        child: SizedBox(
                          width: 90,
                          height: 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: reduceMotion
                                ? const ColoredBox(color: _softBlue)
                                : const LinearProgressIndicator(
                                    color: _primary,
                                    backgroundColor: _softBlue,
                                    minHeight: 4,
                                    semanticsLabel: 'Loading',
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogo(double size) {
    final tileSize = size * 0.68;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: _primary.withOpacity(0.018),
              border: Border.all(color: _primary.withOpacity(0.06)),
            ),
          ),
          Container(
            width: size * 0.84,
            height: size * 0.84,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.7),
              border: Border.all(color: _primary.withOpacity(0.035)),
            ),
          ),
          Container(
            width: tileSize,
            height: tileSize,
            padding: EdgeInsets.all(tileSize * 0.12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: _primary.withOpacity(0.08)),
              boxShadow: [
                BoxShadow(
                  color: _navy.withOpacity(0.09),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
                BoxShadow(
                  color: _primary.withOpacity(0.025),
                  blurRadius: 48,
                  spreadRadius: 6,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                "assets/icons/logo.png",
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
              ),
            ),
          ),
          Positioned(
            top: size * 0.12,
            right: size * 0.09,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: _primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 3),
              ),
            ),
          ),
          Positioned(
            bottom: size * 0.09,
            left: size * 0.17,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _primary.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _backgroundCircle({required double size, required Color color}) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
