import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:mpm/data/network/network_api_service.dart';
import 'package:mpm/model/RegOtp/RegOtpModelClass.dart';
import 'package:mpm/utils/urls.dart';

class RegOtpRepository {
  final NetWorkApiService api = NetWorkApiService();

  Future<Map<String, dynamic>> sendRegOtp({required String memberId}) async {
    dynamic response = await api.postApi(
      {'member_id': memberId},
      Urls.reg_send_otp_url,
      "",
      "2",
    );
    return Map<String, dynamic>.from(response);
  }

  Future<RegOtpModelClass> checkRegOtp({
    required String mobileOtp,
    required String memberId,
  }) async {
    try {
      Map<String, dynamic> body = {
        'mobile_otp': mobileOtp,
        'member_id': memberId,
      };

      dynamic response =
      await api.postApi(body, Urls.reg_otp_url, "", "2");

      debugPrint("Check Reg OTP API Response: $response");

      return RegOtpModelClass.fromJson(response);
    } catch (e) {
      debugPrint("Check Reg OTP Error: $e");
      rethrow;
    }
  }
}
