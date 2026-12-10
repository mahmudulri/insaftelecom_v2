import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../helpers/money_currency.dart';
import '../models/hawala_currency_model.dart' as hawala;
import '../models/hawala_currency_model.dart';
import '../services/hawala_currency_service.dart';

final box = GetStorage();

class HawalaCurrencyController extends GetxController {
  var isLoading = false.obs;

  var allcurrencylist = HawalaCurrencyModel().obs;
  var hawalafilteredcurrency = HawalaCurrencyModel().obs;
  List<Map<String, dynamic>> pairList = [];

  void fetchcurrency() async {
    try {
      isLoading(true);
      // Re-read active wallet / preference each fetch (not a one-shot login code).
      final String code = MoneyCurrency.activeWalletCurrencyCode();

      await HawalaCurrencyApi().fetchcurrency().then((value) {
        allcurrencylist.value = value;

        List<Rate> filteredRates =
            value.data?.rates
                ?.where((rate) => rate.fromCurrency?.code == code)
                .toList() ??
            [];

        hawalafilteredcurrency.value = HawalaCurrencyModel(
          success: value.success,
          code: value.code,
          message: value.message,
          data: hawala.Data(rates: filteredRates),
          payload: value.payload,
        );

        print(hawalafilteredcurrency.toJson());

        isLoading(false);
      });

      isLoading(false);
    } catch (e) {
      print(e.toString());
      isLoading(false);
    }
  }
}
