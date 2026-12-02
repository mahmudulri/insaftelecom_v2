import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../helpers/api_headers.dart';
import '../models/dashboard_data_model.dart';
import '../utils/api_endpoints.dart';

/// ============================================================
/// ACCOUNT DEACTIVATED EXCEPTION
/// ============================================================

class AccountDeactivatedException implements Exception {
  final String status;
  final String message;

  const AccountDeactivatedException({
    required this.status,
    required this.message,
  });

  @override
  String toString() => message;
}

/// ============================================================
/// DASHBOARD API
/// ============================================================

class DashboardApi {
  Future<DashboardDataModel> fetchDashboard() async {
    final url = Uri.parse(
      ApiEndPoints.baseUrl + ApiEndPoints.otherendpoints.dashboard,
    );

    final response = await http
        .get(url, headers: ApiHeaders.authenticated())
        .timeout(const Duration(seconds: 30));

    debugPrint("========== DASHBOARD API ==========");
    debugPrint("URL: $url");
    debugPrint("STATUS: ${response.statusCode}");
    debugPrint("===================================");

    final decoded = jsonDecode(response.body);

    if (decoded is! Map<String, dynamic>) {
      throw Exception("Invalid dashboard response");
    }

    final String errorStatus = decoded["errors"]?.toString().trim() ?? '';

    final String message = decoded["message"]?.toString() ?? '';

    final int responseCode =
        int.tryParse(decoded["code"]?.toString() ?? '') ?? response.statusCode;

    /// ========================================================
    /// ACCOUNT DEACTIVATED
    /// ========================================================

    if ((response.statusCode == 403 || responseCode == 403) &&
        errorStatus.toLowerCase() == "deactivated") {
      throw AccountDeactivatedException(
        status: errorStatus,
        message: message.isNotEmpty
            ? message
            : "Your account has been deactivated. "
                  "Please contact our support team.",
      );
    }

    /// ========================================================
    /// SUCCESS
    /// ========================================================

    if (response.statusCode == 200 && decoded["success"] != false) {
      return DashboardDataModel.fromJson(decoded);
    }

    /// ========================================================
    /// UNAUTHORIZED
    /// ========================================================

    if (response.statusCode == 401) {
      throw Exception(message.isNotEmpty ? message : "Unauthorized request");
    }

    /// ========================================================
    /// OTHER ERRORS
    /// ========================================================

    throw Exception(
      message.isNotEmpty
          ? message
          : "Failed to fetch dashboard "
                "(${response.statusCode})",
    );
  }
}
