import 'package:mpm/OccuptionProfession/OccuptionProfessionData.dart';

class OccuptionProfessionModel {
  bool? status;
  String? message;
  List<OccuptionProfessionData>? data;

  OccuptionProfessionModel({this.status, this.message, this.data});

  OccuptionProfessionModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    if (json['data'] is List) {
      data = (json['data'] as List)
          .whereType<Map>()
          .map((item) =>
              OccuptionProfessionData.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
  }
}