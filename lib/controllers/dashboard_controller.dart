import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:insaftelecom/services/dashboard_service.dart';

import '../global_controller/balance_controller.dart';
import '../models/dashboard_data_model.dart';
import '../routes/routes.dart';

class DashboardController extends GetxController {
  final box = GetStorage();

  /// ============================================================
  /// OBSERVABLE VARIABLES
  /// ============================================================

  final isLoading = false.obs;

  final isAccountDeactivated = false.obs;

  final isLoggingOut = false.obs;

  final deactiveStatus = ''.obs;

  final deactivateMessage = ''.obs;

  var alldashboardData = DashboardDataModel().obs;

  Future<void>? _dashboardRequest;

  /// ============================================================
  /// WHATSAPP SUPPORT NUMBER
  /// ============================================================

  static const String supportWhatsappNumber = '93777005805';

  /// ============================================================
  /// BALANCE CONTROLLER
  /// ============================================================

  UserBalanceController userBalanceController = Get.put(
    UserBalanceController(),
  );

  /// ============================================================
  /// INITIALIZATION
  /// ============================================================

  @override
  void onInit() {
    super.onInit();

    final String token = box.read("userToken")?.toString() ?? '';

    if (token.isNotEmpty) {
      fetchDashboardData();
    }
  }

  /// ============================================================
  /// HOME TAB OPENED
  /// ============================================================

  void onhomeTabOpened() {
    if (isAccountDeactivated.value) return;

    fetchDashboardData();
  }

  /// ============================================================
  /// ACCOUNT STATUS
  /// ============================================================

  void setDeactivated(String status, String message) {
    final bool deactivated = status.trim().toLowerCase() == "deactivated";

    deactiveStatus.value = status;

    deactivateMessage.value = message;

    isAccountDeactivated.value = deactivated;

    if (deactivated) {
      FocusManager.instance.primaryFocus?.unfocus();

      debugPrint("========== APP BLOCKED ==========");
      debugPrint("STATUS: $status");
      debugPrint("MESSAGE: $message");
      debugPrint("=================================");
    }
  }

  /// ============================================================
  /// FETCH DASHBOARD
  /// ============================================================

  Future<void> fetchDashboardData() {
    if (isAccountDeactivated.value || isLoggingOut.value || isClosed) {
      return Future.value();
    }

    /// Return existing request instead of sending duplicates.

    final existingRequest = _dashboardRequest;

    if (existingRequest != null) {
      return existingRequest;
    }

    final request = _fetchDashboardInternal();

    _dashboardRequest = request;

    return request.whenComplete(() {
      if (identical(_dashboardRequest, request)) {
        _dashboardRequest = null;
      }
    });
  }

  Future<void> _fetchDashboardInternal() async {
    final String token = box.read("userToken")?.toString() ?? '';

    if (token.isEmpty) {
      debugPrint("Dashboard API skipped: User token is empty");
      return;
    }

    try {
      isLoading.value = true;

      final DashboardDataModel response = await DashboardApi().fetchDashboard();

      /// Ignore an old session response.

      if (box.read("userToken")?.toString() != token ||
          isLoggingOut.value ||
          isClosed) {
        return;
      }

      /// Never unlock an already blocked account
      /// because of a delayed successful response.

      if (isAccountDeactivated.value) return;

      alldashboardData.value = response;

      setDeactivated('', '');

      debugPrint("Dashboard data fetched successfully");
    }
    /// ========================================================
    /// ACCOUNT DEACTIVATED
    /// ========================================================
    on AccountDeactivatedException catch (error) {
      if (box.read("userToken")?.toString() != token ||
          isLoggingOut.value ||
          isClosed) {
        return;
      }

      alldashboardData.value = DashboardDataModel(
        success: false,
        message: error.message,
        data: null,
      );

      /// THIS WILL BLOCK THE ENTIRE APP UI

      setDeactivated(error.status, error.message);
    }
    /// ========================================================
    /// GENERAL ERROR
    /// ========================================================
    on TimeoutException catch (error, stackTrace) {
      debugPrint("Dashboard API Error: $error");
      debugPrintStack(stackTrace: stackTrace);
      // Leave previous dashboard data in place; UI can retry from home tab.
    } catch (error, stackTrace) {
      debugPrint("Dashboard API Error: $error");
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (!isClosed) {
        isLoading.value = false;
      }
    }
  }

  /// ============================================================
  /// CONTACT WHATSAPP
  /// ============================================================

  Future<bool> contactWhatsapp() async {
    final String message =
        'Hello InsafTelecom Support,\n'
        'My account has been deactivated.\n'
        'Please help me reactivate my account.';

    final Uri whatsappUrl = Uri.https('wa.me', '/$supportWhatsappNumber', {
      'text': message,
    });

    try {
      return await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    } catch (error) {
      debugPrint("Unable to open WhatsApp: $error");

      return false;
    }
  }

  /// ============================================================
  /// LOGOUT DEACTIVATED ACCOUNT
  /// ============================================================

  Future<void> logoutDeactivatedAccount() async {
    if (isLoggingOut.value) return;

    isLoggingOut.value = true;

    try {
      /// Remove authentication data.

      await box.remove("userToken");
      await box.remove("userId");
      await box.remove("userName");
      await box.remove("userPhone");
      await box.remove("userStatus");

      /// Remove currency information.

      await box.remove("currency_code");
      await box.remove("currency_symbol");
      await box.remove("currencyName");
      await box.remove("currencypreferenceID");
      await box.remove("resellerrate");

      /// Remove country information.

      await box.remove("countryID");

      /// Reset dashboard data.

      alldashboardData.value = DashboardDataModel();

      isLoading.value = false;

      _dashboardRequest = null;

      /// Keep the app blocked until navigation starts.

      final navigator = Get.key.currentState;

      if (navigator == null || !navigator.mounted) {
        throw StateError("Navigator is not ready");
      }

      /// Remove all previous routes.

      Get.offAllNamed(splash);

      /// Wait for navigation to rebuild.

      WidgetsBinding.instance.ensureVisualUpdate();

      await WidgetsBinding.instance.endOfFrame;

      /// Reset blocked account status.

      setDeactivated('', '');

      debugPrint("Deactivated account logged out successfully");
    } catch (error, stackTrace) {
      debugPrint("Logout Error: $error");

      debugPrintStack(stackTrace: stackTrace);

      rethrow;
    } finally {
      isLoggingOut.value = false;
    }
  }
}
