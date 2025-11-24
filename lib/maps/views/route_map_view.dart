import 'dart:io';
import 'package:get/get_state_manager/src/simple/get_view.dart';

import '../../export.dart';
import '../../models/state_model.dart';
import '../controller/map_view_controller.dart';

class RouteMapView extends GetView<MapViewController> {
  RouteMapView({super.key}) {
    SchedulerBinding.instance.addPostFrameCallback((timeStamp) {
      controller.powerSearchModel = Get.arguments;
      controller.stateList.value = controller.powerSearchModel?.stateList as List<StateModel>;

    });
  }

  @override
  Widget build(BuildContext context) {

    return Obx(
      () => controller.stateList.isNotEmpty
          ? PopScope(
              canPop: true,
              onPopInvoked: (didPop) async {
             //   if (Get.isRegistered<MapViewController>()) {
             //     await Get.delete<MapViewController>(force: true);
            //    }
                Get.back();
              },
              child: Obx(
                () => Scaffold(
                  floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
                  backgroundColor: controller.mapShow.isTrue
                      ? Colors.transparent
                      : Colors.white,
                  body: mapViewWidget,
                ),
              ),
            ):SizedBox()

    );
  }


  Widget get mapViewWidget => Stack(
        children: [
          GoogleMap(
            liteModeEnabled: false,
            myLocationEnabled: true,
            zoomControlsEnabled: false,
            trafficEnabled: false,
            myLocationButtonEnabled: Platform.isAndroid ? false : true,
            initialCameraPosition: CameraPosition(
              target: controller.initialLocation.value,
              zoom: 10,
            ),
            onMapCreated: (mapController) {
              controller.mapController = mapController;
              controller.update();

            },
            polylines: controller.polylines,
            markers: controller.markers,
          ),
          Column(
            children: [
              SizedBox(
                height: MediaQuery.of(Get.context!).padding.top + 70,
              ),

            ],
          )
        ],
      );


 }
