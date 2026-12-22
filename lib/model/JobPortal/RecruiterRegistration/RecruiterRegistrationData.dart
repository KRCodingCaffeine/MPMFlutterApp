import 'package:mpm/model/JobPortal/RecruiterRegistration/RecruiterStaffData.dart';

class RecruiterRegistrationData {
  int? recruiterRegistrationId;
  int? memberId;
  String? recruiterType;
  List<RecruiterStaffData>? recruiterStaff;

  RecruiterRegistrationData({
    this.recruiterRegistrationId,
    this.memberId,
    this.recruiterType,
    this.recruiterStaff,
  });

  RecruiterRegistrationData.fromJson(Map<String, dynamic> json) {
    recruiterRegistrationId =
        int.tryParse(json['recruiter_registration_id']?.toString() ?? '');
    memberId = int.tryParse(json['member_id']?.toString() ?? '');
    recruiterType = json['recruiter_type']?.toString();
    recruiterStaff = [];
    final staff = json['recruiter_staff'];
    if (staff is List) {
      for (final item in staff) {
        if (item is Map<String, dynamic>) {
          recruiterStaff!.add(RecruiterStaffData.fromJson(item));
        } else if (item is Map) {
          recruiterStaff!.add(
            RecruiterStaffData.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'recruiter_registration_id': recruiterRegistrationId,
      'member_id': memberId,
      'recruiter_type': recruiterType,
      'recruiter_staff':
          recruiterStaff?.map((item) => item.toJson()).toList() ?? [],
    };
  }
}
