import 'dart:convert';
import 'dart:math';

import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import 'dart:ui' as ui;

import '../../export.dart';
import '../../map_provider/impl/map_provider.dart';
import '../../map_provider/interface/imap_repostary.dart';
import '../../models/power_search_model.dart';
import '../../models/state_model.dart';
import '../../strings.dart';
import '../../utils.dart';

class MapViewController extends GetxController {
  GoogleMapController? mapController;
  GoogleMapController? directionMapController;
  var initialLocation = const LatLng(30.707600, 76.715126).obs;
  BitmapDescriptor? customIcon;
  PowerSearchModel? powerSearchModel;
  RxSet<Polyline> polylines = <Polyline>{}.obs;
  RxSet<Polyline> directionPolylines = <Polyline>{}.obs;

  var selectedStateModel = StateModel().obs;
  var isTabbed = false.obs;

  Set<Marker> markers = {};
  Set<Marker> directionMarkers = {};
  IMapRepository? iMapRepository;
  RxList<StateModel> stateList = RxList();
  BitmapDescriptor? startIcon, endIcon;
  RxBool mapShow = false.obs;
  RxBool isTopTenSelected = false.obs;
  RxString selectedOption = Strings.price.obs;

  var isLoading=true.obs;

  RxList<StateModel>? mapTileList = <StateModel>[].obs;

  void selectOption(String option) {
    selectedOption.value = option;
  }

