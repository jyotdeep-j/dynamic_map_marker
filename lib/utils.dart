import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:direct_dialer/direct_dialer.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:ui' as ui;
import 'package:image/image.dart' as img;
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import 'package:trans_alliance_flutter/services/constants.dart';
import 'package:trans_alliance_flutter/services/storage_keys.dart';
import 'package:url_launcher/url_launcher.dart';

import '../main.dart';
import 'app_color.dart';
import 'export.dart';
import 'package:http/http.dart' as http;

import 'models/state_model.dart';

class Utils {
  static double? currentLatitude = 0.0;
  static double? currentLongitude = 0.0;
  static var businessCode = "";

  static showToast({message}) {
    if (message.toString().trim().isEmpty) {
      return;
    }
    if (message.toString().toLowerCase().contains("dio")) {
      return;
    }
    return Fluttertoast.showToast(
        msg: message,
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.TOP,
        textColor: Colors.white,
        fontSize: 14.sp);
    }

  static showLoader({msg}) {
    EasyLoading.instance
      ..displayDuration = const Duration(milliseconds: 2000)
      ..loadingStyle =
          EasyLoadingStyle.custom //This was missing in earlier code
      ..backgroundColor = AppColor.themeColor.withOpacity(0.9)
      ..indicatorColor = Colors.white
      ..indicatorType = EasyLoadingIndicatorType.ripple
      ..maskColor = AppColor.themeColor
      ..textColor = Colors.white
      ..textStyle = TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w500,
        fontSize: 14.sp,
      )
      ..dismissOnTap = false
      ..userInteractions = false;
    EasyLoading.show(status: msg ?? "Please wait");
  }

  static hideLoader() {
    EasyLoading.dismiss();
  }

  static hideKeyboard() {
    FocusScope.of(Get.context!).requestFocus(FocusNode());
  }

  Future<BitmapDescriptor> loadCustomMarker(String? marker,
      {String? price}) async {
    final ByteData backgroundData =
        await rootBundle.load(marker!);
    final img.Image backgroundImage =
        img.decodeImage(backgroundData.buffer.asUint8List())!;

    img.Image resizedBackground =
        img.copyResize(backgroundImage, width: 140, height: 200);

    String textPrice = price ?? "";

    // Use arial_24 for a medium-sized text
    final font = img.arial_24;

    // Approximate text width and height for centering
    int textWidth = textPrice.length * 14; // Approximate width
    int textHeight = 24; // Font height

    // Centering the text properly
    int textXPrice = (resizedBackground.width - textWidth) ~/ 2;
    int textYPrice = (resizedBackground.height - textHeight) ~/ 2 +
        35; // Adjusted for better positioning

    final int textColor = img.getColor(255, 255, 255); // White text
    final int shadowColor = img.getColor(0, 0, 0); // Black shadow

    void drawBoldText(img.Image image, String text, int x, int y, int color) {
      int boldOffset = 1; // Medium bold effect

      for (int dx = -boldOffset; dx <= boldOffset; dx++) {
        for (int dy = -boldOffset; dy <= boldOffset; dy++) {
          if (dx == 0 && dy == 0) continue;
          img.drawString(image, font, x + dx, y + dy, text, color: shadowColor);
        }
      }
      img.drawString(image, font, x, y, text, color: color);
    }

    drawBoldText(
        resizedBackground, textPrice, textXPrice, textYPrice, textColor);

    final List<int> finalBytes = img.encodePng(resizedBackground);
    return BitmapDescriptor.fromBytes(Uint8List.fromList(finalBytes));
  }

  Widget noDataFound() {
    return Center(
        child: Text(
      "No data found",
      style: TextStyle(fontSize: 18.sp, fontWeight: FontWeight.bold),
    ));
  }

  static String getFirstTwoLetters(String input) {
    if (input.isEmpty) return ""; // Return empty string if input is empty
    return input.length >= 2
        ? input.substring(0, 2)
        : input; // Return first 2 chars or full string if less
  }


  List<LatLng> decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0;
    int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      points.add(LatLng(lat / 1E5, lng / 1E5)); // Add the decoded LatLng point
    }
    return points;
  }

  Future<BitmapDescriptor> createCustomCircleIcon(Color fillColor) async {
    final pictureRecorder = ui.PictureRecorder();
    final canvas =
        Canvas(pictureRecorder, Rect.fromPoints(Offset(0, 0), Offset(50, 50)));

    final paintBorder = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5; // White border

    final paintFill = Paint()
      ..color = fillColor
      ..style = PaintingStyle.fill;

    // Draw the white border
    canvas.drawCircle(const Offset(25, 25), 20, paintBorder);
    // Draw the filled circle
    canvas.drawCircle(const Offset(25, 25), 20, paintFill);

    final picture = pictureRecorder.endRecording();
    final img = await picture.toImage(50, 50); // Create image from the canvas

    final byteData = await img.toByteData(format: ui.ImageByteFormat.png);
    final buffer = byteData!.buffer.asUint8List();

    return BitmapDescriptor.fromBytes(
        buffer); // Return the custom BitmapDescriptor
  }

  static Future<void> openGmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'sales@trans-alliance.com', // Ensure this is a valid email
    );

    print('Attempting to open email client with URI: $emailUri');

    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri, mode: LaunchMode.platformDefault);
    } else {
      print('Could not launch Gmail or another email client.');
      throw 'Could not launch Gmail';
    }
  }




  static List<StateModel> getLocationsWithinRadius(List<StateModel> locations,
      double currentLat, double currentLng, double radiusKm) {
    const double R = 6371; // Earth radius in km
    List<StateModel> filteredLocations = [];

    for (var location in locations) {
      if (location.latitude == null || location.longitude == null) {
        continue; // Skip locations with null lat or lng
      }

      double dLat = (location.latitude! - currentLat) * pi / 180;
      double dLon = (location.longitude! - currentLng) * pi / 180;

      double a = sin(dLat / 2) * sin(dLat / 2) +
          cos(currentLat * pi / 180) *
              cos(location.latitude! * pi / 180) *
              sin(dLon / 2) *
              sin(dLon / 2);

      double c = 2 * atan2(sqrt(a), sqrt(1 - a));
      double distance = R * c; // Distance in km

      if (distance <= radiusKm) {
        filteredLocations.add(location); // Add to list if within radius
      }
    }

    return filteredLocations;
  }

  static Future<void> openDialer(String phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      throw 'Invalid phone number';
    }

    // Ensure the number starts with +1
    if (!phoneNumber.startsWith('+1')) {
      phoneNumber = '+1$phoneNumber';
    }

    if (Platform.isAndroid) {
      final dialer = await DirectDialer.instance;

      await dialer.dial(phoneNumber);
      return;
    } else {
      final Uri uri = Uri.parse("tel:$phoneNumber");

      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $uri';
      }
    }
  }

  static Future<void> launchURL(String? driveUrl) async {
    final Uri url = Uri.parse(driveUrl ?? "");
    if (await canLaunchUrl(url)) {
      await launchUrl(url,
          mode: LaunchMode.externalApplication); // Opens in external browser
    } else {
      throw "Could not launch $driveUrl";
    }
  }

  static List<StateModel> getLocationsWithinTwoLalLng(
      List<StateModel> locations,
      double currentLat,
      double currentLng,
      double destinationLat,
      double destinationLng,
      double radiusKm) {
    const double R = 6371; // Earth radius in km (mean radius)
    List<StateModel> filteredLocations = [];

    // Convert currentLat and currentLng from degrees to radians
    double currentLatRad = currentLat * pi / 180;
    double currentLngRad = currentLng * pi / 180;

    // Convert destinationLat and destinationLng from degrees to radians
    double destinationLatRad = destinationLat * pi / 180;
    double destinationLngRad = destinationLng * pi / 180;

    for (var location in locations) {
      // Convert location's latitude and longitude from degrees to radians
      double locLatRad = location.latitude ?? 0.0 * pi / 180;
      double locLngRad = location.longitude ?? 0.0 * pi / 180;

      // Calculate the distance from the current location (Karnal)
      double dLatCurrent = locLatRad - currentLatRad;
      double dLonCurrent = locLngRad - currentLngRad;

      double aCurrent = sin(dLatCurrent / 2) * sin(dLatCurrent / 2) +
          cos(currentLatRad) *
              cos(locLatRad) *
              sin(dLonCurrent / 2) *
              sin(dLonCurrent / 2);
      double cCurrent = 2 * atan2(sqrt(aCurrent), sqrt(1 - aCurrent));
      double distanceFromCurrent = R * cCurrent;

      // Calculate the distance from the destination location (Yamuna Nagar)
      double dLatDest = locLatRad - destinationLatRad;
      double dLonDest = locLngRad - destinationLngRad;

      double aDest = sin(dLatDest / 2) * sin(dLatDest / 2) +
          cos(destinationLatRad) *
              cos(locLatRad) *
              sin(dLonDest / 2) *
              sin(dLonDest / 2);
      double cDest = 2 * atan2(sqrt(aDest), sqrt(1 - aDest));
      double distanceFromDestination = R * cDest;

      // If the location is within the radius of both Karnal and Yamuna Nagar, add it to the list
      if (distanceFromCurrent <= radiusKm &&
          distanceFromDestination <= radiusKm) {
        filteredLocations.add(location);
      }
    }
    print("list length ${filteredLocations?.length}");

    return filteredLocations;
  }

  static Future<String?> getStateFromLatLng(LatLng latLng) async {
    final url = Uri.parse(
      '${Constants.getNearestState}?latlng=${latLng.latitude},${latLng.longitude}&key=${Constants.mapKey}',
    );

    final response = await http.get(url);
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'OK') {
        for (var result in data['results']) {
          for (var component in result['address_components']) {
            if (component['types'].contains('administrative_area_level_1')) {
              print("check all sates level ${component['long_name']}");
              print("check all sates level ${component['short_name']}");
              return component['short_name']; // State name
            }
          }
        }
      }
    }
    return null;
  }

  static Future<bool> hasInternetConnection() async {
    var connectivityResult = await Connectivity().checkConnectivity();

    if (connectivityResult == ConnectivityResult.none) {
      return false; // No connection
    }

    // Additional check for actual internet access
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  static Future<bool?> checkConnection() async {
    bool isConnected = await hasInternetConnection();
    if (!isConnected) {
      Utils.showToast(message: "No internet connection");
    } else {
      print("Connected to the Internet");
    }
    return isConnected;
  }






  static Widget offPrice(String discountText) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 5.w),
      decoration: BoxDecoration(
        color: AppColor.redColors,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '${discountText}',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 12.sp,
            ),
          ),
          Text(
            '/gal',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: 10.sp,
            ),
          ),
        ],
      ),
    );
  }

  static int? parseToInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      return int.tryParse(value) ?? double.tryParse(value)?.toInt();
    }
    return null;
  }

  static bool isUSLandCoordinate(double? lat, double? lon) {
    if (lat == null || lon == null) return false;

    // Lower 48 states bounding box
    if (lat >= 24.5 && lat <= 49.5 && lon >= -125 && lon <= -66.5) {
      // Exclude Great Lakes (approximate bounding boxes)
      if ((lat >= 41.0 && lat <= 46.0 && lon >= -92.0 && lon <= -76.0)) {
        return false; // In Great Lakes region
      }
      return true;
    }
    // Alaska
    if (lat >= 51 && lat <= 71 && lon >= -179 && lon <= -129) {
      return true;
    }
    // Hawaii
    if (lat >= 18.5 && lat <= 22.5 && lon >= -160.5 && lon <= -154.5) {
      return true;
    }
    return false;
  }

  static Future<List<StateModel>> filterUSLandStates(
      List<StateModel> states) async {
    return states
        .where((state) => isUSLandCoordinate(state.latitude, state.longitude))
        .toList();
  }

  static Future<List<StateModel>> removedUSLandStates(
      List<StateModel> states) async {
    return states
        .where((state) => !isUSLandCoordinate(state.latitude, state.longitude))
        .toList();
  }


  static String dateFormat(String? data) {
    DateTime dt;

    // If date is null or empty, use current local date/time
    if (data == null || data.trim().isEmpty) {
      dt = DateTime.now();
    } else {
      final trimmed = data.trim();

      // First try native parser (handles both "YYYY-MM-DD" and "YYYY-MM-DD HH:mm:ss")
      DateTime? parsed = DateTime.tryParse(trimmed);

      // Fallback manual parse if needed
      if (parsed == null) {
        final parts = trimmed.split(' ');
        // Accept either "date" or "date time"
        final dateStr = parts.isNotEmpty ? parts[0] : "";
        final timeStr = parts.length > 1 ? parts[1] : null;

        final dateParts = dateStr.split('-'); // [YYYY, MM, DD]
        if (dateParts.length != 3) {
          // fallback to now if invalid
          dt = DateTime.now();
        } else {
          final year = int.tryParse(dateParts[0]);
          final month = int.tryParse(dateParts[1]);
          final day = int.tryParse(dateParts[2]);
          if (year == null || month == null || day == null) {
            dt = DateTime.now();
          } else {
            int hour = 0, minute = 0, second = 0;
            if (timeStr != null && timeStr.isNotEmpty) {
              final timeParts = timeStr.split(':'); // [HH, mm, ss]
              if (timeParts.length != 3) {
                dt = DateTime.now();
              } else {
                final h = int.tryParse(timeParts[0]);
                final m = int.tryParse(timeParts[1]);
                final s = int.tryParse(timeParts[2]);
                if (h == null || m == null || s == null) {
                  dt = DateTime.now();
                } else {
                  hour = h;
                  minute = m;
                  second = s;
                }
              }
            }

            // Use DateTime.utc to avoid local DST/timezone shifts if only date provided.
            parsed = DateTime.utc(year, month, day, hour, minute, second);

            // Guard against invalid calendar dates (e.g., month=13 or day=32)
            if (parsed.year != year || parsed.month != month || parsed.day != day) {
              dt = DateTime.now();
            } else {
              dt = parsed;
            }
          }
        }
      } else {
        dt = parsed;
      }
    }

    // Format to "MMM dd, yyyy" (e.g., "Oct 07, 2025")
    // If you require no space after comma ("Oct 07,2025"), change the pattern to 'MMM dd,yyyy'
    return DateFormat('MMM dd, yyyy').format(dt.isUtc ? dt.toLocal() : dt);
  }
// utils/number_utils.dart

  /// Converts a String or num to double. Returns null if parsing fails.
  static double? _toDoubleOrNull(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    if (value is String) {
      final trimmed = value.trim();
      if (trimmed.isEmpty) return null;

      // Remove commas and common currency symbols
      final sanitized = trimmed
          .replaceAll(RegExp(r'[,\s]'), '')
          .replaceAll(RegExp(r'[₹$€£]'), '');

      return double.tryParse(sanitized);
    }
    return null;
  }

  /// Subtracts `b` from `a`. Both can be String or double.
  /// Example: subtract(4.799, 4.437) => 0.362
  static  double subtract(dynamic a, dynamic b) {
    final da = _toDoubleOrNull(a);
    final db = _toDoubleOrNull(b);

    if (da == null) {
      throw ArgumentError('Invalid first value: must be a number or numeric string.');
    }
    if (db == null) {
      throw ArgumentError('Invalid second value: must be a number or numeric string.');
    }

    return da - db;
  }


}
