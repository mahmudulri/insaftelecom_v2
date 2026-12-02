import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/dashboard_controller.dart';
import '../global_controller/languages_controller.dart';
import '../widgets/support_contacts_sheet.dart';

class AccountDeactivatedScreen extends StatelessWidget {
  const AccountDeactivatedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Navigator(
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const _AccountDeactivatedContent(),
        );
      },
    );
  }
}

class _AccountDeactivatedContent extends StatefulWidget {
  const _AccountDeactivatedContent();

  @override
  State<_AccountDeactivatedContent> createState() =>
      _AccountDeactivatedContentState();
}

class _AccountDeactivatedContentState
    extends State<_AccountDeactivatedContent> {
  final DashboardController dashboardController =
      Get.find<DashboardController>();

  final LanguagesController languagesController =
      Get.find<LanguagesController>();

  String errorMessage = '';

  static const Color primaryColor = Color(0xFFFF6A60);
  static const Color textColor = Color(0xFF25354A);
  static const Color borderColor = Color(0xFFE4EAF2);
  static const Color messageBackground = Color(0xFFFFF5F4);

  /// ============================================================
  /// OPEN SUPPORT CONTACTS SHEET
  /// ============================================================

  void _openSupport(String languageCode) {
    if (dashboardController.isLoggingOut.value) return;

    SupportContactsSheet.show(context, languageCode: languageCode);
  }

  /// ============================================================
  /// LOGOUT DEACTIVATED ACCOUNT
  /// ============================================================

  Future<void> _logout() async {
    if (dashboardController.isLoggingOut.value) return;

    setState(() {
      errorMessage = '';
    });

    try {
      await dashboardController.logoutDeactivatedAccount();
    } catch (error) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'LOGOUT_FAILED';
      });

      debugPrint("Logout failed: $error");
    }
  }

  /// ============================================================
  /// SCREEN UI
  /// ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight > 48
                      ? constraints.maxHeight - 48
                      : 0,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Obx(() {
                      final languageCode =
                          languagesController.selectedlan.value;

                      final bool isLoggingOut =
                          dashboardController.isLoggingOut.value;

                      final String apiMessage =
                          dashboardController.deactivateMessage.value;

                      final String message = apiMessage.trim().isNotEmpty
                          ? apiMessage
                          : languagesController.tr(
                              "ACCOUNT_DEACTIVATED_MESSAGE",
                            );

                      final bool isRtl = RegExp(
                        r'[\u0600-\u06FF]',
                      ).hasMatch(message);

                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          /// ====================================
                          /// APP NAME
                          /// ====================================

                          const Text(
                            "InsafTelecom",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 25,
                              fontWeight: FontWeight.w800,
                            ),
                          ),

                          const SizedBox(height: 35),

                          /// ====================================
                          /// ACCOUNT DEACTIVATED ICON
                          /// ====================================
                          Container(
                            height: 125,
                            width: 125,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFEEEE),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFFFFD9D6),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.gpp_bad_outlined,
                              color: primaryColor,
                              size: 65,
                            ),
                          ),

                          const SizedBox(height: 28),

                          /// ====================================
                          /// ACCOUNT DEACTIVATED TITLE
                          /// ====================================
                          Text(
                            languagesController.tr("ACCOUNT_DEACTIVATED"),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: textColor,
                              fontSize: 27,
                              fontWeight: FontWeight.w800,
                              height: 1.3,
                            ),
                          ),

                          const SizedBox(height: 10),

                          /// ====================================
                          /// ACCOUNT RESTRICTION SUBTITLE
                          /// ====================================
                          Text(
                            languagesController.tr("ACCOUNT_ACCESS_RESTRICTED"),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),

                          const SizedBox(height: 26),

                          /// ====================================
                          /// ORIGINAL API MESSAGE
                          /// ====================================
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: messageBackground,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFFFFD9D6),
                              ),
                            ),
                            child: Column(
                              children: [
                                const Icon(
                                  Icons.info_outline_rounded,
                                  color: primaryColor,
                                  size: 27,
                                ),

                                const SizedBox(height: 12),

                                Text(
                                  message,
                                  textAlign: TextAlign.center,
                                  textDirection: isRtl
                                      ? TextDirection.rtl
                                      : TextDirection.ltr,
                                  style: const TextStyle(
                                    color: textColor,
                                    fontSize: 16,
                                    height: 1.9,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 30),

                          /// ====================================
                          /// CONTACT SUPPORT BUTTON
                          /// ====================================
                          _buildSupportButton(
                            isLoggingOut: isLoggingOut,
                            languageCode: languageCode,
                          ),

                          const SizedBox(height: 14),

                          /// ====================================
                          /// LOGOUT BUTTON
                          /// ====================================
                          _buildLogoutButton(isLoggingOut: isLoggingOut),

                          /// ====================================
                          /// ERROR MESSAGE
                          /// ====================================
                          if (errorMessage.isNotEmpty) ...[
                            const SizedBox(height: 16),

                            Text(
                              languagesController.tr(errorMessage),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: primaryColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],

                          const SizedBox(height: 32),

                          /// ====================================
                          /// FOOTER
                          /// ====================================
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.headset_mic_outlined,
                                color: Colors.grey,
                                size: 17,
                              ),

                              const SizedBox(width: 6),

                              Flexible(
                                child: Text(
                                  languagesController.tr("CUSTOMER_SUPPORT"),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    }),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// ============================================================
  /// SUPPORT BUTTON
  /// SAME DESIGN AS SIGN IN SCREEN
  /// ============================================================

  Widget _buildSupportButton({
    required bool isLoggingOut,
    required String languageCode,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: isLoggingOut ? null : () => _openSupport(languageCode),
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          backgroundColor: Colors.white,
          side: const BorderSide(color: borderColor, width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.support_agent_rounded,
              size: 25,
              color: primaryColor,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                languagesController.tr("CONTACT_SUPPORT"),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF31445D),
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            const SizedBox(width: 8),

            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  /// ============================================================
  /// LOGOUT BUTTON
  /// ============================================================

  Widget _buildLogoutButton({required bool isLoggingOut}) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: isLoggingOut ? null : _logout,
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryColor,
          backgroundColor: const Color(0xFFFFF5F4),
          side: const BorderSide(color: primaryColor, width: 1.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
        ),
        child: isLoggingOut
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: primaryColor,
                      strokeWidth: 2,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Flexible(
                    child: Text(
                      languagesController.tr("PLEASE_WAIT"),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.logout_rounded, size: 22),

                  const SizedBox(width: 10),

                  Flexible(
                    child: Text(
                      languagesController.tr("LOGOUT"),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
