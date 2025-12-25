import 'dart:async';
import 'dart:developer';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:overlap_stack/overlap_stack.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/Trip/trip_detail_data.dart';
import 'package:tourmate/screens/Student/register_trip_view.dart';
import 'package:tourmate/services/Post/post_service.dart';

import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/common_data.dart';
import 'package:tourmate/widgets/buttons/back_button.dart';
import 'package:tourmate/widgets/card_widgets/trip_card_widget.dart';
import '../../cloud_service/local_storage.dart';
import '../../cloud_service/notification_service.dart';
import '../../cloud_service/push_service.dart';
import '../../models/all_student_data.dart';
import '../../models/response/trip_user_response.dart';
import '../../services/Trip/trip_data_service.dart';
import '../../utils/app_images.dart';
import '../../utils/app_messages.dart';
import '../../utils/enums.dart';
import '../../utils/navigation_route.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/bottom_sheet/bottom_sheet.dart';
import '../../widgets/card_widgets/image_card_widgets.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/page_loading_widget.dart';
import '../../widgets/text_fields/floating_text-field.dart';

class TripDetailView extends BaseView {
  String? tripId;

  TripDetailView({super.key, this.tripId});

  @override
  _TripDetailViewState createState() => _TripDetailViewState();
}

class _TripDetailViewState extends BaseViewState<TripDetailView>
    with TickerProviderStateMixin {
  bool notesVisibility = false;
  List<Tab> tabs = <Tab>[
    const Tab(text: 'Overview'),
    const Tab(text: 'More Info'),
  ];
  late final TabController tabController =
      TabController(length: tabs.length, vsync: this);
  TextEditingController specialNoteController = TextEditingController();
  final GlobalKey<FormState> identificationFormKey = GlobalKey<FormState>();
  LocalDataSource _appSharedData = LocalDataSource();
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  @override
  Widget buildView(BuildContext context) {
    final tripDataProvider =
        Provider.of<TripDataService>(context, listen: false);
    return Scaffold(
      floatingActionButton: _showOnlyTeacher(tripDataProvider)
          ? FloatingActionButton(
              backgroundColor: AppColors.primaryBackgroundColor,
              child: const Icon(
                Icons.note_alt,
                color: AppColors.whiteColor,
              ),
              onPressed: () {
                setState(() {
                  specialNoteController.text =
                      tripDataProvider.tripDetails?.specialNote ?? "";
                });
                _showBottomSheetSpecialNote(tripDataProvider);
              })
          : null,
      backgroundColor: AppColors.scaffoldBackground,
      body: Consumer<TripDataService>(
        builder: (_, tripDataService, __) {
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
                    Container(
                      color: AppColors.whiteColor,
                      child: Stack(
                        children: [
                          SizedBox(
                            height: 20.h,
                            child: CachedNetworkImage(
                              imageUrl:
                                  tripDataService.tripDetails?.bannerUrl ??
                                      AppCommonData.default_img_url,
                              imageBuilder: (context, imageProvider) =>
                                  Container(
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: imageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              placeholder: (context, url) =>
                                  const SpinKitFadingCircle(
                                color: AppColors.lightColor,
                              ),
                              errorWidget: (context, url, error) =>
                                  const BannerPlaceHolder(),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(
                                left: 10.w,
                                right: 10.w,
                                top: 10.h,
                                bottom: 2.h),
                            child: Container(
                              width: double.maxFinite,
                              decoration: BoxDecoration(
                                color: AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(2.5.w),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    spreadRadius: 8,
                                    blurRadius: 25,
                                    offset: const Offset(
                                        0, 0), // changes position of shadow
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 3.w, vertical: 2.h),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    BoldTextWidget(
                                      title:
                                          tripDataService.tripDetails?.title ??
                                              "",
                                      size: 20.sp,
                                    ),
                                    SizedBox(
                                      height: 0.5.h,
                                    ),
                                    SubTitleWidget(
                                      title:
                                          "${_formatDate(tripDataService.tripDetails?.startDate)} - ${_formatDate(tripDataService.tripDetails?.endDate)}",
                                      color: AppColors.primaryTextTitleColor,
                                    ),
                                    SubTitleWidget(
                                      title:
                                          "${_extractDay(tripDataService.tripDetails?.startDate)} - ${_extractDay(tripDataService.tripDetails?.endDate)}",
                                    ),
                                    SizedBox(
                                      height: 0.5.h,
                                    ),
                                    Visibility(
                                      visible: _userData?.userType ==
                                          UserRoleType.STUDENT.name,
                                      child: !_checkTripMemberList(
                                              tripDataService
                                                  .tripDetails?.tripMembers)
                                          ? tripDataService.tripDetails
                                                      ?.tripStatus ==
                                                  "0"
                                              ? GestureDetector(
                                                  onTap: () async {
                                                    await tripDataService
                                                        .fetchTripDetailsWithUsers(
                                                            tripId:
                                                                widget.tripId,
                                                            onSuccess: () {},
                                                            onFail: (error) {
                                                              ToastUtils
                                                                  .showCustomToast(
                                                                      context,
                                                                      error,
                                                                      ToastStatus
                                                                          .ERROR);
                                                            });

                                                    if (mounted) {
                                                      PersistentNavBarNavigator
                                                          .pushNewScreen(
                                                        context,
                                                        screen:
                                                            RegisterTripView(
                                                          tripDetails:
                                                              tripDataService
                                                                  .tripDetails,
                                                        ),
                                                        withNavBar: false,
                                                        pageTransitionAnimation:
                                                            PageTransitionAnimation
                                                                .fade,
                                                      );
                                                    }
                                                  },
                                                  child: Chip(
                                                    shape:
                                                        RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5.w),
                                                    ),
                                                    backgroundColor:
                                                        AppColors.primaryColor,
                                                    side: const BorderSide(
                                                        color:
                                                            Colors.transparent),
                                                    label: SubTitleWidget(
                                                      title: "Register",
                                                      color:
                                                          AppColors.whiteColor,
                                                    ),
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 3.w),
                                                  ),
                                                )
                                              : SizedBox()
                                          : Chip(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(5.w),
                                              ),
                                              backgroundColor:
                                                  AppColors.whiteColor,
                                              side: const BorderSide(
                                                  color: AppColors
                                                      .primaryBackgroundColor),
                                              label: SubTitleWidget(
                                                title: "Already Joined",
                                                color: AppColors
                                                    .primaryBackgroundColor,
                                              ),
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 3.w),
                                            ),
                                    ),
                                    Visibility(
                                        visible: tripDataProvider
                                                    .tripDetails?.teacherId ==
                                                _userData?.id &&
                                            tripDataProvider
                                                    .tripDetails?.tripStatus ==
                                                "1",
                                        child: GestureDetector(
                                          onTap: () {
                                            tripDataService.updateTripStatus(
                                                tripId: widget.tripId,
                                                status: "0",
                                                onSuccess: () {},
                                                onFail: (error) {
                                                  ToastUtils.showCustomToast(
                                                      context,
                                                      error,
                                                      ToastStatus.ERROR);
                                                });

                                            Navigator.pushNamed(context,
                                                Routes.SHOW_MARKERS_MAP_VIEW,
                                                arguments: true);
                                          },
                                          child: Chip(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5.w),
                                            ),
                                            backgroundColor: Colors.green,
                                            side: const BorderSide(
                                                color: Colors.transparent),
                                            label: SubTitleWidget(
                                              title: "Share Live Location",
                                              color: AppColors.whiteColor,
                                            ),
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 3.w),
                                          ),
                                        )),
                                    Visibility(
                                        visible: _userData?.userType ==
                                            UserRoleType.ADMIN.name,
                                        child: GestureDetector(
                                          onTap: () {
                                            if (_getTripStatus(tripDataService
                                                        .tripDetails)
                                                    ?.id !=
                                                "2") {
                                              _showBottomSheet(tripDataService);
                                            }
                                          },
                                          child: Chip(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(5.w),
                                            ),
                                            backgroundColor: _getTripStatus(
                                                    tripDataService.tripDetails)
                                                ?.color,
                                            side: const BorderSide(
                                                color: Colors.transparent),
                                            label: SubTitleWidget(
                                              title: _getTripStatus(
                                                      tripDataService
                                                          .tripDetails)
                                                  ?.title,
                                              color: AppColors.whiteColor,
                                            ),
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 3.w),
                                          ),
                                        )),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.only(left: 3.w, top: 3.5.h),
                            child: BackButtonWidget(
                              onPressed: () {
                                Navigator.pop(context);
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                    Container(
                      color: AppColors.whiteColor,
                      child: TabBar(
                          padding: EdgeInsets.only(bottom: 1.h, top: 0.5.h),
                          controller: tabController,
                          physics: const AlwaysScrollableScrollPhysics(),
                          dividerColor: Colors.transparent,
                          indicatorColor: AppColors.primaryColor,
                          splashBorderRadius: BorderRadius.circular(8.w),
                          isScrollable: false,
                          labelColor: AppColors.primaryColor,
                          labelStyle: TextStyle(
                              color: AppColors.primaryColor,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500),
                          unselectedLabelColor: AppColors.primaryTextTitleColor,
                          unselectedLabelStyle: TextStyle(
                              color: AppColors.primaryTextTitleColor,
                              fontSize: 11.5.sp,
                              fontWeight: FontWeight.normal),
                          tabs: tabs,
                          onTap: (index) async {
                            setState(() {
                              tabController.animateTo(index);
                            });

                            if (index == 1) {
                              await tripDataService.fetchTripDetailsWithUsers(
                                  tripId: widget.tripId,
                                  onSuccess: () {},
                                  onFail: (error) {
                                    ToastUtils.showCustomToast(
                                        context, error, ToastStatus.ERROR);
                                  });
                            }
                          }),
                    ),
                    Expanded(
                      child: TabBarView(
                          controller: tabController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            ///Overview
                            SingleChildScrollView(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 1.5.h,
                                    ),

                                    ///Special Notes
                                    Container(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 3.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(2.5.w),
                                      ),
                                      child: Column(
                                        children: [
                                          ListTile(
                                            onTap: () {
                                              setState(() {
                                                notesVisibility =
                                                    !notesVisibility;
                                              });
                                            },
                                            leading: Icon(
                                              notesVisibility
                                                  ? CupertinoIcons.chevron_down
                                                  : CupertinoIcons
                                                      .chevron_right,
                                              color: AppColors
                                                  .primaryBackgroundColor,
                                            ),
                                            title: SubTitleWidget(
                                              title: "Special Notes",
                                              color: AppColors
                                                  .primaryTextTitleColor,
                                              size: 12.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            subtitle: notesVisibility
                                                ? SubTitleWidget(
                                                    title: tripDataService
                                                            .tripDetails
                                                            ?.specialNote ??
                                                        "",
                                                    color: AppColors
                                                        .primaryTextTitleColor,
                                                    size: 11.sp,
                                                  )
                                                : null,
                                            contentPadding:
                                                EdgeInsets.symmetric(
                                                    vertical: 1.h),
                                          ),
                                        ],
                                      ),
                                    ),
                                    SizedBox(
                                      height: 1.5.h,
                                    ),

                                    ///Places to Visit
                                    Container(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 3.w),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius:
                                            BorderRadius.circular(2.5.w),
                                      ),
                                      child: Column(
                                        children: [
                                          ListTile(
                                            leading: const Icon(
                                              CupertinoIcons.placemark_fill,
                                              color: AppColors
                                                  .primaryBackgroundColor,
                                            ),
                                            title: SubTitleWidget(
                                              title: "Places to Visit",
                                              color: AppColors
                                                  .primaryTextTitleColor,
                                              size: 12.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            contentPadding: EdgeInsets.zero,
                                          ),
                                          ListView.builder(
                                            padding: EdgeInsets.only(
                                                bottom: 1.5.h, top: 1.h),
                                            itemCount: tripDataService
                                                .tripDetails?.places?.length,
                                            shrinkWrap: true,
                                            reverse: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemBuilder: (context, index) =>
                                                ListTile(
                                              contentPadding: EdgeInsets.zero,
                                              title: PlacesCardWidget(
                                                  placeTitle: tripDataService
                                                          .tripDetails
                                                          ?.places?[index]
                                                          .placeName ??
                                                      "",
                                                  placeDesc: tripDataService
                                                          .tripDetails
                                                          ?.places?[index]
                                                          .placeDesc ??
                                                      "",
                                                  imageUrl: tripDataService
                                                          .tripDetails
                                                          ?.places?[index]
                                                          .placeUrl ??
                                                      "",
                                                  index: "${index + 1}"),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            ///More Info
                            SingleChildScrollView(
                              child: Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                                child: Column(
                                  children: [
                                    SizedBox(
                                      height: 1.5.h,
                                    ),
                                    ListTile(
                                      onTap: () {
                                        Provider.of<PostService>(context,
                                                listen: false)
                                            .fetchPostListByTrips(
                                                tripId: widget.tripId,
                                                onSuccess: () {
                                                  Navigator.pushNamed(
                                                      context, Routes.PIN_POST,
                                                      arguments: tripDataService
                                                          .tripDetails);
                                                },
                                                onFail: (error) {
                                                  ToastUtils.showCustomToast(
                                                      context,
                                                      error,
                                                      ToastStatus.ERROR);
                                                });
                                      },
                                      tileColor: AppColors.whiteColor,
                                      contentPadding: EdgeInsets.only(
                                          top: 1.2.h,
                                          left: 3.w,
                                          right: 3.w,
                                          bottom: 1.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(2.5.w),
                                      ),
                                      leading: SubTitleWidget(
                                        title: "Know more about trip details",
                                        color: AppColors.primaryTextTitleColor,
                                        size: 12.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      trailing: Icon(
                                        CupertinoIcons.bookmark_fill,
                                        color: AppColors.primaryBackgroundColor,
                                        size: 20.sp,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 1.5.h,
                                    ),
                                    ListTile(
                                      onTap: () {
                                        Navigator.pushNamed(context,
                                            Routes.ALL_GROUP_MEMBERS_VIEW,
                                            arguments: tripDataService
                                                .tripDetailsWithUser);
                                      },
                                      tileColor: AppColors.whiteColor,
                                      contentPadding: EdgeInsets.only(
                                          top: 1.2.h,
                                          left: 3.w,
                                          right: 3.w,
                                          bottom: 1.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(2.5.w),
                                      ),
                                      title: tripDataService.tripDetailsWithUser
                                                      ?.tripMembersDetails !=
                                                  null &&
                                              tripDataService
                                                      .tripDetailsWithUser!
                                                      .tripMembersDetails !=
                                                  null &&
                                              tripDataService
                                                  .tripDetailsWithUser!
                                                  .tripMembersDetails!
                                                  .isNotEmpty &&
                                              tripDataService
                                                      .tripDetailsWithUser!
                                                      .tripMembersDetails!
                                                      .length >
                                                  0
                                          ? SizedBox(
                                              width: MediaQuery.sizeOf(context)
                                                      .width /
                                                  2,
                                              height: 5.h,
                                              child: Row(
                                                children: [
                                                  SizedBox(
                                                    width: MediaQuery.sizeOf(
                                                                context)
                                                            .width /
                                                        3.5,
                                                    child: OverlapStack.builder(
                                                      minSpacing: 0.5,
                                                      maxSpacing: 0.5,
                                                      align: OverlapStackAlign
                                                          .start,
                                                      leadIndex: tripDataService
                                                              .tripDetailsWithUser!
                                                              .tripMembersDetails!
                                                              .isNotEmpty
                                                          ? tripDataService
                                                                      .tripDetailsWithUser!
                                                                      .tripMembersDetails!
                                                                      .length >
                                                                  3
                                                              ? 3
                                                              : tripDataService
                                                                  .tripDetailsWithUser!
                                                                  .tripMembersDetails!
                                                                  .length
                                                          : 0,
                                                      itemLimit: tripDataService
                                                              .tripDetailsWithUser!
                                                              .tripMembersDetails!
                                                              .isNotEmpty
                                                          ? tripDataService
                                                                      .tripDetailsWithUser!
                                                                      .tripMembersDetails!
                                                                      .length >
                                                                  3
                                                              ? 3
                                                              : tripDataService
                                                                  .tripDetailsWithUser!
                                                                  .tripMembersDetails!
                                                                  .length
                                                          : 0,
                                                      itemCount: tripDataService
                                                              .tripDetailsWithUser!
                                                              .tripMembersDetails!
                                                              .isNotEmpty
                                                          ? tripDataService
                                                              .tripDetailsWithUser!
                                                              .tripMembersDetails!
                                                              .length
                                                          : 0,
                                                      itemBuilder:
                                                          (context, index) {
                                                        return CircleAvatar(
                                                          radius: 5.w,
                                                          child:
                                                              CachedNetworkImage(
                                                            imageUrl: tripDataService
                                                                    .tripDetailsWithUser
                                                                    ?.tripMembersDetails?[
                                                                        index]
                                                                    .newRegisterDetails
                                                                    ?.userImageUrl ??
                                                                "",
                                                            imageBuilder: (context,
                                                                    imageProvider) =>
                                                                Container(
                                                              decoration:
                                                                  BoxDecoration(
                                                                shape: BoxShape
                                                                    .circle,
                                                                image:
                                                                    DecorationImage(
                                                                  image:
                                                                      imageProvider,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                ),
                                                              ),
                                                            ),
                                                            placeholder: (context,
                                                                    url) =>
                                                                CirclePlaceHolder(
                                                              radius: 5.w,
                                                            ),
                                                            errorWidget: (context,
                                                                    url,
                                                                    error) =>
                                                                CirclePlaceHolder(
                                                              radius: 5.w,
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                    ),
                                                  ),
                                                  Text(
                                                    textAlign: TextAlign.center,
                                                    "${roundUpToNearestFive(tripDataService.tripDetailsWithUser?.tripMembersDetails?.length ?? 0)}+ Members",
                                                    style: TextStyle(
                                                        fontSize: 12.sp,
                                                        fontWeight:
                                                            FontWeight.w700,
                                                        color: AppColors
                                                            .primaryTextTitleColor),
                                                  ),
                                                ],
                                              ),
                                            )
                                          : SubTitleWidget(
                                              title: "No group members yet.",
                                              color: AppColors.indicator,
                                              size: 11.sp,
                                              fontWeight: FontWeight.normal,
                                            ),
                                      trailing: Icon(
                                        CupertinoIcons.chat_bubble_2_fill,
                                        color: AppColors.primaryBackgroundColor,
                                        size: 20.sp,
                                      ),
                                    ),
                                    SizedBox(
                                      height: 1.5.h,
                                    ),

                                    ///Map
                                    ListTile(
                                      onTap: () {
                                        Navigator.pushNamed(context,
                                            Routes.SHOW_MARKERS_MAP_VIEW);
                                      },
                                      tileColor: AppColors.whiteColor,
                                      contentPadding: EdgeInsets.only(
                                          top: 1.2.h,
                                          left: 3.w,
                                          right: 3.w,
                                          bottom: 1.h),
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(2.5.w),
                                      ),
                                      title: SubTitleWidget(
                                        title: "View All Places",
                                        color: AppColors.primaryTextTitleColor,
                                        size: 12.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      subtitle: Padding(
                                        padding: EdgeInsets.only(top: 1.5.h),
                                        child: SizedBox(
                                          height: 20.h,
                                          child: Lottie.asset(
                                              AppImages.mapLocation,
                                              fit: BoxFit.fitHeight),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ]),
                    ),
                  ],
                );
        },
      ),
    );
  }

  int roundUpToNearestFive(int number) {
    return number >= 5 ? (number ~/ 5) * 5 : number;
  }

  String _formatDate(String? dateString) {
    DateTime dateTime = DateTime.parse(dateString ?? "");
    String formattedDate = DateFormat('dd MMMM yyyy').format(dateTime);
    return formattedDate;
  }

  String _extractDay(String? dateString) {
    final DateFormat formatter = DateFormat('EEEE');
    final DateTime date = DateFormat('yyyy-MM-dd').parse(dateString ?? "");
    final String dayOfWeek = formatter.format(date);
    return dayOfWeek;
  }

  void _showBottomSheetSpecialNote(TripDataService tripDataProvider) {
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
              builder: (cnt, changeState) {
                return GestureDetector(
                  onTap: () {
                    FocusScope.of(cnt).requestFocus(FocusNode());
                  },
                  child: BottomSheetBuilder(
                    isAttachmentSheet: true,
                    title: SubTitleWidget(
                      title: "Special Note",
                      size: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    buttons: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 2.w,
                      ),
                      child: CommonButton(
                          buttonType: identificationFormKey.currentState !=
                                      null &&
                                  identificationFormKey.currentState!.validate()
                              ? ButtonType.ENABLED
                              : ButtonType.DISABLED,
                          buttonLabel: "Update",
                          width: MediaQuery.sizeOf(context).width,
                          onTap: () {
                            if (identificationFormKey.currentState!
                                .validate()) {
                              tripDataProvider.updateSpecialNote(
                                  tripId: widget.tripId,
                                  note: specialNoteController.text,
                                  onSuccess: () async {
                                    PushNotificationService.pushNotificationToTopic(
                                        topic: UserRoleType.ADMIN.name,
                                        title:
                                            "${tripDataProvider.tripDetails?.title} Update",
                                        body:
                                            "Your trip special note has been modified. Please review the latest information");
                                    PushNotificationService.pushNotificationToTopic(
                                        topic: widget.tripId,
                                        title:
                                            "${tripDataProvider.tripDetails?.title}  Update",
                                        body:
                                            "Your trip special note has been modified. Please review the latest information");

                                    Navigator.pop(context);
                                  },
                                  onFail: (error) {
                                    ToastUtils.showCustomToast(
                                        context, error, ToastStatus.ERROR);
                                    Navigator.pop(context);
                                  });
                            }
                          }),
                    ),
                    children: [
                      SizedBox(
                        height: 1.h,
                      ),
                      Form(
                        key: identificationFormKey,
                        child: FloatingTextField(
                          isTextArea: true,
                          controller: specialNoteController,
                          isInfoIconVisible: false,
                          keyboardType: TextInputType.name,
                          textCapitalization: TextCapitalization.sentences,
                          password: false,
                          autofill: "Special Note",
                          onChange: (value) {
                            changeState(() {
                              identificationFormKey.currentState!.validate();
                            });
                          },
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return AppMessages.fillMsg;
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            )).then(
      (value) => setState(() {}),
    );
  }

  _showOnlyTeacher(TripDataService tripDataProvider) {
    if (tripDataProvider.tripDetails?.teacherId == _userData?.id &&
        tripDataProvider.tripDetails?.tripStatus != "2") {
      if (tabController.index == 0) {
        return true;
      } else {
        return false;
      }
    } else {
      return false;
    }
  }

  bool _checkTripMemberList(List<String>? tripMembers) {
    if (tripMembers != null && tripMembers.isNotEmpty) {
      return tripMembers.contains(_userData?.id);
    } else {
      return false;
    }
  }

  GetTripStatus? _getTripStatus(TripDetails? tripDetails) {
    switch (tripDetails?.tripStatus) {
      case "0":
        return GetTripStatus("0", AppColors.primaryColor, "Change Trip Status");
      case "1":
        return GetTripStatus("1", Colors.green, "Trip Started");
      case "2":
        return GetTripStatus("2", Colors.grey, "Trip Completed");
    }
    return null;
  }

  void _showBottomSheet(TripDataService tripDataService) {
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
                      title: "Change Trip Status",
                      size: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    children: [
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: AppCommonData.tripStatusList.length,
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              ListTile(
                                onTap: () {
                                  changeState(() {
                                    tripDataService.updateTripCurrentStatus(
                                        onFail: (error) {
                                          ToastUtils.showCustomToast(context,
                                              error, ToastStatus.ERROR);
                                        },
                                        tripId:
                                            tripDataService.tripDetails?.tripId,
                                        tripStatus: AppCommonData
                                            .tripStatusList[index].id,
                                        onSuccess: () {
                                          PushNotificationService.pushNotificationToTopic(
                                              topic: tripDataService
                                                  .tripDetails?.tripId,
                                              title:
                                                  "${tripDataService.tripDetails?.title} status has updated!",
                                              body: AppCommonData
                                                          .tripStatusList[index]
                                                          .id ==
                                                      "1"
                                                  ? "Your exciting adventure has officially started! Enjoy every moment and stay safe"
                                                  : "Congratulations! Your trip has come to an end. We hope you had an amazing time");
                                        });
                                  });

                                  Navigator.pop(context);
                                },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 0.1.h, horizontal: 3.w),
                                title: SubTitleWidget(
                                  title:
                                      AppCommonData.tripStatusList[index].title,
                                  color: AppColors.primaryBackgroundColor,
                                  size: 12.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                                leading: Icon(
                                  CupertinoIcons.check_mark_circled,
                                  color: tripDataService
                                              .tripDetails?.tripStatus ==
                                          AppCommonData.tripStatusList[index].id
                                      ? AppColors.primaryColor
                                      : AppColors.indicator,
                                ),
                              ),
                              SizedBox(
                                height: 0.5.h,
                              ),
                            ],
                          );
                        },
                      )
                    ],
                  ),
                );
              },
            )).then(
      (value) => setState(() {}),
    );
  }

  Future<void> _getUserData() async {
    if (mounted) {
      _userData = await _appSharedData.getUserData();
      setState(() {});
    }
  }
}

class PlacesCardWidget extends StatelessWidget {
  String placeTitle;
  String placeDesc;
  String imageUrl;
  String index;
  bool isVisibleIndex;

  PlacesCardWidget({
    required this.placeTitle,
    required this.placeDesc,
    required this.imageUrl,
    required this.index,
    this.isVisibleIndex = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.5.h),
      child: SizedBox(
        height: 13.h,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Visibility(
                        visible: isVisibleIndex == true,
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: AppColors.primaryBackgroundColor,
                              radius: 4.w,
                              child: SubTitleWidget(
                                title: index,
                                color: AppColors.whiteColor,
                                fontWeight: FontWeight.w600,
                                size: 11.sp,
                              ),
                            ),
                            SizedBox(
                              width: 2.w,
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: Text(
                          placeTitle,
                          style: TextStyle(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryTextTitleColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      )
                    ],
                  ),
                  SizedBox(
                    height: 0.5.h,
                  ),
                  Flexible(
                    child: Text(
                      placeDesc,
                      style: TextStyle(
                        fontSize: 10.5.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.indicator,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  )
                ],
              ),
            ),
            SizedBox(
              width: MediaQuery.sizeOf(context).width / 3.5,
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                imageBuilder: (context, imageProvider) => Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2.5.w),
                    image: DecorationImage(
                      image: imageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                placeholder: (context, url) => const SpinKitFadingCircle(
                  color: AppColors.lightColor,
                ),
                errorWidget: (context, url, error) => const BannerPlaceHolder(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GetTripStatus {
  String? id;

  GetTripStatus(this.id, this.color, this.title);

  Color? color;
  String? title;
}
