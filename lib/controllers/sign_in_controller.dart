import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:insaftelecom/utils/api_endpoints.dart';

import '../global_controller/fcm_device_token_controller.dart';
import '../routes/routes.dart';
import 'dashboard_controller.dart';

final dashboardController = Get.find<DashboardController>();

class SignInController extends GetxController {
  final box = GetStorage();

  final FcmDeviceTokenController fcmDeviceTokenController =
      Get.find<FcmDeviceTokenController>();

  final TextEditingController usernameController = TextEditingController();

  final TextEditingController passwordController = TextEditingController();

  RxBool isLoading = false.obs;
  RxBool loginsuccess = false.obs;

  Future<void> signIn() async {
    if (isLoading.value) return;

    if (usernameController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      _showToast("Please enter your username and password", isSuccess: false);
      return;
    }

    try {
      isLoading.value = true;
      loginsuccess.value = true;

      final headers = {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      final url = Uri.parse(
        ApiEndPoints.baseUrl + ApiEndPoints.otherendpoints.loginIink,
      );

      final body = {
        'username': usernameController.text.trim(),
        'password': passwordController.text,
      };

      debugPrint("Login API URL: $url");

      final http.Response response = await http
          .post(url, body: jsonEncode(body), headers: headers)
          .timeout(const Duration(seconds: 30));

      debugPrint("Login response status: ${response.statusCode}");

      final results = jsonDecode(response.body);

      if (response.statusCode == 200 &&
          results is Map &&
          results["success"] == true) {
        final data = results["data"];
        final userInfo = data["user_info"];
        final currency = userInfo["currency"];
        final reseller = userInfo["reseller"];

        final String token = data["api_token"]?.toString() ?? '';

        if (token.isEmpty) {
          _showToast("Invalid login response", isSuccess: false);
          return;
        }

        /// SAVE USER INFORMATION

        /// SAVE USER INFORMATION

        final String currencyCode =
            userInfo["currency_preference_code"]?.toString() ??
            currency?["code"]?.toString() ??
            '';

        // Prefer preference-aligned symbol/name when API embeds preference currency.
        final String currencySymbol =
            userInfo["currency_preference_symbol"]?.toString() ??
            currency?["symbol"]?.toString() ??
            currencyCode;
        final String currencyName =
            userInfo["currency_preference_name"]?.toString() ??
            currency?["name"]?.toString() ??
            '';

        await box.write("userToken", token);

        await box.write("currency_code", currencyCode);
        await box.write("currency_preference_code", currencyCode);

        await box.write("currency_symbol", currencySymbol);

        await box.write("countryID", reseller?["country_id"]?.toString() ?? '');

        await box.write(
          "currencypreferenceID",
          userInfo["currency_preference_id"]?.toString() ?? '',
        );

        await box.write("currencyName", currencyName);

        await box.write(
          "resellerrate",
          currency?["exchange_rate_per_usd"]?.toString() ?? '0',
        );

        /// VERIFY SAVED DATA

        debugPrint("API Currency Code: $currencyCode");
        debugPrint("Saved Currency Code: ${box.read('currency_code')}");

        /// REGISTER CURRENT FCM TOKEN

        try {
          final bool fcmTokenSaved = await fcmDeviceTokenController
              .sendCurrentTokenToServer();

          debugPrint("FCM device token saved: $fcmTokenSaved");
        } catch (error, stackTrace) {
          debugPrint("Unable to register FCM token: $error");

          debugPrintStack(stackTrace: stackTrace);
        }

        /// SUCCESS MESSAGE

        loginsuccess.value = false;

        /// Replace stack so BaseScreen is not mounted twice
        /// (shared nested Navigator GlobalKey would duplicate).
        Get.offAllNamed(basescreen);

        /// Load dashboard after navigation (BaseScreen also triggers it).
        dashboardController.fetchDashboardData();

        _showToast(
          results["message"]?.toString() ?? "Login successful",
          isSuccess: true,
        );
      } else {
        _showError(results);
      }
    } catch (error, stackTrace) {
      debugPrint("Error during sign in: $error");

      debugPrintStack(stackTrace: stackTrace);

      _showToast("Unable to sign in. Please try again.", isSuccess: false);
    } finally {
      isLoading.value = false;
      loginsuccess.value = false;
    }
  }

  /// HANDLE API ERROR MESSAGE

  void _showError(dynamic results) {
    String errorMessage = "Login failed";

    if (results is Map) {
      errorMessage = results["message"]?.toString() ?? errorMessage;

      final errors = results["errors"];

      if (errors is String && errors.trim().isNotEmpty) {
        errorMessage = errors;
      } else if (errors is Map && errors.isNotEmpty) {
        final firstError = errors.values.first;

        if (firstError is List && firstError.isNotEmpty) {
          errorMessage = firstError.first.toString();
        } else if (firstError is String) {
          errorMessage = firstError;
        }
      } else if (errors is List && errors.isNotEmpty) {
        errorMessage = errors.first.toString();
      }
    } else if (results is String && results.trim().isNotEmpty) {
      errorMessage = results;
    }

    _showToast(errorMessage, isSuccess: false);
  }

  /// SHOW TOAST WITHOUT GETX OVERLAY

  void _showToast(String message, {required bool isSuccess}) {
    Fluttertoast.showToast(
      msg: message,
      toastLength: Toast.LENGTH_LONG,
      gravity: ToastGravity.BOTTOM,
      timeInSecForIosWeb: 3,
      backgroundColor: isSuccess ? Colors.green : Colors.red,
      textColor: Colors.white,
      fontSize: 15.0,
    );
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    super.onClose();
  }
}
