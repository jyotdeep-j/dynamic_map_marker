class UserModel {
  var statusCode;
  var status;
  var message;
  UserDataModel? data;

  UserModel({this.statusCode, this.status, this.message, this.data});

  UserModel.fromJson(Map<String, dynamic> json) {
    statusCode = json['statusCode'];
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? new UserDataModel.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['statusCode'] = statusCode;
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class UserDataModel {
  var id;
  var otp;
  var fullname;
  var email;
  var emailVerifiedAt;
  var isoCode;
  var phone;
  var status;
  var createdAt;
  var updatedAt;
  var deletedAt;
  var profileImageUrl;

  UserDataModel(
      {this.id,
      this.fullname,
      this.email,
      this.emailVerifiedAt,
      this.isoCode,
      this.phone,
      this.status,
      this.otp,
      this.createdAt,
      this.updatedAt,
      this.deletedAt,
      this.profileImageUrl});

  UserDataModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    fullname = json['fullname'];
    email = json['email'];
    emailVerifiedAt = json['email_verified_at'];
    isoCode = json['iso_code'];
    phone = json['phone'];
    status = json['status'];
    otp = json['otp'];
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
    deletedAt = json['deleted_at'];
    profileImageUrl = json['profile_image_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['fullname'] = fullname;
    data['otp'] = otp;
    data['email'] = email;
    data['email_verified_at'] = emailVerifiedAt;
    data['iso_code'] = isoCode;
    data['phone'] = phone;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['deleted_at'] = deletedAt;
    data['profile_image_url'] = profileImageUrl;
    return data;
  }
}
