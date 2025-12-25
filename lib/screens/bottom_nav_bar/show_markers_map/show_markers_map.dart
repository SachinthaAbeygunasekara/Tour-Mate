import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/common_data.dart';
import '../../../cloud_service/local_storage.dart';
import '../../../cloud_service/notification_service.dart';
import '../../../cloud_service/push_service.dart';
import '../../../models/Trip/trip_detail_data.dart';
import '../../../models/all_student_data.dart';
import '../../../models/response/trip_user_response.dart';
import '../../../services/Trip/trip_data_service.dart';
import '../../../utils/enums.dart';
import '../../../utils/toast_widget.dart';
import '../../../widgets/bottom_sheet/bottom_sheet.dart';
import '../../../widgets/common/base_view.dart';
import '../../../widgets/common/common_button.dart';
import '../../../widgets/common/common_text_widgets.dart';
import '../../../widgets/common_app_bar.dart';
import '../../../widgets/page_loading_widget.dart';
import '../../trip_views/trip_detail_view.dart';
import 'package:http/http.dart' as http;

class ShowMarkersMapView extends BaseView {
  bool? isShareLiveLocation;

  ShowMarkersMapView({super.key, this.isShareLiveLocation});

  @override
  _ShowMarkersMapState createState() => _ShowMarkersMapState();
}

class _ShowMarkersMapState extends BaseViewState<ShowMarkersMapView> {
  Set<Polyline> _polylines = {};
  List<LatLng> _places = [];
  List<String> placeIdList = [];
  BitmapDescriptor? locationIcon;
  late StartLocation _liveLocation;
  Timer? _timer;
  LocalDataSource _appSharedData = LocalDataSource();
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  @override
  void dispose() {
    timerCancel();
    super.dispose();
  }

  List<LatLng> getLocationsFromPlaces(List<PlaceDetails>? places) {
    List<LatLng> locations = [];
    if (places != null) {
      for (PlaceDetails place in places) {
        if (place.lat != null && place.lng != null) {
          double latitude = double.parse(place.lat!);
          double longitude = double.parse(place.lng!);
          locations.add(LatLng(latitude, longitude));
        }
      }
    }
    return locations;
  }

  String constructDirectionsUrl(
      LatLng origin, LatLng destination, List<String> placeIds, String apiKey) {
    String waypoints = "";

    for (int i = 0; i < placeIds.length; i++) {
      waypoints += "via:place_id:${placeIds[i]}|";
    }

    if (waypoints.isNotEmpty) {
      waypoints = waypoints.substring(0, waypoints.length - 1);
    }

    String url = "https://maps.googleapis.com/maps/api/directions/json?"
        "origin=${origin.latitude},${origin.longitude}&"
        "destination=${destination.latitude},${destination.longitude}&"
        "waypoints=${waypoints}&"
        "mode=driving&"
        "key=$apiKey";
    return url;
  }

