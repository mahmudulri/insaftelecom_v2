import 'dart:convert';

import '../helpers/json_parse.dart';

DashboardDataModel dashboardDataModelFromJson(String str) =>
    DashboardDataModel.fromJson(json.decode(str));

String dashboardDataModelToJson(DashboardDataModel data) =>
    json.encode(data.toJson());

class DashboardDataModel {
  final bool? success;

  final String? message;
  final Data? data;

  DashboardDataModel({this.success, this.message, this.data});

  factory DashboardDataModel.fromJson(Map<String, dynamic> json) =>
      DashboardDataModel(
        success: asBool(json["success"]),
        message: asString(json["message"]),
        data: json["data"] == null
            ? null
            : Data.fromJson(Map<String, dynamic>.from(json["data"] as Map)),
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data?.toJson(),
  };
}

class Data {
  final UserInfo? userInfo;
  final List<AdvertisementSlider>? advertisementSliders;

  final Wallet? activeWallet;
  final List<Wallet>? wallets;

  final dynamic balance;
  final dynamic loanBalance;
  final dynamic totalSoldAmount;
  final dynamic totalRevenue;
  final dynamic todaySale;
  final dynamic todayProfit;
  final String? resellerGroup;

  Data({
    this.userInfo,
    this.advertisementSliders,
    this.activeWallet,
    this.wallets,
    this.balance,
    this.loanBalance,
    this.totalSoldAmount,
    this.totalRevenue,
    this.todaySale,
    this.todayProfit,
    this.resellerGroup,
  });

  factory Data.fromJson(Map<String, dynamic> json) {
    final userInfoMap = asMap(json["user_info"]);
    final activeWalletMap = asMap(json["active_wallet"]);
    final walletsRaw = asList(json["wallets"]);
    final slidersRaw = asList(json["advertisement_sliders"]);

    return Data(
      userInfo: userInfoMap == null ? null : UserInfo.fromJson(userInfoMap),
      advertisementSliders: slidersRaw
          .whereType<Map>()
          .map((x) => AdvertisementSlider.fromJson(Map<String, dynamic>.from(x)))
          .toList(),
      activeWallet:
          activeWalletMap == null ? null : Wallet.fromJson(activeWalletMap),
      wallets: walletsRaw
          .whereType<Map>()
          .map((x) => Wallet.fromJson(Map<String, dynamic>.from(x)))
          .toList(),
      balance: json["balance"],
      loanBalance: json["loan_balance"],
      totalSoldAmount: json["total_sold_amount"],
      totalRevenue: json["total_revenue"],
      todaySale: json["today_sale"],
      todayProfit: json["today_profit"],
      resellerGroup: asString(json["reseller_group"]),
    );
  }

  Map<String, dynamic> toJson() => {
    "user_info": userInfo?.toJson(),
    "advertisement_sliders": advertisementSliders == null
        ? null
        : List<dynamic>.from(advertisementSliders!.map((x) => x.toJson())),
    "active_wallet": activeWallet?.toJson(),
    "wallets": wallets == null
        ? null
        : List<dynamic>.from(wallets!.map((x) => x.toJson())),
    "balance": balance,
    "loan_balance": loanBalance,
    "total_sold_amount": totalSoldAmount,
    "total_revenue": totalRevenue,
    "today_sale": todaySale,
    "today_profit": todayProfit,
    "reseller_group": resellerGroup,
  };
}

class Wallet {
  final dynamic walletId;
  final Currency? currency;
  final String? balance;
  final String? payment;
  final String? availablePayment;
  final String? outstandingLoan;
  final String? earningBalance;
  final String? totalHawalaSent;
  final String? totalHawalaReceived;
  final bool? isDefault;
  final bool? isActive;
  final Report? report;

  Wallet({
    this.walletId,
    this.currency,
    this.balance,
    this.payment,
    this.availablePayment,
    this.outstandingLoan,
    this.earningBalance,
    this.totalHawalaSent,
    this.totalHawalaReceived,
    this.isDefault,
    this.isActive,
    this.report,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) {
    final currencyMap = asMap(json["currency"]);
    final reportMap = asMap(json["report"]);

    return Wallet(
      walletId: json["wallet_id"],
      currency: currencyMap == null ? null : Currency.fromJson(currencyMap),
      balance: asString(json["balance"]),
      payment: asString(json["payment"]),
      availablePayment: asString(json["available_payment"]),
      outstandingLoan: asString(json["outstanding_loan"]),
      earningBalance: asString(json["earning_balance"]),
      totalHawalaSent: asString(json["total_hawala_sent"]),
      totalHawalaReceived: asString(json["total_hawala_received"]),
      isDefault: asBool(json["is_default"]),
      isActive: asBool(json["is_active"]),
      report: reportMap == null ? null : Report.fromJson(reportMap),
    );
  }

  Map<String, dynamic> toJson() => {
    "wallet_id": walletId,
    "currency": currency?.toJson(),
    "balance": balance,
    "payment": payment,
    "available_payment": availablePayment,
    "outstanding_loan": outstandingLoan,
    "earning_balance": earningBalance,
    "total_hawala_sent": totalHawalaSent,
    "total_hawala_received": totalHawalaReceived,
    "is_default": isDefault,
    "is_active": isActive,
    "report": report?.toJson(),
  };
}

class Currency {
  final dynamic id;
  final String? code;
  final String? symbol;
  final String? name;
  final String? exchangeRatePerUsd;
  final String? flagImageUrl;

