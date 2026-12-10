import 'dart:convert';

import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;

import '../controllers/bundle_controller.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/hawala_currency_controller.dart';
import '../controllers/wallets_controller.dart';
import '../utils/api_endpoints.dart';

class SwitchActiveWalletController extends GetxController {
  final box = GetStorage();

  final RxBool isLoading = false.obs;
  final RxInt selectedSwitchWalletId = 0.obs;

  String responseMessage = "";

  void setWalletId(int walletId) {
    selectedSwitchWalletId.value = walletId;
  }

  Future<bool> switchActiveWallet({required int walletId}) async {
    try {
      isLoading.value = true;
      responseMessage = "";

      final url = Uri.parse("${ApiEndPoints.baseUrl}wallets/switch");
      print(url);

      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer ${box.read("userToken")}',
          'Accept': 'application/json',
        },
        body: {"wallet_id": walletId.toString()},
      );

      print("Switch Wallet Status: ${response.statusCode}");
      print("Switch Wallet Body: ${response.body}");

      final data = json.decode(response.body);

      responseMessage = data["message"]?.toString() ?? "Something went wrong";

      if (response.statusCode == 200 || response.statusCode == 201) {
        final bool success =
            data["success"] == true || data["status"] == "success";

        if (success) {
          await _persistPreferenceAndRefresh(data["data"], walletId);
          return true;
        } else {
          return false;
        }
      } else {
        return false;
      }
    } catch (e) {
      print("Switch Wallet Error: $e");
      responseMessage = "Something went wrong";
      return false;
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _persistPreferenceAndRefresh(
    dynamic payload,
    int fallbackWalletId,
  ) async {
    final Map<String, dynamic>? data =
        payload is Map<String, dynamic> ? payload : null;

    final activeWalletRaw = data?["active_wallet"];
    final Map<String, dynamic>? activeWallet = activeWalletRaw is Map
        ? Map<String, dynamic>.from(activeWalletRaw)
        : null;

    final int activeWalletId =
        (activeWallet?["wallet_id"] as num?)?.toInt() ?? fallbackWalletId;

    final Map<String, dynamic>? currency = activeWallet?["currency"] is Map
        ? Map<String, dynamic>.from(activeWallet!["currency"] as Map)
        : null;

    final preferenceId =
        data?["currency_preference_id"] ?? currency?["id"];
    final preferenceCode =
        data?["currency_preference_code"]?.toString() ??
        currency?["code"]?.toString();

    final String? symbol = currency?["symbol"]?.toString();
    final String? name = currency?["name"]?.toString();

    if (preferenceId != null) {
      await box.write("currencypreferenceID", preferenceId);
    }
    if (preferenceCode != null && preferenceCode.isNotEmpty) {
      await box.write("currency_code", preferenceCode);
      await box.write("currency_preference_code", preferenceCode);
    }
    if (symbol != null && symbol.isNotEmpty) {
      await box.write("currency_symbol", symbol);
    } else if (preferenceCode != null && preferenceCode.isNotEmpty) {
      await box.write("currency_symbol", preferenceCode);
    }
    if (name != null && name.isNotEmpty) {
      await box.write("currencyName", name);
    }

    if (Get.isRegistered<WalletsController>()) {
      final walletsController = Get.find<WalletsController>();
      walletsController.selectWallet(activeWalletId);
      walletsController.fetchwalletsData();
    }

    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().fetchDashboardData();
    }

    if (Get.isRegistered<BundleController>()) {
      final bundles = Get.find<BundleController>();
      bundles.resetBundles();
      bundles.fetchallbundles();
    }

    if (Get.isRegistered<HawalaCurrencyController>()) {
      try {
        Get.find<HawalaCurrencyController>().fetchcurrency();
      } catch (e) {
        print("Hawala currency refresh after switch: $e");
      }
    }
  }
}