  @override
  void onInit() {
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      powerSearchModel = Get.arguments;
      stateList.value = powerSearchModel?.stateList != null
          ? powerSearchModel?.stateList as List<StateModel>
          : [];


      print("checl ajhsydfiusf ${stateList.length}");
      iMapRepository = Get.put(RemoteMapProvider());
      showListTileData(stateList);
      calculateDistanceApi();
      // showPumpMarkers(zoomCamera: true);
    });
    super.onInit();
  }
  
  
  
  showListTileData(List<StateModel> list){
    if(list.isEmpty){
      return;
    }
    
    print("i am here for all of you ${list.length}");

    if (selectedOption.value == Strings.price) {
      final token = "";
      final bool isLoggedIn = token != null && token.toString().isNotEmpty;

      print("check is logined $isLoggedIn");

      double? tryParseNum(dynamic value) {
        if (value == null) return null;
        return double.tryParse(value.toString());
      }

      // Logged-in parse: price -> loveStationDiscountPrice -> push to end
      double parseLoggedIn(dynamic price, dynamic loveStationDiscountPrice) {
        final p = tryParseNum(price);
        if (p != null) return p;

        final d = tryParseNum(loveStationDiscountPrice);
        return d ?? double.infinity; // unknown/non-numeric to the end
      }

      // Guest parse: normalFuelPrice -> loveStationCausalPrice -> push to end
      double parseGuest(dynamic normalFuelPrice, dynamic loveStationCausalPrice) {
        final p = tryParseNum(normalFuelPrice);
        if (p != null) return p;

        final f = tryParseNum(loveStationCausalPrice);
        return f ?? double.infinity; // unknown/non-numeric to the end
      }

      list.sort((a, b) {
        if (isLoggedIn) {
          final double aVal = parseLoggedIn(a.price, a.loveStationdiscountPrice);
          final double bVal = parseLoggedIn(b.price, b.loveStationdiscountPrice);
          return aVal.compareTo(bVal); // ascending
        } else {
          final double aVal = parseGuest(a.normalFuelPrice, a.loveStationCausalPrice);
          final double bVal = parseGuest(b.normalFuelPrice, b.loveStationCausalPrice);
          return aVal.compareTo(bVal); // ascending
        }
      });
    } else {
      list.sort((a, b) {
        double numA =
            double.parse(a.distancetxt?.replaceAll("mi", "") ?? "0") ?? 0.0;
        double numB =
            double.parse(b.distancetxt?.replaceAll("mi", "") ?? "0") ?? 0.0;

        return numA.compareTo(numB); // Ascending order
      });
    }
    isLoading.value=false;
    isLoading.refresh();
    Get.forceAppUpdate();

    int? length = list.length ?? 0;

    if (isTopTenSelected.isTrue) {
      if (length! >= 10) {
        mapTileList?.value = list.take(10).toList();
      }
    } else {
      mapTileList?.value = list;
    }

    mapTileList?.refresh();
  }

  generateIcons() async {
    // customIcon = await Utils().loadCustomMarker();
    startIcon =
        await Utils().createCustomCircleIcon(Colors.green); // Green for start
    endIcon = await Utils().createCustomCircleIcon(Colors.red); // Red for end
    customIcon;
  }

  Future<void> createPolyline() async {
    if (powerSearchModel?.currentLatLng == null &&
        powerSearchModel?.destinationLanLng == null) {
      return;
    }

    initialLocation.value = powerSearchModel!.currentLatLng!;
    initialLocation.refresh();

    Utils.showLoader();

    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?'
        'origin=${powerSearchModel!.currentLatLng!.latitude},${powerSearchModel!.currentLatLng!.longitude}'
        '&destination=${powerSearchModel!.destinationLanLng!.latitude},${powerSearchModel!.destinationLanLng!.longitude}'
        '&mode=driving'
        '&departure_time=now'
        '&traffic_model=best_guess'
        '&key=}',
      );

      final response = await http.get(url);
      Utils.hideLoader();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'] as List;

        if (routes.isNotEmpty) {
          List<LatLng> allPoints = []; // To store all points

          // Iterate over legs
          final legs = routes[0]['legs'] as List;
          for (var leg in legs) {
            // Iterate over steps in each leg
            final steps = leg['steps'] as List;
            for (var step in steps) {
              // Extract encoded polyline for each step
              final polylinePoints = step['polyline']['points'];
              final decodedPoints = Utils().decodePolyline(polylinePoints);

              // Add decoded points to allPoints
              allPoints.addAll(decodedPoints);
            }
          }
          // await fetchIntermediateStates(routes);

          // Clear previous plylines before adding the new one
          polylines.clear();
          polylines.add(Polyline(
            polylineId: const PolylineId('route'),
            visible: true,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
            points: allPoints,
            color: Colors.blue,
            width: 5,
          ));
          polylines.refresh();

          markers.add(Marker(
            markerId: const MarkerId('start'),
            position: powerSearchModel!.currentLatLng!,
            icon: startIcon!,
            infoWindow: const InfoWindow(title: 'Start Point'),
          ));

          markers.add(Marker(
            markerId: const MarkerId('end'),
            position: powerSearchModel!.destinationLanLng!,
            icon: endIcon!,
            infoWindow: const InfoWindow(title: 'End Point'),
          ));
          markers;
          // Adjust the camera to zoom on the polyline
          if (mapController != null && allPoints.isNotEmpty) {
            zoomToPolylineBounds(
                allPoints); // Adjust the zoom level without animation
          }

          // Clear old markers and add new ones

          Get.forceAppUpdate();
        } else {
          //  Utils.showToast(message: Strings.noRoutesFound);
        }
      } else {
        //  print("Error: ${response.body}");
        //  Utils.showToast(message: Strings.noRoutesFound);
      }
    } catch (e) {
      print("Exception in createPolyline: $e");
    }
  }
  
  
  
  
  

  addMakers() async {
    await generateIcons();
    if (powerSearchModel!.currentLatLng != null &&
        powerSearchModel!.destinationLanLng != null) {
      markers.add(Marker(
        markerId: const MarkerId('start'),
        position: powerSearchModel!.currentLatLng!,
        icon: startIcon!,
        infoWindow: const InfoWindow(title: 'Start Point'),
      ));

      markers.add(Marker(
        markerId: const MarkerId('end'),
        position: powerSearchModel!.destinationLanLng!,
        icon: endIcon!,
        infoWindow: const InfoWindow(title: 'End Point'),
      ));
    }
  }

  Future<void> fetchIntermediateStates(List<dynamic> routes) async {
    final overviewPolyline = routes[0]['overview_polyline']['points'];
    final List<LatLng> allPoints = Utils().decodePolyline(overviewPolyline);
    Set<String> uniqueStates = {};

    // Number of points to sample along the route
    int samplePoints = 5; // Adjust based on accuracy needs

    for (int i = 1; i < samplePoints; i++) {
      int index = ((allPoints.length / samplePoints) * i).floor();
      LatLng sampledPoint = allPoints[index];

      String? state = await Utils.getStateFromLatLng(sampledPoint);
      if (state != null) uniqueStates.add(state);
    }



    // Add start and end states
    String? startState =
        await Utils.getStateFromLatLng(powerSearchModel!.currentLatLng!);
    String? endState =
        await Utils.getStateFromLatLng(powerSearchModel!.destinationLanLng!);

    if (startState != null) uniqueStates.add(startState);
    if (endState != null) uniqueStates.add(endState);

    // Filter state list based on the found states
    List<StateModel> filteredList = stateList
        .where((state) => uniqueStates.contains(state.stateCd))
        .toList();
    filteredList?.forEach((element) => print(element?.stateCd));

    print(
        "✅ States along the route: ${uniqueStates.toList()} and ${filteredList.toList()}");
  }

