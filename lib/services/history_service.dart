import 'dart:convert';
import 'package:get_storage/get_storage.dart';
import 'package:http/http.dart' as http;
import '../helpers/api_headers.dart';
import '../models/history_model.dart';
import '../utils/api_endpoints.dart';

class HistoryServiceApi {
  final box = GetStorage();

  Future<HistoryModel> fetchorderList(int pageNo) async {
    final params = <String, String>{'page': pageNo.toString()};

    final statusRaw = box.read("orderstatus")?.toString() ?? '';
    final statusValue = _queryValue(statusRaw, 'order_status');
    if (statusValue != null) {
      params['order_status'] = statusValue;
    }

    final url = Uri.parse(
      "${ApiEndPoints.baseUrl}orders",
    ).replace(queryParameters: params);
    print("order Url : $url");

    final response = await http.get(url, headers: ApiHeaders.authenticated());

    if (response.statusCode == 200) {
      final orderlistModel = HistoryModel.fromJson(json.decode(response.body));
      return orderlistModel;
    } else {
      throw Exception('Failed to fetch gateway');
    }
  }

  /// Accepts either `"order_status=1"` or a bare value `"1"`.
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
