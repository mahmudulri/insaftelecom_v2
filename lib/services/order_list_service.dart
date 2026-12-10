import 'dart:convert';

import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import 'package:insaftelecom/models/orders_list_model.dart';

import '../helpers/api_headers.dart';
import '../utils/api_endpoints.dart';

class OrderListApi {
  final box = GetStorage();

  Future<OrderListModel> fetchorderList(int pageNo) async {
    final params = <String, String>{'page': pageNo.toString()};

    final statusRaw = box.read("orderstatus")?.toString() ?? '';
    final statusValue = _queryValue(statusRaw, 'order_status');
    if (statusValue != null) {
      params['order_status'] = statusValue;
    }

    final dateRaw = box.read("date")?.toString() ?? '';
    final dateValue = _queryValue(dateRaw, 'selected_date');
    if (dateValue != null) {
      params['selected_date'] = dateValue;
    }

    final url = Uri.parse(
      "${ApiEndPoints.baseUrl}orders",
    ).replace(queryParameters: params);

    final response = await http.get(url, headers: ApiHeaders.authenticated());

    if (response.statusCode == 200) {
      final orderlistModel = OrderListModel.fromJson(
        json.decode(response.body),
      );
      return orderlistModel;
    } else {
      throw Exception('Failed to fetch gateway');
    }
  }

  /// Accepts either `"selected_date=2024-01-01"` / `"order_status=1"` or a bare value.
  String? _queryValue(String raw, String key) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty || trimmed == 'null') return null;
    if (trimmed.startsWith('$key=')) {
      final value = trimmed.substring(key.length + 1).trim();
      return value.isEmpty ? null : value;
    }
    return trimmed;
  }
}
