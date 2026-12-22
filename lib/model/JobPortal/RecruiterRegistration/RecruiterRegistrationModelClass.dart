import 'package:mpm/model/JobPortal/RecruiterRegistration/RecruiterRegistrationData.dart';

class RecruiterRegistrationModelClass {
  bool? status;
  int? code;
  String? message;
  RecruiterRegistrationData? data;

  RecruiterRegistrationModelClass({
    this.status,
    this.code,
    this.message,
    this.data,
  });

  factory RecruiterRegistrationModelClass.fromJson(Map<String, dynamic> json) {
    return RecruiterRegistrationModelClass(
      status: json['status'],
      code: json['code'],
      message: json['message'],
      data: json['data'] != null
          ? RecruiterRegistrationData.fromJson(
              Map<String, dynamic>.from(json['data'] as Map),
            )
          : null,
    );
  }
}
