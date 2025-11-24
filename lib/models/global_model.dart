import 'package:trans_alliance_flutter/models/state_model.dart';

class GlobalDataModel {
  bool? success;
  String? message;
  List<StateModel>? data;

  GlobalDataModel({this.success, this.message, this.data});

  GlobalDataModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['data'] != null) {
      data = <StateModel>[];
      json['data'].forEach((v) {
        data!.add(new StateModel.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}
class TestMode{
String? stateCode;
List<String>? list;
TestMode(this.stateCode,this.list);
}