  Future<List<LatLng>> getPolylineCoordinates(
      LatLng origin, LatLng destination) async {
    String apiKey = "${AppCommonData.MAP_API_KEY}";

    String url =
        constructDirectionsUrl(origin, destination, placeIdList, apiKey);
    log("PUSH TOKEN ######################################################### $url");

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = json.decode(response.body);

      if (data['routes'].isNotEmpty) {
        final List<LatLng> coordinates = [];
        final List<dynamic> legs = data['routes'][0]['legs'];

        for (var leg in legs) {
          final List<dynamic> steps = leg['steps'];
          for (var step in steps) {
            final List<int> points = step['polyline']['points'].codeUnits;
            List<LatLng> decodedPoints = _decodePolyline(points);
            coordinates.addAll(decodedPoints);
          }
        }
        return coordinates;
      } else {
        print('No routes found.');
        return [];
      }
    } else {
      print('Error fetching data: ${response.statusCode}');
      return [];
    }
  }

  static List<LatLng> _decodePolyline(List<int> encodedPoints) {
    int index = 0;
    int len = encodedPoints.length;
    List<LatLng> poly = [];
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      var shift = 0;
      int result = 0;
      do {
        b = encodedPoints[index++] - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encodedPoints[index++] - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      LatLng p = LatLng((lat / 1E5).toDouble(), (lng / 1E5).toDouble());
      poly.add(p);
    }

    return poly;
  }

  void _getPolylineCoordinates(TripDetails? tripDetails) async {
    List<LatLng> coordinates = [];

    LatLng origin = LatLng(double.parse(tripDetails?.startLocation?.lat ?? ""),
        double.parse(tripDetails?.startLocation?.lng ?? ""));
    LatLng destination = _places.last;

    List<LatLng> polylineCoords =
        await getPolylineCoordinates(origin, destination);
    coordinates.addAll(polylineCoords);

    setState(() {
      _polylines.add(
        Polyline(
          polylineId: PolylineId('route'),
          color: AppColors.primaryBackgroundColor,
          width: 5,
          points: coordinates,
        ),
      );
    });
  }

  List<String> extractPlaceIds(List<PlaceDetails> places) {
    List<String> placeIds = [];
    for (PlaceDetails place in places) {
      if (place.id != null) {
        placeIds.add(place.id!);
      }
    }
    return placeIds;
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
        appBar: const CommonAppBar(
          title: "View All Places",
        ),
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Consumer<TripDataService>(
            builder: (_, tripDataService, __) {
              List<PlaceDetails> places = [];
              places = tripDataService.tripDetails?.places ?? [];
              List<PlaceDetails> placesWithStart = [];
              placesWithStart.addAll(places);
              placesWithStart.add(PlaceDetails(
                  id: "start",
                  placeName: "Start Location",
                  placeDesc: "Trip started from this location ",
                  lat: tripDataService.tripDetails?.startLocation?.lat,
                  lng: tripDataService.tripDetails?.startLocation?.lng));

              if (tripDataService.tripDetails?.status == "1") {
                placesWithStart.add(PlaceDetails(
                    id: "liveLocation",
                    placeName: "Teacher Trip Location",
                    placeDesc:
                        "This live location tracker allows parents and school administrators to see the real-time location of teachers during school trips for added safety and peace of mind.",
                    lat: tripDataService.tripDetails?.liveLocation?.lat,
                    lng: tripDataService.tripDetails?.liveLocation?.lng));
              }

              return tripDataService.isLoading
                  ? Center(child: PageLoadingWidget())
                  : Stack(
                      children: [
                        GoogleMap(
                          zoomControlsEnabled: false,
                          polylines: _polylines,
                          myLocationEnabled: true,
                          myLocationButtonEnabled: false,
                          initialCameraPosition:
                              tripDataService.tripDetails?.status == "1" &&
                                      tripDataService
                                              .tripDetails?.liveLocation?.lat
                                              ?.trim() !=
                                          ""
                                  ? CameraPosition(
                                      target: LatLng(
                                          double.parse(tripDataService
                                                  .tripDetails
                                                  ?.liveLocation
                                                  ?.lat ??
                                              ""),
                                          double.parse(tripDataService
                                                  .tripDetails
                                                  ?.liveLocation
                                                  ?.lng ??
                                              "")),
                                      zoom: 20,
                                    )
                                  : CameraPosition(
                                      target: LatLng(
                                          double.parse(places.first.lat ?? ""),
                                          double.parse(places.first.lng ?? "")),
                                      zoom: 20,
                                    ),
                          markers: placesWithStart
                              .map((place) {
                                return Marker(
                                  onTap: () {
                                    _showBottomSheetPlace(place);
                                  },
                                  icon: place.id == "liveLocation"
                                      ? (locationIcon ??
                                          BitmapDescriptor.defaultMarker)
                                      : BitmapDescriptor.defaultMarker,
                                  markerId: MarkerId(place.id ?? ""),
                                  position: place.lat?.trim() != ""
                                      ? LatLng(double.parse(place.lat ?? ""),
                                          double.parse(place.lng ?? ""))
                                      : LatLng(
                                          double.parse(places.first.lat ?? ""),
                                          double.parse(places.first.lng ?? "")),
                                );
                              })
                              .toList()
                              .toSet(),
                        ),
                        Visibility(
                          visible: _polylines.isEmpty &&
                              widget.isShareLiveLocation != true,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 2.w, vertical: 2.h),
                              child: CommonButton(
                                  buttonType: ButtonType.ENABLED,
                                  buttonLabel: "View Directions",
                                  width: MediaQuery.sizeOf(context).width,
                                  onTap: () {
                                    _setMapDirections(places, tripDataService);
                                    _setLiveTrackingIcon();
                                  }),
                            ),
                          ),
                        ),
                        Visibility(
                          visible: widget.isShareLiveLocation == true,
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 2.w, vertical: 2.h),
                              child: CommonButton(
                                  buttonType: ButtonType.ENABLED,
                                  buttonLabel:
                                      tripDataService.tripDetails?.status == "0"
                                          ? "Share Location"
                                          : "Stop Sharing Location",
                                  width: MediaQuery.sizeOf(context).width,
                                  onTap: tripDataService.tripDetails?.status ==
                                          "0"
                                      ? () {
                                          tripDataService.updateTripStatus(
                                              tripId: tripDataService
                                                  .tripDetails?.tripId,
                                              status: "1",
                                              onSuccess: () {},
                                              onFail: (error) {
                                                ToastUtils.showCustomToast(
                                                    context,
                                                    error,
                                                    ToastStatus.ERROR);
                                              });

                                          _setMapDirections(
                                              places, tripDataService);
                                          _setLiveTrackingIcon();
                                          _startLiveLocation(tripDataService);

                                          _sendNotificationToStart(
                                              tripDataService);
                                        }
                                      : () {
                                          timerCancel();
                                          tripDataService.updateTripStatus(
                                              tripId: tripDataService
                                                  .tripDetails?.tripId,
                                              status: "0",
                                              onSuccess: () {},
                                              onFail: (error) {
                                                ToastUtils.showCustomToast(
                                                    context,
                                                    error,
                                                    ToastStatus.ERROR);
                                              });
                                          _sendNotificationToStop(
                                              tripDataService);
                                        }),
                            ),
                          ),
                        ),
                      ],
                    );
            },
          ),
        ));
  }

  void timerCancel() {
    if (_timer != null && _timer!.isActive) {
      _timer?.cancel();
    }
  }

  void _setMapDirections(
      List<PlaceDetails> places, TripDataService tripDataService) {
    _places = getLocationsFromPlaces(places);

    List<String> placeIdListTe = extractPlaceIds(places);
    placeIdList = removeLastPlaceId(placeIdListTe);

    _getPolylineCoordinates(tripDataService.tripDetails);
  }

  void _showBottomSheetPlace(PlaceDetails place) {
    showModalBottomSheet(
        isScrollControlled: true,
        useRootNavigator: true,
        useSafeArea: true,
        context: context,
        barrierColor: AppColors.primaryBackgroundColor.withOpacity(0.5),
        backgroundColor: Colors.transparent,
        builder: (
          context,
        ) =>
            StatefulBuilder(
              builder: (context, changeState) {
                return GestureDetector(
                  onTap: () {
                    FocusScope.of(context).requestFocus(FocusNode());
                  },
                  child: BottomSheetBuilder(
                    isAttachmentSheet: true,
                    title: SubTitleWidget(
                      title: "About Location",
                      size: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    children: [
                      PlacesCardWidget(
                        placeTitle: place.placeName ?? "",
                        placeDesc: place.placeDesc ?? "",
                        imageUrl: place.placeUrl ?? "",
                        isVisibleIndex: false,
                        index: "",
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                    ],
                  ),
                );
              },
            )).then(
      (value) => setState(() {}),
    );
  }

  List<String> removeLastPlaceId(List<String> placeIdListTe) {
    if (placeIdListTe.isEmpty) {
      return [];
    }

    List<String> updatedList = List.from(placeIdListTe);
    updatedList.removeLast();
    return updatedList;
  }

  Future<void> _setLiveTrackingIcon() async {
    locationIcon = await BitmapDescriptor.asset(
      bitmapScaling: MapBitmapScaling.auto,
      width: 50,
      const ImageConfiguration(),
      'images/pngs/live_location.png',
    );
  }

  Future<void> _startLiveLocation(TripDataService tripDataService) async {
    _timer = Timer.periodic(const Duration(seconds: 2), (timer) async {
      try {
        bool currentPosition = await _getCurrentPosition();

        if (currentPosition == true) {
          await _updateLocation(_liveLocation, tripDataService);
        }
      } catch (e) {
        print('Error: $e');
      }
    });
  }

  Future<bool> _getCurrentPosition() async {
    bool hasPermission = await _handleLocationPermission();

    if (hasPermission) {
      Position position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _liveLocation = StartLocation(
            lat: position.latitude.toString(),
            lng: position.longitude.toString());

        log("LAT:${_liveLocation.lat}, LNG:${_liveLocation.lng}");
      });
      return true;
    } else {
      return false;
    }
  }

  Future<bool> _handleLocationPermission() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      ToastUtils.showCustomToast(
          context, "Location is Disable", ToastStatus.ERROR);
      return false;
    }
    permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        ToastUtils.showCustomToast(
            context, "Location permission is denied", ToastStatus.ERROR);
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      ToastUtils.showCustomToast(context,
          "Location permission is denied Permanently", ToastStatus.ERROR);
      return false;
    }
    return true;
  }

  _updateLocation(StartLocation position, TripDataService tripDataService) {
    tripDataService.updateTripLiveLocation(
      tripId: tripDataService.tripDetails?.tripId,
      liveLocation: StartLocationNew(lat: position.lat, lng: position.lng),
      onFail: (error) {
        ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
      },
    );
  }

  void _sendNotificationToStart(TripDataService tripDataProvider) {
    if (tripDataProvider.tripDetailsWithUser != null &&
        tripDataProvider.tripDetailsWithUser!.tripMembersDetails != null) {
      for (TripMembersDetail? tripMembersDetail
          in tripDataProvider.tripDetailsWithUser!.tripMembersDetails!) {
        if (tripMembersDetail?.id != _userData?.id) {
          PushNotificationService.pushNotificationToToken(
              userToken: tripMembersDetail?.token,
              title:
                  "${tripDataProvider.tripDetails?.title} Location Sharing Started",
              body:
                  "For the safety of all, live location tracking for teachers on this trip is now active. You can monitor their locations in real-time on TourMate");

          ///Notification for mother
          PushNotificationService.pushNotificationToTopic(
              topic: tripMembersDetail?.id,
              title:
                  "${tripDataProvider.tripDetails?.title} Location Sharing Started",
              body:
                  "Your child's live location is now being shared with you in the TourMate");
        }
      }
    }

    NotificationService.instance.showNotification(RemoteMessage(
      notification: RemoteNotification(
          android: AndroidNotification(
            channelId: AppCommonData.androidChannel,
          ),
          title:
              "${tripDataProvider.tripDetails?.title} Location Sharing Started",
          body:
              "Trip underway! Live location sharing has been activated for your convenience."),
    ));
  }

  void _sendNotificationToStop(TripDataService tripDataProvider) {
    if (tripDataProvider.tripDetailsWithUser != null &&
        tripDataProvider.tripDetailsWithUser!.tripMembersDetails != null) {
      for (TripMembersDetail? tripMembersDetail
          in tripDataProvider.tripDetailsWithUser!.tripMembersDetails!) {
        if (tripMembersDetail?.id != _userData?.id) {
          PushNotificationService.pushNotificationToToken(
              userToken: tripMembersDetail?.token,
              title:
                  "${tripDataProvider.tripDetails?.title} Location Sharing Stopped",
              body: "Live location sharing has been stopped");

          ///Notification for mother
          PushNotificationService.pushNotificationToTopic(
              topic: tripMembersDetail?.id,
              title:
                  "${tripDataProvider.tripDetails?.title} Location Sharing Stopped",
              body: "Your child's Live location sharing has been stopped");
        }
      }
    }

    NotificationService.instance.showNotification(RemoteMessage(
      notification: RemoteNotification(
          android: AndroidNotification(
            channelId: AppCommonData.androidChannel,
          ),
          title:
              "${tripDataProvider.tripDetails?.title} Location Sharing Stopped",
          body: "Live location sharing has been stopped"),
    ));
  }

  Future<void> _getUserData() async {
    if (mounted) {
      _userData = await _appSharedData.getUserData();
      setState(() {});
    }
  }
}
