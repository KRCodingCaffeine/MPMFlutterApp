class OccuptionProfessionData {
  String? id;
  String? occupationId;
  String? name;
  String? status;
  String? createdAt;
  String? updatedAt;

  OccuptionProfessionData(
      {this.id,
        this.occupationId,
        this.name,
        this.status,
        this.createdAt,
        this.updatedAt});

  OccuptionProfessionData.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    occupationId = json['occupation_id']?.toString();
    name = json['name']?.toString();
    status = json['status']?.toString();
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['occupation_id'] = this.occupationId;
    data['name'] = this.name;
    data['status'] = this.status;
    data['created_at'] = this.createdAt;
    data['updated_at'] = this.updatedAt;
    return data;
  }
}