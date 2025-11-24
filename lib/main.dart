import 'dart:async';
import 'dart:io';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:upgrader/upgrader.dart';


Completer<GoogleMapController> googleMapController = Completer();
final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

var loveStationDiscountPrice=120;

Future<void> main() async {

  WidgetsFlutterBinding.ensureInitialized();
  runApp(MyApp());



}

class MyApp extends StatelessWidget {
  MyApp({super.key});


  final GlobalKey<OverlayState> overlayKey = GlobalKey<OverlayState>();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(


      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,

      ),
      darkTheme: ThemeData(
        brightness: Brightness.light,
      ),
      initialRoute: "mapView",
      builder: (context, child) {
        return GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus(); // Hide keyboard on tap
          },
          child: EasyLoading.init()(context, child), // Keep EasyLoading
        );
      },
    );
  }
}
