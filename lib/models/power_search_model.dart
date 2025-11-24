import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:trans_alliance_flutter/models/state_model.dart';

class PowerSearchModel{

  LatLng? currentLatLng,destinationLanLng;
  List<StateModel>? stateList;

  PowerSearchModel({this.currentLatLng,this.destinationLanLng,this.stateList});
}