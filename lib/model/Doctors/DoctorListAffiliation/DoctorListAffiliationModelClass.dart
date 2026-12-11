class DoctorListAffiliationModelClass {
  String? memberDoctorAffiliationId;
  String? narration;

  DoctorListAffiliationModelClass.fromJson(Map<String, dynamic> json) {
    memberDoctorAffiliationId = json['member_doctor_affiliation_id']?.toString();
    narration = json['narration']?.toString();
  }
}
