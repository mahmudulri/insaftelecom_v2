import 'dart:convert';

WalletsModel walletsModelFromJson(String str) =>
    WalletsModel.fromJson(json.decode(str));

String walletsModelToJson(WalletsModel data) => json.encode(data.toJson());

class WalletsModel {
  final bool? success;
  final int? code;
  final String? message;
  final Data? data;
  final List<dynamic>? payload;

  WalletsModel({
    this.success,
    this.code,
    this.message,
    this.data,
    this.payload,
  });

  factory WalletsModel.fromJson(Map<String, dynamic> json) => WalletsModel(
    success: json["success"],
    code: json["code"],
    message: json["message"],
    data: json["data"] == null ? null : Data.fromJson(json["data"]),
    payload: json["payload"] == null
        ? null
        : List<dynamic>.from(json["payload"].map((x) => x)),
  );

  Map<String, dynamic> toJson() => {
    "success": success,
    "code": code,
    "message": message,
    "data": data?.toJson(),
    "payload": payload == null ? null : List<dynamic>.from(payload!),
  };
}

class Data {
  final List<Wallet>? wallets;
  final ActiveWallet? activeWallet;
  final Summary? summary;

  Data({this.wallets, this.activeWallet, this.summary});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    wallets: json["wallets"] == null
        ? null
        : List<Wallet>.from(json["wallets"].map((x) => Wallet.fromJson(x))),
    activeWallet: json["active_wallet"] == null
        ? null
        : ActiveWallet.fromJson(json["active_wallet"]),
    summary: json["summary"] == null
        ? null
        : Summary.fromJson(json["summary"]),
  );

  Map<String, dynamic> toJson() => {
    "wallets": wallets == null
        ? null
        : List<dynamic>.from(wallets!.map((x) => x.toJson())),
    "active_wallet": activeWallet?.toJson(),
    "summary": summary?.toJson(),
  };
}

class ActiveWallet {
  final int? walletId;
  final Currency? currency;
  /// Legacy flat keys (older payloads). Prefer [currency].
  final String? currencyCode;
  final String? currencySymbol;
  final String? balance;
  final String? availableBalance;
  final String? payment;
  final String? loanBalance;
  final String? outstandingLoan;
  final String? availablePayment;
  final String? earningBalance;
  final bool? isDefault;
  final bool? isActive;

  ActiveWallet({
    this.walletId,
    this.currency,
    this.currencyCode,
    this.currencySymbol,
    this.balance,
    this.availableBalance,
    this.payment,
    this.loanBalance,
    this.outstandingLoan,
    this.availablePayment,
    this.earningBalance,
    this.isDefault,
    this.isActive,
  });

  String? get resolvedCurrencyCode =>
      currency?.code ?? currencyCode;

  String? get resolvedCurrencySymbol =>
      currency?.symbol ?? currencySymbol ?? resolvedCurrencyCode;

  factory ActiveWallet.fromJson(Map<String, dynamic> json) {
    final Currency? nested = json["currency"] == null
        ? null
        : Currency.fromJson(json["currency"]);

    return ActiveWallet(
      walletId: json["wallet_id"],
      currency: nested,
      currencyCode: json["currency_code"]?.toString() ?? nested?.code,
      currencySymbol: json["currency_symbol"]?.toString() ?? nested?.symbol,
      balance: json["balance"]?.toString(),
      availableBalance: json["available_balance"]?.toString(),
      payment: json["payment"]?.toString(),
      loanBalance: json["loan_balance"]?.toString(),
      outstandingLoan: json["outstanding_loan"]?.toString(),
      availablePayment: json["available_payment"]?.toString(),
      earningBalance:
          json["earning_balance"]?.toString() ??
          json["total_earnings"]?.toString(),
      isDefault: json["is_default"] is bool
          ? json["is_default"]
          : json["is_default"]?.toString().toLowerCase() == "true",
      isActive: json["is_active"] is bool
          ? json["is_active"]
          : json["is_active"]?.toString().toLowerCase() == "true",
    );
  }

  Map<String, dynamic> toJson() => {
    "wallet_id": walletId,
    "currency": currency?.toJson(),
    "currency_code": currencyCode,
    "currency_symbol": currencySymbol,
    "balance": balance,
    "available_balance": availableBalance,
    "payment": payment,
    "loan_balance": loanBalance,
    "outstanding_loan": outstandingLoan,
    "available_payment": availablePayment,
    "earning_balance": earningBalance,
    "is_default": isDefault,
    "is_active": isActive,
  };
}

class Summary {
  final String? totalBalance;
  final String? preferredCurrency;
  final String? totalOutstandingLoan;
  final String? totalAdvancePayment;
  final String? totalCreditExposure;
  final String? totalLoan;

  Summary({
    this.totalBalance,
    this.preferredCurrency,
    this.totalOutstandingLoan,
    this.totalAdvancePayment,
    this.totalCreditExposure,
    this.totalLoan,
  });

