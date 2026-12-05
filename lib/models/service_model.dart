import 'dart:convert';

ServiceModel serviceModelFromJson(String str) =>
    ServiceModel.fromJson(json.decode(str));

String serviceModelToJson(ServiceModel data) => json.encode(data.toJson());

class ServiceModel {
  final bool? success;
  final Data? data;

  ServiceModel({this.success, this.data});

  factory ServiceModel.fromJson(Map<String, dynamic> json) => ServiceModel(
    success: json["success"],
    data: json["data"] is Map<String, dynamic>
        ? Data.fromJson(json["data"])
        : null,
  );

  Map<String, dynamic> toJson() => {"success": success, "data": data?.toJson()};
}

class Data {
  final List<Service> services;

  Data({required this.services});

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    services: json["services"] is List
        ? (json["services"] as List)
              .whereType<Map<String, dynamic>>()
              .map((x) => Service.fromJson(x))
              .toList()
        : <Service>[],
  );

  Map<String, dynamic> toJson() => {
    "services": services.map((x) => x.toJson()).toList(),
  };
}

class Service {
  final int? id;
  final String? serviceCategoryId;
  final String? companyId;
  final Company? company;

  Service({this.id, this.serviceCategoryId, this.companyId, this.company});

  factory Service.fromJson(Map<String, dynamic> json) => Service(
    id: int.tryParse(json["id"]?.toString() ?? ''),
    serviceCategoryId: json["service_category_id"]?.toString(),
    companyId: json["company_id"]?.toString(),
    company: json["company"] is Map<String, dynamic>
        ? Company.fromJson(json["company"])
        : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "service_category_id": serviceCategoryId,
    "company_id": companyId,
    "company": company?.toJson(),
  };
}

class Company {
  final int? id;
  final String? companyName;
  final String? companyLogo;
  final List<Companycode>? companycodes;

  Company({this.id, this.companyName, this.companyLogo, this.companycodes});

  factory Company.fromJson(Map<String, dynamic> json) => Company(
    id: int.tryParse(json["id"]?.toString() ?? ''),
    companyName: json["company_name"]?.toString(),
    companyLogo: json["company_logo"]?.toString(),
    companycodes: json["companycodes"] is List
        ? (json["companycodes"] as List)
              .whereType<Map<String, dynamic>>()
              .map((x) => Companycode.fromJson(x))
              .toList()
        : <Companycode>[],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "company_name": companyName,
    "company_logo": companyLogo,
    "companycodes": companycodes?.map((x) => x.toJson()).toList() ?? [],
  };
}

class Companycode {
  final String? reservedDigit;

  Companycode({this.reservedDigit});

  factory Companycode.fromJson(Map<String, dynamic> json) =>
      Companycode(reservedDigit: json["reserved_digit"]?.toString());

  Map<String, dynamic> toJson() => {"reserved_digit": reservedDigit};
}