  Currency({
    this.id,
    this.code,
    this.symbol,
    this.name,
    this.exchangeRatePerUsd,
    this.flagImageUrl,
  });

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
    id: json["id"],
    code: asString(json["code"]),
    symbol: asString(json["symbol"]),
    name: asString(json["name"]),
    exchangeRatePerUsd: asString(
      json["exchange_rate_per_usd"] ?? json["exchange_rate"],
    ),
    flagImageUrl: asString(json["flag_image_url"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "code": code,
    "symbol": symbol,
    "name": name,
    "exchange_rate_per_usd": exchangeRatePerUsd,
    "flag_image_url": flagImageUrl,
  };
}

class Report {
  final dynamic totalOrders;
  final dynamic todayOrders;
  final dynamic totalSale;
  final dynamic totalProfit;
  final dynamic todaySale;
  final dynamic todayProfit;
  final Currency? reportingCurrency;

  Report({
    this.totalOrders,
    this.todayOrders,
    this.totalSale,
    this.totalProfit,
    this.todaySale,
    this.todayProfit,
    this.reportingCurrency,
  });

  factory Report.fromJson(Map<String, dynamic> json) {
    final reportingMap = asMap(json["reporting_currency"]);
    return Report(
      totalOrders: json["total_orders"],
      todayOrders: json["today_orders"],
      totalSale: json["total_sale"],
      totalProfit: json["total_profit"],
      todaySale: json["today_sale"],
      todayProfit: json["today_profit"],
      reportingCurrency:
          reportingMap == null ? null : Currency.fromJson(reportingMap),
    );
  }

  Map<String, dynamic> toJson() => {
    "total_orders": totalOrders,
    "today_orders": todayOrders,
    "total_sale": totalSale,
    "total_profit": totalProfit,
    "today_sale": todaySale,
    "today_profit": todayProfit,
    "reporting_currency": reportingCurrency?.toJson(),
  };
}

class AdvertisementSlider {
  final dynamic id;
  final String? advertisementTitle;
  final String? adSliderImageUrl;

  AdvertisementSlider({
    this.id,
    this.advertisementTitle,
    this.adSliderImageUrl,
  });

  factory AdvertisementSlider.fromJson(Map<String, dynamic> json) =>
      AdvertisementSlider(
        id: json["id"],
        advertisementTitle: asString(json["advertisement_title"]),
        adSliderImageUrl: asString(json["ad_slider_image_url"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "advertisement_title": advertisementTitle,
    "ad_slider_image_url": adSliderImageUrl,
  };
}

class UserInfo {
  final dynamic id;
  final dynamic userId;

  final String? resellerName;
  final String? contactName;
  final String? resellerType;

  final String? profileImageUrl;
  final String? email;
  final String? phone;
  final dynamic countryId;
  final dynamic provinceId;
  final dynamic districtsId;
  final dynamic isResellerVerified;
  final dynamic status;
  final dynamic balance;
  final dynamic loanBalance;
  final String? totalearning;

  UserInfo({
    this.id,
    this.userId,
    this.resellerName,
    this.contactName,
    this.resellerType,
    this.profileImageUrl,
    this.email,
    this.phone,
    this.countryId,
    this.provinceId,
    this.districtsId,
    this.isResellerVerified,
    this.status,
    this.balance,
    this.loanBalance,
    this.totalearning,
  });

  factory UserInfo.fromJson(Map<String, dynamic> json) => UserInfo(
    id: json["id"],
    userId: json["user_id"],
    resellerName: asString(json["reseller_name"]),
    contactName: asString(json["contact_name"]),
    resellerType: asString(json["reseller_type"]),
    profileImageUrl: asString(json["profile_image_url"]),
    email: asString(json["email"]),
    phone: asString(json["phone"]),
    countryId: json["country_id"],
    provinceId: json["province_id"],
    districtsId: json["districts_id"],
    isResellerVerified: json["is_reseller_verified"],
    status: json["status"],
    balance: json["balance"],
    loanBalance: json["loan_balance"],
    totalearning: asString(json["total_earning_balance"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "user_id": userId,
    "reseller_name": resellerName,
    "contact_name": contactName,
    "reseller_type": resellerType,
    "profile_image_url": profileImageUrl,
    "email": email,
    "phone": phone,
    "country_id": countryId,
    "province_id": provinceId,
    "districts_id": districtsId,
    "is_reseller_verified": isResellerVerified,
    "status": status,
    "balance": balance,
    "loan_balance": loanBalance,
    "total_earning_balance": totalearning,
  };
}