  factory Summary.fromJson(Map<String, dynamic> json) => Summary(
    totalBalance: json["total_balance"]?.toString(),
    preferredCurrency: json["preferred_currency"]?.toString(),
    totalOutstandingLoan: json["total_outstanding_loan"]?.toString(),
    totalAdvancePayment: json["total_advance_payment"]?.toString(),
    totalCreditExposure: json["total_credit_exposure"]?.toString(),
    totalLoan: json["total_loan"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "total_balance": totalBalance,
    "preferred_currency": preferredCurrency,
    "total_outstanding_loan": totalOutstandingLoan,
    "total_advance_payment": totalAdvancePayment,
    "total_credit_exposure": totalCreditExposure,
    "total_loan": totalLoan,
  };
}

class Wallet {
  final int? walletId;
  final Currency? currency;
  final String? balance;
  final String? payment;
  final String? loanBalance;
  final String? storedLoanBalance;
  final String? creditExposure;
  final String? outstandingLoan;
  final String? advancePayment;
  final String? availableBalance;
  final String? availablePayment;
  final String? earningBalance;
  final String? totalAvailable;
  final String? totalEarnings;
  final String? totalBalanceSent;
  final String? totalPaymentsReceived;
  final String? totalHawalaSent;
  final String? totalHawalaReceived;
  final bool? isDefault;
  final bool? isActive;

  Wallet({
    this.walletId,
    this.currency,
    this.balance,
    this.payment,
    this.loanBalance,
    this.storedLoanBalance,
    this.creditExposure,
    this.outstandingLoan,
    this.advancePayment,
    this.availableBalance,
    this.availablePayment,
    this.earningBalance,
    this.totalAvailable,
    this.totalEarnings,
    this.totalBalanceSent,
    this.totalPaymentsReceived,
    this.totalHawalaSent,
    this.totalHawalaReceived,
    this.isDefault,
    this.isActive,
  });

  factory Wallet.fromJson(Map<String, dynamic> json) => Wallet(
    walletId: json["wallet_id"],
    currency: json["currency"] == null
        ? null
        : Currency.fromJson(json["currency"]),
    balance: json["balance"]?.toString(),
    payment: json["payment"]?.toString(),
    loanBalance: json["loan_balance"]?.toString(),
    storedLoanBalance: json["stored_loan_balance"]?.toString(),
    creditExposure: json["credit_exposure"]?.toString(),
    outstandingLoan: json["outstanding_loan"]?.toString(),
    advancePayment: json["advance_payment"]?.toString(),
    availableBalance: json["available_balance"]?.toString(),
    availablePayment: json["available_payment"]?.toString(),
    earningBalance: json["earning_balance"]?.toString(),
    totalAvailable: json["total_available"]?.toString(),
    totalEarnings: json["total_earnings"]?.toString(),
    totalBalanceSent: json["total_balance_sent"]?.toString(),
    totalPaymentsReceived: json["total_payments_received"]?.toString(),
    totalHawalaSent: json["total_hawala_sent"]?.toString(),
    totalHawalaReceived: json["total_hawala_received"]?.toString(),
    isDefault: json["is_default"] is bool
        ? json["is_default"]
        : json["is_default"]?.toString().toLowerCase() == "true",
    isActive: json["is_active"] is bool
        ? json["is_active"]
        : json["is_active"]?.toString().toLowerCase() == "true",
  );

  Map<String, dynamic> toJson() => {
    "wallet_id": walletId,
    "currency": currency?.toJson(),
    "balance": balance,
    "payment": payment,
    "loan_balance": loanBalance,
    "stored_loan_balance": storedLoanBalance,
    "credit_exposure": creditExposure,
    "outstanding_loan": outstandingLoan,
    "advance_payment": advancePayment,
    "available_balance": availableBalance,
    "available_payment": availablePayment,
    "earning_balance": earningBalance,
    "total_available": totalAvailable,
    "total_earnings": totalEarnings,
    "total_balance_sent": totalBalanceSent,
    "total_payments_received": totalPaymentsReceived,
    "total_hawala_sent": totalHawalaSent,
    "total_hawala_received": totalHawalaReceived,
    "is_default": isDefault,
    "is_active": isActive,
  };
}

class Currency {
  final int? id;
  final String? code;
  final String? name;
  final String? symbol;
  final String? flagImageUrl;
  final String? exchangeRate;

  Currency({
    this.id,
    this.code,
    this.name,
    this.symbol,
    this.flagImageUrl,
    this.exchangeRate,
  });

  factory Currency.fromJson(Map<String, dynamic> json) => Currency(
    id: json["id"],
    code: json["code"]?.toString(),
    name: json["name"]?.toString(),
    symbol: json["symbol"]?.toString(),
    flagImageUrl: json["flag_image_url"]?.toString(),
    exchangeRate:
        json["exchange_rate"]?.toString() ??
        json["exchange_rate_per_usd"]?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "code": code,
    "name": name,
    "symbol": symbol,
    "flag_image_url": flagImageUrl,
    "exchange_rate": exchangeRate,
  };
}
