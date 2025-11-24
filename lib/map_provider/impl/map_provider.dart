





import '../../models/place_model.dart';
import '../../models/state_model.dart';

abstract class IMapRepository {


  Future<PlaceDetailsModel> latLngByPlaceId({map}) {
    throw UnimplementedError();
  }

  Future<Map<String,dynamic>> getToken() {
    throw UnimplementedError();
  }


 Future<Map<String,dynamic>> getLoveStationToken() {
    throw UnimplementedError();
  }


  Future<List<Map<String, dynamic>>> getLoveStationGlobalData(token) {
    throw UnimplementedError();
  }

  Future<Map<String,dynamic>> getStateList({token}) {
    throw UnimplementedError();
  }


  Future<List<StateModel>> getPriceList({token}) {
    throw UnimplementedError();
  }



}
