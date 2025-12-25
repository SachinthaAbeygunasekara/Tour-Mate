import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/Teacher/all_teachers_list_data.dart';
import 'package:tourmate/models/Trip/trip_detail_data.dart';
import 'package:tourmate/utils/app_colors.dart';

import '../../../cloud_service/notification_service.dart';
import '../../../cloud_service/push_service.dart';
import '../../../services/Teacher/teachers_services.dart';
import '../../../services/Trip/trip_data_service.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/app_images.dart';
import '../../../utils/app_messages.dart';
import '../../../utils/common_data.dart';
import '../../../utils/enums.dart';
import '../../../utils/map.dart';
import '../../../utils/navigation_route.dart';
import '../../../utils/toast_widget.dart';
import '../../../widgets/bottom_sheet/bottom_sheet.dart';
import '../../../widgets/card_widgets/image_card_widgets.dart';
import '../../../widgets/card_widgets/trip_card_widget.dart';
import '../../../widgets/common/base_view.dart';
import '../../../widgets/common/common_button.dart';
import '../../../widgets/common/common_text_widgets.dart';
import '../../../widgets/common_app_bar.dart';
import '../../../widgets/page_loading_widget.dart';
import '../../../widgets/text_fields/floating_text-field.dart';
import '../../trip_views/trip_detail_view.dart';

class AddNewTripView extends BaseView {
  TripEditBean? tripEditBean;

  AddNewTripView({super.key, this.tripEditBean});

  @override
  _AddNewTripViewState createState() => _AddNewTripViewState();
}

