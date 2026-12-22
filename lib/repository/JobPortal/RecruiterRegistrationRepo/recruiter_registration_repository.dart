import 'package:flutter/material.dart';
import 'package:mpm/data/network/network_api_Service.dart';
import 'package:mpm/model/JobPortal/RecruiterRegistration/RecruiterRegistrationModelClass.dart';
import 'package:mpm/utils/urls.dart';

class RecruiterRegistrationRepository {
  final api = NetWorkApiService();

  Future<RecruiterRegistrationModelClass> getRecruiterRegistration(
      String memberId) async {
    try {
      final url = "${Urls.get_recruiter_registration_url}?member_id=$memberId";
      debugPrint("🔵 Get Recruiter Registration URL: $url");
      final response = await api.getApi(url, "");
      debugPrint("🟢 Response: $response");
      return RecruiterRegistrationModelClass.fromJson(response);
    } catch (e) {
      debugPrint("❌ Error Get Recruiter Registration: $e");
      rethrow;
    }
  }

  Future<RecruiterRegistrationModelClass> saveRecruiterRegistration(
      Map<String, dynamic> body) async {
    try {
      final url = Urls.register_for_recruiter_url;
      debugPrint("🔵 Register for Recruiter URL: $url");
      debugPrint("📤 Request Body: $body");
      final response = await api.postApi(
        body.map((key, value) => MapEntry(key, value?.toString() ?? "")),
        url,
        "",
        "2",
      );
      debugPrint("🟢 Response: $response");
      return RecruiterRegistrationModelClass.fromJson(response);
    } catch (e) {
      debugPrint("❌ Error Saving Recruiter Registration: $e");
      rethrow;
    }
  }
}