// Function to zoom to the bounds of the polyline without animation
  void zoomToPolylineBounds(List<LatLng> polylinePoints) {
    if (polylinePoints.isEmpty) return;

    double minLat = polylinePoints[0].latitude;
    double maxLat = polylinePoints[0].latitude;
    double minLng = polylinePoints[0].longitude;
    double maxLng = polylinePoints[0].longitude;

    // Find the min/max latitudes and longitudes
    for (LatLng point in polylinePoints) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    // Create LatLngBounds to zoom the camera to fit the polyline
    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    // Move the camera to fit the bounds (no animation)
    mapController?.moveCamera(CameraUpdate.newLatLngBounds(
        bounds, 60)); // 50 is padding (adjust as needed)
  }

  Future<void> calculateDistanceApi() async {
    try {
      final originLatLng = powerSearchModel?.currentLatLng;
      print("cehk all lan lng ${originLatLng}");

      if (originLatLng == null) {
        print('Origin is null. Skipping distance calculation.');
        return;
      }

      if (stateList.isEmpty) {
        print('No destinations in stateList.');
        return;
      }

      //     powerSearchModel!.currentLatLng=LatLng(27.664827, -81.515754);
     // final String origin = '27.664827,-81.515754';
      final String origin = '${originLatLng.latitude},${originLatLng.longitude}';

      print("cehk all lan lng ${origin}");

      // Build destination strings and keep indices
      final List<String> destStrings = List.generate(
        stateList.length,
            (i) => '${stateList[i].latitude},${stateList[i].longitude}',
      );

      // Batch into chunks; works even if length < 25 (it will create 1 small chunk)
      const int maxDestPerRequest = 25;

      // Concurrency level: tune between 3–8; higher may hit OVER_QUERY_LIMIT
      const int concurrency = 5;

      final List<List<int>> indexChunks = [];
      for (int i = 0; i < destStrings.length; i += maxDestPerRequest) {
        final int end = min(i + maxDestPerRequest, destStrings.length);
        indexChunks.add(List<int>.generate(end - i, (k) => i + k));
      }

      Future<void> fetchChunk(List<int> indices) async {
        if (indices.isEmpty) return;

        final String destinationsParam =
        indices.map((i) => destStrings[i]).join('|');

        final Uri url = Uri.parse(
          'https://maps.googleapis.com/maps/api/distancematrix/json'
              '?origins=$origin'
              '&destinations=$destinationsParam'
              '&key=',
        );

        final http.Response response = await http.get(url);
        if (response.statusCode != 200) {
          print('Distance Matrix HTTP error: ${response.statusCode} ${response.reasonPhrase}');
          return;
        }

        final Map<String, dynamic> body = jsonDecode(response.body) as Map<String, dynamic>;
        final String apiStatus = (body['status'] as String?) ?? 'UNKNOWN_ERROR';
        if (apiStatus != 'OK') {
          print('Distance Matrix API status: $apiStatus ${body['error_message'] ?? ''}');
          return;
        }

        final List rows = body['rows'] as List? ?? const [];
        if (rows.isEmpty) {
          print('Distance Matrix response has no rows.');
          return;
        }

        final List elements = (rows.first as Map<String, dynamic>)['elements'] as List? ?? const [];
        for (int k = 0; k < elements.length && k < indices.length; k++) {
          final int destIndex = indices[k];
          final Map<String, dynamic> el = elements[k] as Map<String, dynamic>;
          final String elStatus = (el['status'] as String?) ?? 'UNKNOWN_ERROR';
          if (elStatus == 'OK' && el['distance'] != null) {
            final num meters = (el['distance']['value'] as num);
            final double miles = meters.toDouble() / 1609.34;
            stateList[destIndex].distancetxt = '${miles.toStringAsFixed(1)}mi';
          } else {
            stateList[destIndex].distancetxt =
            (stateList[destIndex].distancetxt?.isNotEmpty == true)
                ? stateList[destIndex].distancetxt
                : 'N/A';
            print('No distance for index $destIndex (status: $elStatus)');
          }
        }
      }

      // Execute with limited concurrency for speed
      int cursor = 0;
      while (cursor < indexChunks.length) {
        final int end = min(cursor + concurrency, indexChunks.length);
        final futures = <Future<void>>[];
        for (int i = cursor; i < end; i++) {
          futures.add(fetchChunk(indexChunks[i]));
        }
        await Future.wait(futures);
        cursor = end;

        // Small delay to be gentle on QPS; adjust if you hit OVER_QUERY_LIMIT
        await Future.delayed(const Duration(milliseconds: 100));
      }

      print('Distance calculation completed for ${stateList.length} destinations.');
    } catch (e, st) {
      print('Exception in calculateDistanceApi: $e\n$st');
    }
  }

  showPumpMarkers({zoomCamera}) async {
    await generateIcons();
    if (powerSearchModel != null && powerSearchModel?.stateList != null) {
      Utils.showLoader();
      generateMarkers(powerSearchModel?.stateList ?? [],
          zoomCamera: zoomCamera ?? false);
    }
  }

  Future<void> generateMarkers(List<StateModel> list,
      {bool showPrice = true, bool zoomCamera = true}) async {


    showPrice=selectedOption.value == Strings.price;
    if(list.isEmpty){
      Utils.hideLoader();
    }
    if (selectedOption.value == Strings.price) {
      final token =true;
      final bool isLoggedIn = token != null && token.toString().isNotEmpty;

      print("check is logined $isLoggedIn");

      double? tryParseNum(dynamic value) {
        if (value == null) return null;
        return double.tryParse(value.toString());
      }

      // Logged-in parse: price -> loveStationDiscountPrice -> push to end
      double parseLoggedIn(dynamic price, dynamic loveStationDiscountPrice) {
        final p = tryParseNum(price);
        if (p != null) return p;

        final d = tryParseNum(loveStationDiscountPrice);
        return d ?? double.infinity; // unknown/non-numeric to the end
      }

      // Guest parse: normalFuelPrice -> loveStationCausalPrice -> push to end
      double parseGuest(dynamic normalFuelPrice, dynamic loveStationCausalPrice) {
        final p = tryParseNum(normalFuelPrice);
        if (p != null) return p;

        final f = tryParseNum(loveStationCausalPrice);
        return f ?? double.infinity; // unknown/non-numeric to the end
      }

      list.sort((a, b) {
        if (isLoggedIn) {
          final double aVal = parseLoggedIn(a.price, a.loveStationdiscountPrice);
          final double bVal = parseLoggedIn(b.price, b.loveStationdiscountPrice);
          return aVal.compareTo(bVal); // ascending
        } else {
          final double aVal = parseGuest(a.normalFuelPrice, a.loveStationCausalPrice);
          final double bVal = parseGuest(b.normalFuelPrice, b.loveStationCausalPrice);
          return aVal.compareTo(bVal); // ascending
        }
      });
    } else {
      // filename: safe_distance_sort.dart

      list.sort((a, b) {
        double safeParseMiles(String? s) {
          if (s == null) return double.infinity; // push missing to end
          final cleaned = s.replaceAll('mi', '').trim();
          // Return Infinity for non-numeric values (e.g., "N/A")
          final parsed = double.tryParse(cleaned);
          return parsed ?? double.infinity;
        }

        final numA = safeParseMiles(a.distancetxt);
        final numB = safeParseMiles(b.distancetxt);

        return numA.compareTo(numB); // Ascending: smallest distance first
      });

    }

    if( mapShow.isFalse){

      isLoading.value=false;
      isLoading.refresh();
      Get.forceAppUpdate();

      int? length = list.length ?? 0;

      if (isTopTenSelected.isTrue) {
        if (length >= 10) {
          mapTileList?.value = list.take(10).toList();
        }
      } else {
        mapTileList?.value = list;
      }

      mapTileList?.refresh();

      Utils.hideLoader();
      return;
    }


    int? length = list.length ?? 0;

    if (isTopTenSelected.isTrue) {
      if (length >= 10) {
        mapTileList?.value = list.take(10).toList();
      }
    } else {
      mapTileList?.value = list;
    }

    mapTileList?.refresh();

    // Get.to(MapListTileView(
    //   stateList: mlist,
    // ));

    BitmapDescriptor? customIconWithPrice;
    int i = 0;

    try {
      markers.clear(); // Clear previous markers if needed



      List<StateModel> filteredList=await Utils.filterUSLandStates(mapTileList??[]);
   //   List<StateModel> removedList = await Utils.removedUSLandStates(mapTileList ?? []);
      debugPrint("Cechj list length removed  ${filteredList.length} ${mapTileList?.length}");
      for (StateModel element in filteredList??[]) {
        i = i + 1;
        if (showPrice) {
          customIconWithPrice = element.priceBitmapDescriptor;
        } else {
          customIconWithPrice =element?.distanceBitmapDescriptor;
        }

        print("Location: ${element.locationNm}, LatLng: ${element.latitude}, ${element.longitude}");

        markers.add(
          Marker(
            markerId: MarkerId("${i}_${DateTime.now().millisecondsSinceEpoch}"),
            position: LatLng(element.latitude ?? 0.0, element.longitude ?? 0.0),
            infoWindow: InfoWindow(
              title: element.locationNm ?? "",
            ),
            onTap: () {
              isTabbed.value = true;
              selectedStateModel.value = element;
              selectedStateModel.refresh();
              isTabbed.refresh();
              print("Tapped marker: ${element.locationNm}");
            },
            icon: customIconWithPrice!,
          ),
        );
      }
      markers;
      if (zoomCamera && filteredList.isNotEmpty) {
        double? minLat = filteredList.first.latitude ?? 0.0;
        double? maxLat = filteredList.first.latitude ?? 0.0;
        double? minLng = filteredList.first.longitude ?? 0.0;
        double? maxLng = filteredList.first.longitude ?? 0.0;

        for (var item in filteredList) {
          if ((item.latitude ?? 0.0) < minLat!) minLat = item.latitude ?? 0.0;
          if ((item.latitude ?? 0.0) > maxLat!) maxLat = item.latitude ?? 0.0;
          if ((item.longitude ?? 0.0) < minLng!) minLng = item.longitude ?? 0.0;
          if ((item.longitude ?? 0.0) > maxLng!) maxLng = item.longitude ?? 0.0;
        }

        LatLng southwest = LatLng(minLat ?? 0.0, minLng ?? 0.0);
        LatLng northeast = LatLng(maxLat ?? 0.0, maxLng ?? 0.0);
        LatLngBounds bounds =
            LatLngBounds(southwest: southwest, northeast: northeast);

        try {
          // Add delay to ensure map is ready
          await Future.delayed(const Duration(milliseconds: 300));

          CameraUpdate cameraUpdate = CameraUpdate.newLatLngBounds(bounds, 80); // padding
          await mapController?.animateCamera(cameraUpdate);
        } catch (e) {
          print("Camera bounds error: $e");
        }
      }

      Utils.hideLoader();
      Get.forceAppUpdate();
    } catch (e) {
      Utils.hideLoader();
      print("Exception in generateMarkers: $e");
    }
  }

  void drawRoute(routeCoordinates) {
    double startLat = powerSearchModel?.currentLatLng?.latitude ?? 0.0;
    double endLat = powerSearchModel?.currentLatLng?.latitude ?? 0.0;
    ;

    // Filter the LatLng list based on latitude
    List<LatLng> filteredCoordinates = routeCoordinates
        .where(
            (coord) => coord.latitude >= startLat && coord.latitude <= endLat)
        .toList();

    // Print the filtered LatLng list
    print(filteredCoordinates);

    if (routeCoordinates.isNotEmpty) {
      polylines.add(
        Polyline(
          polylineId: PolylineId('route1'),
          points: routeCoordinates,
          color: Colors.red, // Set the route color
          width: 2, // Width of the route line
        ),
      );
    }
  }

  void fitPolylineInMap() {
    if (polylines.isNotEmpty) {
      // Extract points from the polyline
      final points = polylines.first.points;

      // Initialize LatLngBounds
      LatLngBounds bounds;

      if (points.length == 1) {
        // If only one point, use it as the center
        bounds = LatLngBounds(
          southwest: points.first,
          northeast: points.first,
        );
      } else {
        // Calculate bounds
        bounds = LatLngBounds(
          southwest: LatLng(
            points.map((e) => e.latitude).reduce((a, b) => a < b ? a : b),
            points.map((e) => e.longitude).reduce((a, b) => a < b ? a : b),
          ),
          northeast: LatLng(
            points.map((e) => e.latitude).reduce((a, b) => a > b ? a : b),
            points.map((e) => e.longitude).reduce((a, b) => a > b ? a : b),
          ),
        );
      }

      // Update the camera to fit the bounds
      mapController?.animateCamera(
        CameraUpdate.newLatLngBounds(bounds, 195), // Padding (in pixels)
      );
    }
  }

  double calculateDistance(var lat, var lag) {
    double distanceInMeters = Geolocator.distanceBetween(
        Utils.currentLatitude ?? 0.0, Utils.currentLongitude ?? 0.0, lat, lag);
    double distanceInKilometers = distanceInMeters / 1000;
    double roundedDistance = double.parse(distanceInKilometers.toStringAsFixed(1));
    print("Distance in kilometers: $roundedDistance");
    return roundedDistance;
  }

  @override
  void onClose() {
    // TODO: implement onClose
    print("onClosed");
    mapController?.dispose();
    print("check ma controller is cxlose ${mapController}");
    super.onClose();
  }

  @override
  void dispose() {
    // TODO: implement dispose
    print("dispose");
    mapController?.dispose();
    super.dispose();
  }

  Future<void> getDirectionPolyLines(LatLng? destinationLatLng,
      String? endPointName, String statePointName) async {
    if (Utils.currentLongitude == 0.0 && Utils.currentLatitude == 0.0) {
      Position position = await _determinePosition();
      if (position.longitude == 0.0 && position.latitude == 0.0) {
        return;
      }
      Utils.currentLatitude = position.latitude;
      Utils.currentLongitude = position.longitude;

      return;
    }

    Utils.currentLatitude;
    //  currentLat = 43.0431;
    //   currentLng = -70.8182;
    initialLocation.value = LatLng(Utils.currentLatitude ?? 0.0, Utils.currentLongitude ?? 0.0);
    // initialLocation.value = LatLng(43.0431?? 0.0, -70.8182 ?? 0.0);
    initialLocation.refresh();
    Utils.showLoader();
    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?'
        'origin=${initialLocation.value.latitude},${initialLocation.value.longitude}'
        '&destination=${destinationLatLng!.latitude},${destinationLatLng!.longitude}'
        '&mode=driving'
        '&departure_time=now'
        '&traffic_model=best_guess'

      );

      final response = await http.get(url);
      Utils.hideLoader();

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'] as List;

        if (routes.isNotEmpty) {
          List<LatLng> allPoints = []; // To store all points

          // Iterate over legs
          final legs = routes[0]['legs'] as List;
          for (var leg in legs) {
            // Iterate over steps in each leg
            final steps = leg['steps'] as List;
            for (var step in steps) {
              // Extract encoded polyline for each step
              final polylinePoints = step['polyline']['points'];
              final decodedPoints = Utils().decodePolyline(polylinePoints);
              allPoints.addAll(decodedPoints);
            }
          }

          // Clear previous plylines before adding the new one
          directionPolylines.clear();
          directionPolylines.add(Polyline(
            polylineId: const PolylineId('route'),
            visible: true,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
            points: allPoints,
            color: Colors.blue,
            width: 5,
          ));
          directionPolylines.refresh();
          Get.forceAppUpdate();
          // Adjust the camera to zoom on the polyline
          if (directionMapController != null && allPoints.isNotEmpty) {
            zoomToDirectionPolylineBounds(
                allPoints); // Adjust the zoom level without animation
          }

          // Clear old markers and add new ones
          directionMarkers.clear();
          await generateIcons();
          directionMarkers.add(Marker(
            markerId: const MarkerId('start'),
            position: initialLocation.value,
            icon: startIcon!,
            infoWindow: InfoWindow(title: statePointName ?? ""),
          ));

          directionMarkers.add(Marker(
            markerId: const MarkerId('end'),
            position: destinationLatLng,
            icon: endIcon!,
            infoWindow: InfoWindow(title: endPointName ?? ""),
          ));
          directionMarkers?.length;
          Get.forceAppUpdate();
        } else {
          Utils.hideLoader();
          Utils.showToast(message: "");
        }
      } else {
        print("Error: ${response.body}");
        Utils.hideLoader();
        Utils.showToast(message:"");
      }
    } catch (e) {
      Utils.hideLoader();

      print("Exception in createPolyline: $e");
    }
  }

  // Function to zoom to the bounds of the polyline without animation
  void zoomToDirectionPolylineBounds(List<LatLng> polylinePoints) {
    if (polylinePoints.isEmpty) return;

    double minLat = polylinePoints[0].latitude;
    double maxLat = polylinePoints[0].latitude;
    double minLng = polylinePoints[0].longitude;
    double maxLng = polylinePoints[0].longitude;

    // Find the min/max latitudes and longitudes
    for (LatLng point in polylinePoints) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    // Create LatLngBounds to zoom the camera to fit the polyline
    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    // Move the camera to fit the bounds (no animation)
    directionMapController?.moveCamera(CameraUpdate.newLatLngBounds(
        bounds, 50)); // 50 is padding (adjust as needed)
  }

  Future<Position> _determinePosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      Utils.showToast(message: "");
      // Location services are not enabled, request user to enable them
      return Future.error("permissionsServices");
    }

    // Check location permissions
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        // Permissions are denied, return error
        Utils.showToast(message: "permissionsDenied");
        return Future.error("permissionsDenied");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      // Permissions are denied forever, handle accordingly
      Utils.showToast(message: "locPermanentlyDenied");
      return Future.error("locPermanentlyDenied");
    }

    // When permissions are granted, get the current location
    return await Geolocator.getCurrentPosition();
  }
}