class _AddNewTripViewState extends BaseViewState<AddNewTripView>
    with TickerProviderStateMixin {
  TextEditingController titleController = TextEditingController();
  TextEditingController descController = TextEditingController();
  final GlobalKey<FormState> identificationFormKey = GlobalKey<FormState>();
  File? _selectedImageFile;
  ImageDropDownOption? selectTeacherDroDownValue;
  String? _teacherId;
  String? _selectedStartDate;
  String? _selectedEndDate;
  String? _imageUrl;
  bool _isImageSelected = false;
  int activeIndex = 0;
  List<Tab> tabs = <Tab>[
    const Tab(text: 'Trip Details'),
    const Tab(text: 'Select Locations'),
  ];
  late final TabController tabController =
      TabController(length: tabs.length, vsync: this);
  late GoogleMapController _mapController;

  @override
  void initState() {
    _setData();
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    final teachersService = Provider.of<TeachersService>(context);
    return Scaffold(
      appBar: const CommonAppBar(
        title: "Add New Trip Details",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<TripDataService>(
          builder: (_, tripDataService, __) {
            return tripDataService.isLoading
                ? Stack(
                    children: [
                      Positioned(
                        bottom: 0,
                        child: PageLoadingWidget(
                          pageLoading: AppImages.noTrips,
                        ),
                      ),
                      Align(
                          alignment: Alignment.center,
                          child: PageLoadingWidget()),
                    ],
                  )
                : Form(
                    key: identificationFormKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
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
                              unselectedLabelColor:
                                  AppColors.primaryTextTitleColor,
                              unselectedLabelStyle: TextStyle(
                                  color: AppColors.primaryTextTitleColor,
                                  fontSize: 11.5.sp,
                                  fontWeight: FontWeight.normal),
                              tabs: tabs,
                              onTap: (index) {
                                setState(() {
                                  tabController.animateTo(index);
                                  identificationFormKey.currentState
                                      ?.validate();
                                });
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
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 3.w, vertical: 2.h),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Container(
                                          decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(2.5.w)),
                                          padding: EdgeInsets.only(
                                              left: 3.w,
                                              right: 3.w,
                                              top: 2.h,
                                              bottom: 1.h),
                                          child: Column(
                                            children: [
                                              FloatingTextField(
                                                maxLength: 20,
                                                controller: titleController,
                                                isInfoIconVisible: false,
                                                keyboardType:
                                                    TextInputType.name,
                                                textCapitalization:
                                                    TextCapitalization.words,
                                                password: false,
                                                autofill: "Trip Title",
                                                onChange: (value) {
                                                  setState(() {
                                                    identificationFormKey
                                                        .currentState!
                                                        .validate();
                                                  });
                                                },
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return AppMessages.fillMsg;
                                                  }
                                                  return null;
                                                },
                                              ),
                                              FloatingTextField(
                                                isTextArea: true,
                                                controller: descController,
                                                isInfoIconVisible: false,
                                                keyboardType:
                                                    TextInputType.name,
                                                textCapitalization:
                                                    TextCapitalization
                                                        .sentences,
                                                password: false,
                                                autofill: "Description",
                                                onChange: (value) {
                                                  setState(() {
                                                    identificationFormKey
                                                        .currentState!
                                                        .validate();
                                                  });
                                                },
                                                validator: (value) {
                                                  if (value == null ||
                                                      value.isEmpty) {
                                                    return AppMessages.fillMsg;
                                                  }
                                                  return null;
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(2.5.w)),
                                          padding: EdgeInsets.only(
                                              left: 3.w,
                                              right: 3.w,
                                              top: 2.h,
                                              bottom: 2.h),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Visibility(
                                                visible:
                                                    selectTeacherDroDownValue !=
                                                        null,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SubTitleWidget(
                                                      title: "Assign a Teacher",
                                                      color:
                                                          AppColors.indicator,
                                                      size: 12.sp,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                    ),
                                                    SizedBox(
                                                      height: 1.5.h,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Material(
                                                color: Colors.transparent,
                                                child: ListTile(
                                                  onTap: () {
                                                    FocusScope.of(context)
                                                        .requestFocus(
                                                            FocusNode());
                                                    _showBottomSheet(
                                                        teachersService
                                                            .teachers);
                                                  },
                                                  contentPadding:
                                                      EdgeInsets.only(
                                                          top: 0.3.h,
                                                          bottom: 0.3.h,
                                                          right: 5.w,
                                                          left: 3.w),
                                                  leading:
                                                      selectTeacherDroDownValue !=
                                                              null
                                                          ? CircleAvatar(
                                                              radius: 5.w,
                                                              child:
                                                                  CachedNetworkImage(
                                                                imageUrl: selectTeacherDroDownValue
                                                                        ?.imageUrl ??
                                                                    AppCommonData
                                                                        .default_img_url,
                                                                imageBuilder:
                                                                    (context,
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
                                                              ))
                                                          : null,
                                                  title: SubTitleWidget(
                                                    title: selectTeacherDroDownValue !=
                                                            null
                                                        ? selectTeacherDroDownValue
                                                            ?.title
                                                        : "Assign a Teacher",
                                                    size: 12.sp,
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    color: selectTeacherDroDownValue !=
                                                            null
                                                        ? AppColors
                                                            .primaryBackgroundColor
                                                        : AppColors.indicator,
                                                  ),
                                                  trailing: Icon(
                                                    CupertinoIcons.person,
                                                    color: AppColors.indicator,
                                                    size: 14.sp,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            2.w),
                                                    side: BorderSide(
                                                        color: selectTeacherDroDownValue !=
                                                                null
                                                            ? AppColors
                                                                .indicator
                                                            : AppColors
                                                                .primaryBackgroundColor,
                                                        width: 1.2),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(2.5.w)),
                                          padding: EdgeInsets.only(
                                              left: 3.w,
                                              right: 3.w,
                                              top: 2.h,
                                              bottom: 2.h),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Visibility(
                                                visible: (_selectedStartDate !=
                                                        null &&
                                                    _selectedEndDate != null),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SubTitleWidget(
                                                      title: "Select Dates",
                                                      color:
                                                          AppColors.indicator,
                                                      size: 12.sp,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                    ),
                                                    SizedBox(
                                                      height: 1.5.h,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Material(
                                                color: Colors.transparent,
                                                child: ListTile(
                                                  onTap: () async {
                                                    FocusScope.of(context)
                                                        .requestFocus(
                                                            FocusNode());
                                                    DateTimeRange? dateRange =
                                                        await selectDateRange(
                                                            context);
                                                    if (dateRange != null) {
                                                      setState(() {
                                                        String startDateStr =
                                                            dateRange.start
                                                                .toString();
                                                        String endDateStr =
                                                            dateRange.end
                                                                .toString();
                                                        DateTime startDate =
                                                            DateTime.parse(
                                                                startDateStr);
                                                        DateTime endDate =
                                                            DateTime.parse(
                                                                endDateStr);

                                                        DateFormat formatter =
                                                            DateFormat(
                                                                'yyyy-MM-dd');
                                                        String
                                                            formattedStartDate =
                                                            formatter.format(
                                                                startDate);
                                                        String
                                                            formattedEndDate =
                                                            formatter.format(
                                                                endDate);
                                                        _selectedStartDate =
                                                            formattedStartDate;
                                                        _selectedEndDate =
                                                            formattedEndDate;
                                                      });
                                                    }
                                                  },
                                                  contentPadding:
                                                      EdgeInsets.only(
                                                          top: 0.3.h,
                                                          bottom: 0.3.h,
                                                          right: 5.w,
                                                          left: 3.w),
                                                  title: SubTitleWidget(
                                                    title: (_selectedStartDate !=
                                                                null &&
                                                            _selectedEndDate !=
                                                                null)
                                                        ? "$_selectedStartDate  To  $_selectedEndDate"
                                                        : "Select Dates",
                                                    size: 12.sp,
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    color: (_selectedStartDate !=
                                                                null &&
                                                            _selectedEndDate !=
                                                                null)
                                                        ? AppColors
                                                            .primaryBackgroundColor
                                                        : AppColors.indicator,
                                                  ),
                                                  trailing: Icon(
                                                    CupertinoIcons.calendar,
                                                    color: AppColors.indicator,
                                                    size: 14.sp,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            2.w),
                                                    side: BorderSide(
                                                        color: (_selectedStartDate !=
                                                                    null &&
                                                                _selectedEndDate !=
                                                                    null)
                                                            ? AppColors
                                                                .indicator
                                                            : AppColors
                                                                .primaryBackgroundColor,
                                                        width: 1.2),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(2.5.w)),
                                          padding: EdgeInsets.only(
                                              left: 3.w,
                                              right: 3.w,
                                              top: 2.h,
                                              bottom: 2.h),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Visibility(
                                                visible: AppConstants
                                                        .startLocation !=
                                                    null,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SubTitleWidget(
                                                      title:
                                                          "Select Start Location",
                                                      color:
                                                          AppColors.indicator,
                                                      size: 12.sp,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                    ),
                                                    SizedBox(
                                                      height: 1.5.h,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Material(
                                                color: Colors.transparent,
                                                child: ListTile(
                                                  onTap: () {
                                                    _showBottomSheetMap();
                                                  },
                                                  contentPadding:
                                                      EdgeInsets.only(
                                                          top: 0.3.h,
                                                          bottom: 0.3.h,
                                                          right: 5.w,
                                                          left: 3.w),
                                                  title: SubTitleWidget(
                                                    title: AppConstants
                                                                .startLocation !=
                                                            null
                                                        ? AppConstants
                                                                .startLocation
                                                                ?.placeName ??
                                                            ""
                                                        : "Select Start Location",
                                                    size: 12.sp,
                                                    fontWeight:
                                                        FontWeight.normal,
                                                    color: AppConstants.startLocation !=
                                                            null
                                                        ? AppColors
                                                            .primaryBackgroundColor
                                                        : AppColors.indicator,
                                                  ),
                                                  trailing: Icon(
                                                    Icons.location_on_outlined,
                                                    color: AppColors.indicator,
                                                    size: 16.sp,
                                                  ),
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            2.w),
                                                    side: BorderSide(
                                                        color: AppConstants
                                                                    .startLocation !=
                                                                null
                                                            ? AppColors
                                                                .indicator
                                                            : AppColors
                                                                .primaryBackgroundColor,
                                                        width: 1.2),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        Container(
                                          decoration: BoxDecoration(
                                              color: AppColors.whiteColor,
                                              borderRadius:
                                                  BorderRadius.circular(2.5.w)),
                                          padding: EdgeInsets.only(
                                              left: 3.w,
                                              right: 3.w,
                                              top: 2.h,
                                              bottom: 2.h),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Visibility(
                                                visible: (_selectedImageFile !=
                                                        null ||
                                                    (_selectedImageFile ==
                                                            null &&
                                                        widget.tripEditBean !=
                                                            null &&
                                                        _imageUrl != null)),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    SubTitleWidget(
                                                      title:
                                                          "Select Trip Banner",
                                                      color:
                                                          AppColors.indicator,
                                                      size: 12.sp,
                                                      fontWeight:
                                                          FontWeight.normal,
                                                    ),
                                                    SizedBox(
                                                      height: 1.5.h,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Material(
                                                color: Colors.transparent,
                                                child:
                                                    (widget.tripEditBean !=
                                                                null &&
                                                            _imageUrl != null)
                                                        ? ListTile(
                                                            onTap: () async {
                                                              File? image =
                                                                  await showGallery();

                                                              setState(() {
                                                                _imageUrl =
                                                                    null;
                                                                _isImageSelected =
                                                                    true;
                                                                _selectedImageFile =
                                                                    image;
                                                              });
                                                            },
                                                            contentPadding:
                                                                EdgeInsets.only(
                                                                    top: 0.3.h,
                                                                    bottom:
                                                                        0.3.h,
                                                                    right: 3.w,
                                                                    left: 3.w),
                                                            title:
                                                                _imageUrl !=
                                                                        null
                                                                    ? Stack(
                                                                        children: [
                                                                          SizedBox(
                                                                            height:
                                                                                20.h,
                                                                            child:
                                                                                CachedNetworkImage(
                                                                              imageUrl: _imageUrl ?? AppCommonData.default_img_url,
                                                                              imageBuilder: (context, imageProvider) => Container(
                                                                                decoration: BoxDecoration(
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
                                                                          Positioned(
                                                                            bottom:
                                                                                0,
                                                                            top:
                                                                                0,
                                                                            left:
                                                                                0,
                                                                            right:
                                                                                0,
                                                                            child:
                                                                                Center(
                                                                              child: CircleAvatar(
                                                                                backgroundColor: AppColors.whiteColor,
                                                                                child: Icon(
                                                                                  CupertinoIcons.camera,
                                                                                  color: AppColors.primaryColor,
                                                                                  size: 14.sp,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          )
                                                                        ],
                                                                      )
                                                                    : Row(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.center,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        children: [
                                                                          Icon(
                                                                            CupertinoIcons.camera,
                                                                            color:
                                                                                AppColors.primaryBackgroundColor,
                                                                            size:
                                                                                14.sp,
                                                                          ),
                                                                          SizedBox(
                                                                            width:
                                                                                3.w,
                                                                          ),
                                                                          Text(
                                                                            "Select Trip Banner",
                                                                            style: TextStyle(
                                                                                fontSize: 12.sp,
                                                                                fontWeight: FontWeight.w500,
                                                                                color: AppColors.primaryBackgroundColor),
                                                                          ),
                                                                        ],
                                                                      ),
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          2.w),
                                                            ),
                                                          )
                                                        : ListTile(
                                                            onTap: () async {
                                                              File? image =
                                                                  await showGallery();

                                                              setState(() {
                                                                _imageUrl =
                                                                    null;
                                                                _isImageSelected =
                                                                    true;
                                                                _selectedImageFile =
                                                                    image;
                                                              });
                                                            },
                                                            contentPadding:
                                                                EdgeInsets.only(
                                                                    top: 0.3.h,
                                                                    bottom:
                                                                        0.3.h,
                                                                    right: 3.w,
                                                                    left: 3.w),
                                                            title:
                                                                _selectedImageFile !=
                                                                        null
                                                                    ? Stack(
                                                                        children: [
                                                                          Container(
                                                                            height:
                                                                                20.h,
                                                                            decoration:
                                                                                BoxDecoration(borderRadius: BorderRadius.circular(2.w), image: DecorationImage(fit: BoxFit.cover, image: FileImage(File(_selectedImageFile!.path)))),
                                                                          ),
                                                                          Positioned(
                                                                            bottom:
                                                                                0,
                                                                            top:
                                                                                0,
                                                                            left:
                                                                                0,
                                                                            right:
                                                                                0,
                                                                            child:
                                                                                Center(
                                                                              child: CircleAvatar(
                                                                                backgroundColor: AppColors.whiteColor,
                                                                                child: Icon(
                                                                                  CupertinoIcons.camera,
                                                                                  color: AppColors.primaryColor,
                                                                                  size: 14.sp,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          )
                                                                        ],
                                                                      )
                                                                    : Row(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.center,
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.center,
                                                                        children: [
                                                                          Icon(
                                                                            CupertinoIcons.camera,
                                                                            color:
                                                                                AppColors.primaryBackgroundColor,
                                                                            size:
                                                                                14.sp,
                                                                          ),
                                                                          SizedBox(
                                                                            width:
                                                                                3.w,
                                                                          ),
                                                                          Text(
                                                                            "Select Trip Banner",
                                                                            style: TextStyle(
                                                                                fontSize: 12.sp,
                                                                                fontWeight: FontWeight.w500,
                                                                                color: AppColors.primaryBackgroundColor),
                                                                          ),
                                                                        ],
                                                                      ),
                                                            shape:
                                                                RoundedRectangleBorder(
                                                              borderRadius:
                                                                  BorderRadius
                                                                      .circular(
                                                                          2.w),
                                                            ),
                                                          ),
                                              ),
                                              SizedBox(
                                                height: 2.h,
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
                                      padding: EdgeInsets.symmetric(
                                          horizontal: 3.w, vertical: 2.h),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          OutLineCommonButton(
                                              buttonLabel: AppConstants
                                                      .selectedPlacesList
                                                      .isNotEmpty
                                                  ? "Add More Locations"
                                                  : "Select Trip Locations",
                                              width: MediaQuery.sizeOf(context)
                                                  .width,
                                              onTap: () {
                                                Navigator.pushNamed(
                                                        context,
                                                        Routes
                                                            .SELECT_LOCATION_MAP_VIEW)
                                                    .then(
                                                  (value) => setState(() {}),
                                                );
                                              }),
                                          Visibility(
                                            visible: AppConstants
                                                .selectedPlacesList.isNotEmpty,
                                            child: Column(
                                              children: [
                                                SizedBox(
                                                  height: 2.h,
                                                ),
                                                Container(
                                                  padding: EdgeInsets.only(
                                                      left: 3.w,
                                                      right: 3.w,
                                                      top: 2.h),
                                                  decoration: BoxDecoration(
                                                    color: Colors.white,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            2.5.w),
                                                  ),
                                                  child: ListView.builder(
                                                    padding: EdgeInsets.only(
                                                        bottom: 1.h, top: 1.h),
                                                    itemCount: AppConstants
                                                        .selectedPlacesList
                                                        .length,
                                                    shrinkWrap: true,
                                                    reverse: true,
                                                    physics:
                                                        const NeverScrollableScrollPhysics(),
                                                    itemBuilder:
                                                        (context, index) =>
                                                            ListTile(
                                                      onTap: () {
                                                        _showBottomSheetPlaceRemove(
                                                            index);
                                                      },
                                                      contentPadding:
                                                          EdgeInsets.zero,
                                                      title: PlacesCardWidget(
                                                          placeTitle: AppConstants
                                                                  .selectedPlacesList[
                                                                      index]
                                                                  .placeName ??
                                                              "",
                                                          placeDesc: AppConstants
                                                                  .selectedPlacesList[
                                                                      index]
                                                                  .placeDesc ??
                                                              "",
                                                          imageUrl: AppConstants
                                                                  .selectedPlacesList[
                                                                      index]
                                                                  .placeUrl ??
                                                              "",
                                                          index:
                                                              "${index + 1}"),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Visibility(
                                              visible: AppConstants
                                                  .selectedPlacesList.isEmpty,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: [
                                                  SizedBox(
                                                    height: 2.h,
                                                  ),
                                                  SizedBox(
                                                    height: MediaQuery.sizeOf(
                                                                context)
                                                            .height /
                                                        1.5,
                                                    child: Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .spaceBetween,
                                                      children: [
                                                        Padding(
                                                          padding: EdgeInsets
                                                              .symmetric(
                                                                  horizontal:
                                                                      5.w),
                                                          child: Container(
                                                            padding: EdgeInsets
                                                                .symmetric(
                                                                    horizontal:
                                                                        3.w,
                                                                    vertical:
                                                                        3.h),
                                                            decoration: BoxDecoration(
                                                                color: AppColors
                                                                    .whiteColor,
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
                                                                            2.5.w)),
                                                            child: Column(
                                                              children: [
                                                                BoldTextWidget(
                                                                  title:
                                                                      "Empty Selected Locations",
                                                                  color: AppColors
                                                                      .primaryBackgroundColor,
                                                                  size: 14.sp,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600,
                                                                ),
                                                                SizedBox(
                                                                  height: 2.h,
                                                                ),
                                                                SubTitleWidget(
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  title: AppMessages
                                                                      .emptyLocations,
                                                                  color: AppColors
                                                                      .indicator,
                                                                  size: 13.sp,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .normal,
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ),
                                                        PageLoadingWidget(
                                                          pageLoading: AppImages
                                                              .emptyLocation,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              )),
                                        ],
                                      )),
                                ),
                              ]),
                        ),
                        Visibility(
                          visible: tabController.index == 1 &&
                              AppConstants.selectedPlacesList.isNotEmpty,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: 2.h,
                              horizontal: 3.w,
                            ),
                            child: CommonButton(
                                buttonType:
                                    identificationFormKey.currentState !=
                                                null &&
                                            identificationFormKey.currentState!
                                                .validate()
                                        ? ButtonType.ENABLED
                                        : ButtonType.DISABLED,
                                buttonLabel: "Add Details",
                                width: MediaQuery.sizeOf(context).width,
                                onTap: () {
                                  if (identificationFormKey.currentState!
                                      .validate()) {
                                    if ((widget.tripEditBean == null &&
                                            _selectedImageFile == null) ||
                                        (widget.tripEditBean != null &&
                                            _imageUrl == null &&
                                            _selectedImageFile == null)) {
                                      ToastUtils.showCustomToast(
                                          context,
                                          AppMessages.selectImgMsg,
                                          ToastStatus.ERROR);
                                    } else if (selectTeacherDroDownValue ==
                                        null) {
                                      ToastUtils.showCustomToast(
                                          context,
                                          AppMessages.selectTeacherErrorMsg,
                                          ToastStatus.ERROR);
                                    } else if (_selectedStartDate == null ||
                                        _selectedEndDate == null) {
                                      ToastUtils.showCustomToast(
                                          context,
                                          AppMessages.tripStartDateMsg,
                                          ToastStatus.ERROR);
                                    } else if (AppConstants.startLocation ==
                                        null) {
                                      ToastUtils.showCustomToast(
                                          context,
                                          "Please select your starting Location.",
                                          ToastStatus.ERROR);
                                    } else {
                                      if (widget.tripEditBean != null) {
                                        if (_imageUrl == null &&
                                            _isImageSelected == true) {
                                          tripDataService.uploadImage(
                                              image: _selectedImageFile,
                                              onSuccess: () {
                                                _imageUrl =
                                                    tripDataService.imageUrl;
                                                updateTripDetails(
                                                    tripDataService);
                                              },
                                              onFail: (error) {
                                                ToastUtils.showCustomToast(
                                                    context,
                                                    error,
                                                    ToastStatus.ERROR);
                                              });
                                        } else {
                                          updateTripDetails(tripDataService);
                                        }
                                      } else {
                                        tripDataService.uploadImage(
                                            image: _selectedImageFile,
                                            onSuccess: () {
                                              _imageUrl =
                                                  tripDataService.imageUrl;
                                              addTripDetails(tripDataService);
                                            },
                                            onFail: (error) {
                                              ToastUtils.showCustomToast(
                                                  context,
                                                  error,
                                                  ToastStatus.ERROR);
                                            });
                                      }
                                    }
                                  }
                                }),
                          ),
                        ),
                      ],
                    ),
                  );
          },
        ),
      ),
    );
  }

  Future<DateTimeRange?> selectDateRange(BuildContext context) async {
    final DateTimeRange? pickedRange = await showDateRangePicker(
      context: context,
      locale: const Locale('en', 'IN'),
      firstDate: DateTime.now(),
      lastDate: DateTime(3000),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData().copyWith(
            datePickerTheme: const DatePickerThemeData(
              rangePickerBackgroundColor: AppColors.scaffoldBackground,
              rangePickerSurfaceTintColor: AppColors.primaryColor,
              rangePickerHeaderForegroundColor:
                  AppColors.primaryBackgroundColor,
              rangeSelectionBackgroundColor: AppColors.primaryColor,
            ),
            colorScheme: const ColorScheme.dark(
              primary: AppColors.primaryColor,
              onPrimary: AppColors.whiteColor,
              surface: AppColors.whiteColor,
              background: AppColors.primaryColor,
              onBackground: AppColors.primaryColor,
              secondary: AppColors.primaryColor,
              onSecondary: AppColors.primaryColor,
              onSurface: AppColors.primaryTextDarkColor,
            ),
            dialogBackgroundColor: AppColors.primaryBackgroundColor,
          ),
          child: child!,
        );
      },
    );

    return pickedRange;
  }

  void _showBottomSheet(List<AllTeachersListData> teachers) {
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
                      title: "Assign a Teacher ",
                      size: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    children: [
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        shrinkWrap: true,
                        itemCount: teachers.length,
                        itemBuilder: (context, index) {
                          return Column(
                            children: [
                              ListTile(
                                onTap: () {
                                  changeState(() {
                                    selectTeacherDroDownValue = ImageDropDownOption(
                                        token: teachers[index].token,
                                        id: teachers[index].id,
                                        title:
                                            "${teachers[index].registerDetails?.firstName} ${teachers[index].registerDetails?.lastName}",
                                        imageUrl: teachers[index]
                                            .registerDetails
                                            ?.userImageUrl);
                                  });

                                  Navigator.pop(context);
                                },
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                    vertical: 0.1.h, horizontal: 3.w),
                                leading: CircleAvatar(
                                  radius: 4.w,
                                  child: CachedNetworkImage(
                                    imageUrl: teachers[index]
                                            .registerDetails
                                            ?.userImageUrl ??
                                        AppCommonData.default_img_url,
                                    imageBuilder: (context, imageProvider) =>
                                        Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        image: DecorationImage(
                                          image: imageProvider,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    placeholder: (context, url) =>
                                        CirclePlaceHolder(
                                      radius: 4.w,
                                    ),
                                    errorWidget: (context, url, error) =>
                                        CirclePlaceHolder(
                                      radius: 4.w,
                                    ),
                                  ),
                                ),
                                title: SubTitleWidget(
                                  title:
                                      "${teachers[index].registerDetails?.firstName} ${teachers[index].registerDetails?.lastName}",
                                  color: AppColors.primaryBackgroundColor,
                                  size: 12.sp,
                                  fontWeight: FontWeight.normal,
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

  void _showBottomSheetPlaceRemove(index) {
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
                      title: "Remove Location",
                      size: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    children: [
                      PlacesCardWidget(
                          placeTitle: AppConstants
                                  .selectedPlacesList[index].placeName ??
                              "",
                          placeDesc: AppConstants
                                  .selectedPlacesList[index].placeDesc ??
                              "",
                          imageUrl:
                              AppConstants.selectedPlacesList[index].placeUrl ??
                                  "",
                          index: "${index + 1}"),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      CommonButton(
                          buttonType: ButtonType.ENABLED,
                          buttonLabel: "Confirm",
                          width: MediaQuery.sizeOf(context).width,
                          onTap: () {
                            ToastUtils.showCustomToast(
                                context,
                                "${AppConstants.selectedPlacesList[index].placeName} has been removed from your trip",
                                ToastStatus.SUCCESS);
                            removeSelectLocation(index);
                            Navigator.pop(context);
                          })
                    ],
                  ),
                );
              },
            )).then(
      (value) => setState(() {}),
    );
  }

  void addTripDetails(TripDataService tripDataService) {
    tripDataService.addTrip(
        tripDetails: TripDetails(
            tripStatus: "0",
            liveLocation: StartLocation(lat: "", lng: ""),
            tripMembers: [selectTeacherDroDownValue?.id ?? ""],
            tripId: generateRandomId(10),
            title: titleController.text,
            description: descController.text,
            teacherId: selectTeacherDroDownValue?.id,
            startDate: _selectedStartDate,
            endDate: _selectedEndDate,
            bannerUrl: _imageUrl,
            status: "0",
            specialNote: "",
            startLocation: StartLocation(
                lat: AppConstants.startLocation?.lat,
                lng: AppConstants.startLocation?.lng),
            places: AppConstants.selectedPlacesList),
        onSuccess: () async {
          _clear();
          PushNotificationService.pushNotificationToTopic(
              topic: "ALL",
              title: "New Trip Created!",
              body: "Exciting News! New ${titleController.text} Created!");

          NotificationService.instance.showNotification(RemoteMessage(
            notification: RemoteNotification(
                android: AndroidNotification(
                  channelId: AppCommonData.androidChannel,
                ),
                title: "${titleController.text} Created!",
                body: "You have successfully created a new trip"),
          ));
          Navigator.pop(context);
        },
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });
  }

  void removeSelectLocation(index) {
    setState(() {
      AppConstants.selectedPlacesList.removeAt(index);
    });
  }

  void _showBottomSheetMap() {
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
                      title: "Select Start Location",
                      size: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    children: [
                      SizedBox(
                        height: MediaQuery.sizeOf(context).height - 30.h,
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(3.w)),
                          child: PlacePickerNew(
                            usePinPointingSearch: true,
                            apiKey: AppCommonData.MAP_API_KEY,
                            enableNearbyPlaces: false,
                            showSearchInput: true,
                            myLocationEnabled: true,
                            myLocationButtonEnabled: false,
                            onMapCreated: (controller) {
                              _mapController = controller;
                            },

                            searchInputConfig: SearchInputConfig(
                              padding: EdgeInsets.symmetric(
                                horizontal: 5.w,
                                vertical: 2.h,
                              ),
                              autofocus: false,
                            ),
                            searchInputDecorationConfig:
                                const SearchInputDecorationConfig(
                              hintText: "Search Start Location",
                            ),
                            selectedPlaceWidgetBuilder:
                                (ctx, state, result, selectedPlace) {
                              return Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 2.w, vertical: 2.h),
                                child: Column(
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 3.w),
                                          child: Visibility(
                                              visible: selectedPlace != null,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SubTitleWidget(
                                                    title: selectedPlace
                                                            ?.placeName ??
                                                        "",
                                                    size: 13.sp,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors
                                                        .primaryBackgroundColor,
                                                  ),
                                                  SizedBox(
                                                    height: 0.5.h,
                                                  ),
                                                  SubTitleWidget(
                                                    title: selectedPlace
                                                            ?.placeDesc ??
                                                        "",
                                                    color: AppColors.indicator,
                                                  ),
                                                  SizedBox(
                                                    height: 1.5.h,
                                                  ),
                                                ],
                                              )),
                                        ),
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 3.w),
                                          child: Visibility(
                                              visible: selectedPlace == null &&
                                                  result != null,
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  SubTitleWidget(
                                                    title: AppMessages
                                                        .locationMoveMsg,
                                                    size: 11.sp,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors.overlay,
                                                  ),
                                                  SizedBox(
                                                    height: 1.h,
                                                  ),
                                                  SubTitleWidget(
                                                    title: result?.name ?? "",
                                                    size: 13.sp,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors
                                                        .primaryBackgroundColor,
                                                  ),
                                                  SizedBox(
                                                    height: 0.5.h,
                                                  ),
                                                  SubTitleWidget(
                                                    title: result
                                                            ?.formattedAddress ??
                                                        "",
                                                    color: AppColors.indicator,
                                                  ),
                                                  SizedBox(
                                                    height: 1.5.h,
                                                  ),
                                                ],
                                              )),
                                        ),
                                        CommonButton(
                                            buttonType: selectedPlace != null
                                                ? ButtonType.ENABLED
                                                : ButtonType.DISABLED,
                                            buttonLabel: "Select Location",
                                            width: MediaQuery.sizeOf(context)
                                                .width,
                                            onTap: () {
                                              if (selectedPlace != null) {
                                                setState(() {
                                                  AppConstants.startLocation =
                                                      selectedPlace;
                                                });
                                                ToastUtils.showCustomToast(
                                                    context,
                                                    "Location selected!",
                                                    ToastStatus.SUCCESS);
                                                Navigator.pop(context);
                                              }
                                            }),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                            // autocompletePlacesSearchRadius: 0,
                          ),
                        ),
                      )
                    ],
                  ),
                );
              },
            )).then(
      (value) => setState(() {}),
    );
  }

  void _clear() {
    setState(() {
      AppConstants.selectedPlacesList.clear();
      AppConstants.startLocation = null;
    });
  }

  void _setData() {
    _clear();
    if (widget.tripEditBean != null) {
      setState(() {
        _teacherId = widget.tripEditBean?.selectTeacher?.id;
        titleController.text = widget.tripEditBean?.title ?? "";
        descController.text = widget.tripEditBean?.desc ?? "";
        _selectedStartDate = widget.tripEditBean?.tripStartDate ?? "";
        _selectedEndDate = widget.tripEditBean?.tripEndDate ?? "";
        _imageUrl = widget.tripEditBean?.imageUrl;
        AppConstants.selectedPlacesList = widget.tripEditBean?.places ?? [];
        selectTeacherDroDownValue = widget.tripEditBean?.selectTeacher;
        AppConstants.startLocation = widget.tripEditBean?.startPlace;
      });
    }
  }

  void updateTripDetails(TripDataService tripDataService) {
    tripDataService.updateTripDetails(
        tripDetails: TripDetails(
            tripStatus: widget.tripEditBean?.tripStatus,
            liveLocation: widget.tripEditBean?.liveLocation,
            tripMembers: _setMembers(),
            tripId: widget.tripEditBean?.tripId,
            title: titleController.text,
            description: descController.text,
            teacherId: selectTeacherDroDownValue?.id,
            startDate: _selectedStartDate,
            endDate: _selectedEndDate,
            bannerUrl: _imageUrl,
            status: widget.tripEditBean?.status,
            specialNote: widget.tripEditBean?.specialNote,
            startLocation: StartLocation(
                lat: AppConstants.startLocation?.lat,
                lng: AppConstants.startLocation?.lng),
            places: AppConstants.selectedPlacesList),
        onSuccess: () async {
          _clear();

          PushNotificationService.pushNotificationToTopic(
              topic: widget.tripEditBean?.tripId,
              title: "${titleController.text} Update",
              body:
                  "Your trip has been updated by the admin. Please check the app for the latest details");

          NotificationService.instance.showNotification(RemoteMessage(
            notification: RemoteNotification(
                android: AndroidNotification(
                  channelId: AppCommonData.androidChannel,
                ),
                title: "Trip Details Updated!",
                body:
                    "The details for ${titleController.text} have been successfully updated"),
          ));

          Navigator.pop(context);
        },
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });
  }

  List<String>? _setMembers() {
    List<String>? tripMembers = widget.tripEditBean?.tripMembers;
    tripMembers?.remove(_teacherId);
    tripMembers?.add(selectTeacherDroDownValue?.id ?? "");
    return tripMembers;
  }
}

class TripEditBean {
  String? title;
  String? tripId;
  String? specialNote;
  String? status;
  String? tripStatus;
  List<String>? tripMembers;
  StartLocation? liveLocation;

  TripEditBean(
      {this.title,
      this.desc,
      this.tripId,
      this.selectTeacher,
      this.specialNote,
      this.liveLocation,
      this.tripStatus,
      this.tripStartDate,
      this.tripEndDate,
      this.startPlace,
      this.tripMembers,
      this.status,
      this.imageUrl,
      this.places});

  String? desc;
  ImageDropDownOption? selectTeacher;
  String? tripStartDate;
  String? tripEndDate;
  PlaceDetails? startPlace;
  String? imageUrl;
  List<PlaceDetails>? places = [];
}
