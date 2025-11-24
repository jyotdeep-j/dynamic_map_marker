class PlaceDetailsModel {
  final ResultModel result;
  final String status;

  PlaceDetailsModel({required this.result, required this.status});

  factory PlaceDetailsModel.fromJson(Map<String, dynamic> json) {
    return PlaceDetailsModel(
      result: ResultModel.fromJson(json['result']),
      status: json['status'],
    );
  }
}
class ResultModel {
  final GeometryModel geometry;
  final List<AddressComponentModel> addressComponents;

  ResultModel({required this.geometry, required this.addressComponents});

  factory ResultModel.fromJson(Map<String, dynamic> json) {
    // Initialize the list before using it
    List<AddressComponentModel> addressList = [];

    if (json['address_components'] != null) {
      for (var v in json['address_components']) {
        addressList.add(AddressComponentModel.fromJson(v));
      }
    }

    return ResultModel(
      addressComponents: addressList,
      geometry: GeometryModel.fromJson(json['geometry']),
    );
  }
}


class AddressComponentModel {
  String? longName;
  String? shortName;
  List<String>? types;

  AddressComponentModel({this.longName, this.shortName, this.types});

  AddressComponentModel.fromJson(Map<String, dynamic> json) {
    longName = json['long_name'];
    shortName = json['short_name'];
    types = json['types'].cast<String>();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['long_name'] = this.longName;
    data['short_name'] = this.shortName;
    data['types'] = this.types;
    return data;
  }
}

class GeometryModel {
  final LocationModel location;

  GeometryModel({required this.location});

  factory GeometryModel.fromJson(Map<String, dynamic> json) {
    return GeometryModel(
      location: LocationModel.fromJson(json['location']),
    );
  }
}

class LocationModel {
  final double lat;
  final double lng;

  LocationModel({required this.lat, required this.lng});

  factory LocationModel.fromJson(Map<String, dynamic> json) {
    return LocationModel(
      lat: json['lat'],
      lng: json['lng'],
    );
  }
}
