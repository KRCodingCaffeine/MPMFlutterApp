class OccuptionSpecSubCategoryData {
  String? specializationSubCategoryId;
  String? specializationId;
  String? specializationSubCategoryName;
  String? status;
  String? createdAt;
  String? updatedAt;

  OccuptionSpecSubCategoryData({
    this.specializationSubCategoryId,
    this.specializationId,
    this.specializationSubCategoryName,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  OccuptionSpecSubCategoryData.fromJson(Map<String, dynamic> json) {
    specializationSubCategoryId =
        (json['occupation_specialization_sub_category_id'] ?? json['id'])
            ?.toString();
    specializationId = json['occupation_specialization_id']?.toString();
    specializationSubCategoryName = (json['specialization_sub_category_name'] ??
            json['name'] ??
            json['sub_category_name'])
        ?.toString();
    status = json['status']?.toString();
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {};
    data['occupation_specialization_sub_category_id'] = specializationSubCategoryId;
    data['occupation_specialization_id'] = specializationId;
    data['specialization_sub_category_name'] = specializationSubCategoryName;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
