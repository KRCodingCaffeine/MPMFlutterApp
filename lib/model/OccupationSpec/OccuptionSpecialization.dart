import 'package:mpm/model/OccupationSpec/OccuptionSpecData.dart';

class OccuptionSpectionModel {
  bool? status;
  String? message;
  List<OccuptionSpecData>? data;

  OccuptionSpectionModel({this.status, this.message, this.data});

  OccuptionSpectionModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] is List) {
      data = (json['data'] as List)
          .whereType<Map>()
          .map((item) => OccuptionSpecData.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
