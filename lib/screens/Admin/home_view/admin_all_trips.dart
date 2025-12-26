import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/response/trip_user_response.dart';
import 'package:tourmate/screens/Admin/home_view/add_new_trip_view.dart';
import 'package:tourmate/screens/common_screens/trip_list_view.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_images.dart';
import 'package:tourmate/utils/navigation_route.dart';

import '../../../models/Trip/trip_detail_data.dart';
import '../../../models/response/geo_code_response.dart';
import '../../../services/Trip/trip_data_service.dart';
import '../../../utils/common_data.dart';
import '../../../utils/enums.dart';
import '../../../utils/toast_widget.dart';
import '../../../widgets/bottom_sheet/bottom_sheet.dart';
import '../../../widgets/common/base_view.dart';
import '../../../widgets/common/common_button.dart';
import '../../../widgets/common/common_text_widgets.dart';
import '../../../widgets/common_app_bar.dart';
import '../../../widgets/page_loading_widget.dart';

class AdminAllTripsView extends BaseView {
  const AdminAllTripsView({super.key});

  @override
  _AdminAllTripsState createState() => _AdminAllTripsState();
}

class _AdminAllTripsState extends BaseViewState<AdminAllTripsView>
    with TickerProviderStateMixin {
  List<Tab> tabs = <Tab>[
    const Tab(text: 'Past'),
    const Tab(text: 'Ongoing'),
    const Tab(text: 'Scheduled'),
  ];
  late final TabController tabController =
      TabController(length: tabs.length, vsync: this);

  @override
  void initState() {
    setState(() {
      tabController.animateTo(1);
    });
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(
        title: "All Trips",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<TripDataService>(
          builder: (_, tripDataService, __) {
            tripDataService.tripDetailsList?.sort((a, b) {
              final aStartDate = DateTime.parse(a.startDate!);
              final bStartDate = DateTime.parse(b.startDate!);
              return bStartDate.compareTo(aStartDate); // Descending order
            });
            tripDataService.tripDetailsListPast?.sort((a, b) {
              final aStartDate = DateTime.parse(a.startDate!);
              final bStartDate = DateTime.parse(b.startDate!);
              return bStartDate.compareTo(aStartDate); // Descending order
            });
            tripDataService.tripDetailsListCurrent?.sort((a, b) {
              final aStartDate = DateTime.parse(a.startDate!);
              final bStartDate = DateTime.parse(b.startDate!);
              return bStartDate.compareTo(aStartDate); // Descending order
            });
            tripDataService.tripDetailsListFuture?.sort((a, b) {
              final aStartDate = DateTime.parse(a.startDate!);
              final bStartDate = DateTime.parse(b.startDate!);
              return bStartDate.compareTo(aStartDate); // Descending order
            });
            return tripDataService.isLoading
                ? Stack(
                    children: [
                      Positioned(
                        bottom: 0,
                        child: PageLoadingWidget(
                          pageLoading: AppImages.walking,
                        ),
                      ),
                      Align(
                          alignment: Alignment.center,
                          child: PageLoadingWidget()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 1.h,
                      ),
                      Expanded(
                        child: FilterTripListView(
                          userId: "",
                          tabController: tabController,
                          tripDetailsListPast:
                              tripDataService.tripDetailsListPast,
                          tripDetailsListCurrent:
                              tripDataService.tripDetailsListCurrent,
                          tripDetailsListFuture:
                              tripDataService.tripDetailsListFuture,
                          tabs: tabs,
                          onTapTripPast: (item) {
                            _callTripById(
                                tripDataService
                                    .tripDetailsListPast?[item].tripId,
                                tripDataService);
                          },
                          onTapTripCurrent: (item) {
                            _showBottomSheet(
                                tripDataService
                                    .tripDetailsListCurrent?[item].tripId,
                                tripDataService);
                          },
                          onTapTripFuture: (item) {
                            _showBottomSheet(
                                tripDataService
                                    .tripDetailsListFuture?[item].tripId,
                                tripDataService);
                          },
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  void _showBottomSheet(String? tripId, TripDataService tripDataService) {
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
                      title: "Actions",
                      size: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    children: [
                      CommonButton(
                        buttonLabel: "View Trip",
                        width: double.maxFinite,
                        onTap: () {
                          Navigator.pop(context);
                          tripDataService.fetchTripById(
                              tripId: tripId,
                              onFail: (error) {
                                ToastUtils.showCustomToast(
                                    context, error, ToastStatus.ERROR);
                              });
                          Navigator.pushNamed(context, Routes.TRIP_DETAIL_VIEW,
                              arguments: tripId);
                        },
                      ),
                      CommonButton(
                          buttonLabel: "Edit Trip",
                          width: double.maxFinite,
                          onTap: () async {
                            Navigator.pop(context);

                            await tripDataService.fetchTripDetailsWithUsers(
                                tripId: tripId,
                                onSuccess: () {},
                                onFail: (error) {
                                  ToastUtils.showCustomToast(
                                      context, error, ToastStatus.ERROR);
                                });

                            tripDataService.fetchTripById(
                                tripId: tripId,
                                onFail: (error) {
                                  ToastUtils.showCustomToast(
                                      context, error, ToastStatus.ERROR);
                                });

                            _setData(tripDataService);
                          }),
                    ],
                  ),
                );
              },
            )).then(
      (value) => setState(() {}),
    );
  }

  Future<void> _callTripById(
      String? tripId, TripDataService tripDataService) async {
    await tripDataService.fetchTripById(
        tripId: tripId,
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });
    Navigator.pushNamed(context, Routes.TRIP_DETAIL_VIEW, arguments: tripId);
  }

  Future<void> _setData(TripDataService tripDataService) async {
    PlaceDetails? placeDetails = await getPlace(tripDataService.tripDetails);
    if (placeDetails != null) {
      TripEditBean tripEditBean = TripEditBean(
          tripStatus: tripDataService.tripDetails?.tripStatus,
          liveLocation: tripDataService.tripDetails?.liveLocation,
          tripMembers: tripDataService.tripDetails?.tripMembers,
          tripId: tripDataService.tripDetails?.tripId,
          status: tripDataService.tripDetails?.status,
          specialNote: tripDataService.tripDetails?.specialNote,
          title: tripDataService.tripDetails?.title,
          desc: tripDataService.tripDetails?.description,
          imageUrl: tripDataService.tripDetails?.bannerUrl,
          places: tripDataService.tripDetails?.places,
          tripStartDate: tripDataService.tripDetails?.startDate,
          tripEndDate: tripDataService.tripDetails?.endDate,
          selectTeacher: _getTeacherDetails(
              tripDataService.tripDetails?.teacherId,
              tripDataService.tripDetailsWithUser?.tripMembersDetails),
          startPlace: placeDetails);

      Navigator.pushNamed(context, Routes.ADMIN_ADD_NEW_TRIP,
          arguments: tripEditBean);
    }
  }

  ImageDropDownOption? _getTeacherDetails(
      String? teacherId, List<TripMembersDetail>? trip) {
    if (trip != null && trip.isNotEmpty) {
      for (TripMembersDetail member in trip) {
        if (member.id == teacherId && member.newRegisterDetails != null) {
          ImageDropDownOption? selectTeacherDroDownValue = ImageDropDownOption(
              token: member.token,
              id: member.id,
              title:
                  "${member.newRegisterDetails?.firstName} ${member.newRegisterDetails?.lastName}",
              imageUrl: member.newRegisterDetails?.userImageUrl);

          return selectTeacherDroDownValue;
        }
      }
    }
    return null;
  }

  Future<PlaceDetails?> getPlace(TripDetails? tripDetails) async {
    try {
      final url = Uri.parse("https://maps.googleapis.com/maps/api/geocode/json?"
          "latlng=${double.parse(tripDetails?.startLocation?.lat ?? "")},${double.parse(tripDetails?.startLocation?.lng ?? "")}&"
          "key=${AppCommonData.MAP_API_KEY}");

      final response = await http.get(url);

      if (response.statusCode != 200) {
        throw Exception('Failed to geocode of location: ');
      }

      final responseJson = jsonDecode(response.body);

      if (responseJson['results'] == null) {
        throw Error();
      }

      final geocodingResponse = geocodingResponseFromJson(response.body);

      return PlaceDetails(
          lat: tripDetails?.startLocation?.lat,
          lng: tripDetails?.startLocation?.lng,
          placeName: geocodingResponse.results?.first.formattedAddress);
    } catch (e) {
      debugPrint(e.toString());
    }

    return null;
  }
}
