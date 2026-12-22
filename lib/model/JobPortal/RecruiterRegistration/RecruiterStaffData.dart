class RecruiterStaffData {
  String? name;
  String? mobile;

  RecruiterStaffData({this.name, this.mobile});

  RecruiterStaffData.fromJson(Map<String, dynamic> json) {
    name = json['name']?.toString();
    mobile = json['mobile']?.toString();
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name ?? '',
      'mobile': mobile ?? '',
    };
  }
}
