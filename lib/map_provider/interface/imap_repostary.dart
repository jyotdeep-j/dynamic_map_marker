import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:http/http.dart' as http show get;
import 'package:intl/intl.dart';
import '../../models/place_model.dart';
import '../../models/state_model.dart';
import '../../services/constants.dart';
import '../../services/dio_base_provider.dart';
import '../impl/map_provider.dart';

class RemoteMapProvider extends DioBaseProvider implements IMapRepository {
  @override
  Future<PlaceDetailsModel> latLngByPlaceId({map}) async {
    dio
      ..options.connectTimeout = const Duration(seconds: 60)
      ..options.receiveTimeout = const Duration(seconds: 60);
    try {
      final response =
          await dio.get(Constants.placeApiUrl, queryParameters: map);
      return PlaceDetailsModel.fromJson(response.data);
    } catch (e) {

      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getStateList({token}) async {
    dio
      ..options.connectTimeout = const Duration(seconds: 60)
      ..options.receiveTimeout = const Duration(seconds: 60);
    try {
      final response = await dio.get(Constants.getStateList,
          queryParameters: {
            'limit': "10",
            'page_nbr': "1",
            'pagination_enabled': "y",
            'app_name': "trancealiance",
            'correlation_id': "1",
          },
          options: Options(headers: {
            "Content-Type": "application/json",
            "Authorization": "Bearer $token",
          }));
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<List<StateModel>> getPriceList({token}) async {
    dio
      ..options.connectTimeout = const Duration(seconds: 60)
      ..options.receiveTimeout = const Duration(seconds: 60);
    try {
      String formattedDate = DateFormat('yyyyMMdd').format(DateTime.now());
      final response = await dio.get(
        Constants.getPrice,
        queryParameters: {
          'date': formattedDate,
        },
        options: Options(headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        }),
      );
      final List<dynamic> jsonList = response.data;
      return jsonList
          .map((json) => StateModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } catch (e) {

      rethrow;
    }
  }

  @override
  Future<Map<String, dynamic>> getToken() async {
    dio
      ..options.connectTimeout = const Duration(seconds: 60)
      ..options.receiveTimeout = const Duration(seconds: 60);
    try {
      final response = await dio.post(Constants.getToken, data: {
        'client_id': "RYA4UOzAB8774sfUXHIK7k1RN6fNeLol",
        'client_secret':
            "xgBjnOBf_p7zSejrqY_9zAedEXPEPcU61eAEUVrpKns1USBrLtN5V2BJmOvWYQXw",
        'audience': "https://api.accessta.com",
        'grant_type': "client_credentials",
      });
      return response.data;
    } catch (e) {

      rethrow;
    }
  }



  @override
  Future<Map<String, dynamic>> getLoveStationToken() async {
    // TODO: implement getLoveStationToken
    dio
      ..options.connectTimeout = const Duration(seconds: 60)
      ..options.receiveTimeout = const Duration(seconds: 60);
    try {
      final response = await dio.post(Constants.getLoveStationToken, data: {
        "client_id":     "lIefwCuJO6XQBGZtXJEByvsEmx6uN98v",
        "client_secret": "clDWS_MN3UvxhTseX0NSiowl7HKOKcXCqadJMIILODFU1Kjb3ULeF-fpLVtx31ZW",
        "audience":      "https://stores.loves.com",
        "grant_type":    "client_credentials"
      });
      return response.data;
    } catch (e) {

      rethrow;
    }
  }

  @override
  Future<List<Map<String, dynamic>>> getLoveStationGlobalData(token) async {
    // TODO: implement getLoveStationGlobalData
    try {
      final url = Uri.parse(Constants.getLoveStationGlobal);
      ;
      final response = await http.get(url,
          headers: {
            'Accept': 'application/json',
             'Authorization':'Bearer $token'

          });
      final List<Map<String, dynamic>> list = List<Map<String, dynamic>>.from(json.decode(response.body));
       return  list;
    } catch (e) {
      rethrow;
    }
  }



}
