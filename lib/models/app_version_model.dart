class AppVersionModel {
  int? statusCode;
  bool? status;
  String? message;
  AppVersionDataModel? data;

  AppVersionModel({this.statusCode, this.status, this.message, this.data});

  AppVersionModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new AppVersionDataModel.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['statusCode'] = this.statusCode;
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class AppVersionDataModel {
  String? otp;
  String? iosVersionForcefullyUpdate;
  String? iosMinimumVersion;
  String? androidVersionForcefullyUpdate;
  String? androidMinimumVersion;
  String? loveTruckStopDiscount;
  String? truckStops;
  String? androidVersionNumber;
  String? androidBuildNumber;
  String? iosVersionNumber;
  String? iosBuildNumber;
  var loveTruckStopDiscountCent;


  AppVersionDataModel(
      {this.otp,
        this.iosVersionForcefullyUpdate,
        this.iosMinimumVersion,
        this.androidVersionForcefullyUpdate,
        this.androidMinimumVersion,
        this.loveTruckStopDiscount,
        this.truckStops,
        this.androidVersionNumber,
        this.androidBuildNumber,
        this.loveTruckStopDiscountCent,
        this.iosVersionNumber,
        this.iosBuildNumber});

  AppVersionDataModel.fromJson(Map<String, dynamic> json) {
    otp = json['otp'];
    iosVersionForcefullyUpdate = json['ios_version_forcefully_update'];
    iosMinimumVersion = json['ios_minimum_version'];
    androidVersionForcefullyUpdate = json['android_version_forcefully_update'];
    androidMinimumVersion = json['android_minimum_version'];
    loveTruckStopDiscountCent = json['love_truck_stop_discount_cent'];

    loveTruckStopDiscount = json['love_truck_stop_discount'];
    truckStops = json['truck_stops'];
    androidVersionNumber = json['android_version_number'];
    androidBuildNumber = json['android_build_number'];
    iosVersionNumber = json['ios_version_number'];
    iosBuildNumber = json['ios_build_number'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['otp'] = this.otp;
    data['ios_version_forcefully_update'] = this.iosVersionForcefullyUpdate;
    data['ios_minimum_version'] = this.iosMinimumVersion;
    data['android_version_forcefully_update'] =
        this.androidVersionForcefullyUpdate;
    data['android_minimum_version'] = this.androidMinimumVersion;
    data['love_truck_stop_discount'] = this.loveTruckStopDiscount;
    data['truck_stops'] = this.truckStops;
    data['android_version_number'] = this.androidVersionNumber;
    data['android_build_number'] = this.androidBuildNumber;
    data['ios_version_number'] = this.iosVersionNumber;
    data['love_truck_stop_discount_cent'] = this.loveTruckStopDiscountCent;

    data['ios_build_number'] = this.iosBuildNumber;
    return data;
  }
}
