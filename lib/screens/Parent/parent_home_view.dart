import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import '../../services/weather/weather_service.dart';
import '../../widgets/weather/weather_card.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/request/all_users_data.dart';
import 'package:tourmate/services/Trip/trip_data_service.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/enums.dart';

import '../../../cloud_service/push_service.dart';
import '../../../models/payment/paymets_with_users.dart';
import '../../../services/user_register_service.dart';
import '../../../utils/app_images.dart';
import '../../../widgets/bottom_sheet/bottom_sheet.dart';
import '../../../widgets/card_widgets/image_card_widgets.dart';
import '../../../widgets/common/base_view.dart';
import '../../../widgets/common/common_button.dart';
import '../../../widgets/common/common_text_widgets.dart';
import '../../../widgets/common_app_bar.dart';
import '../../../widgets/page_loading_widget.dart';
import '../../../widgets/text_fields/floating_text-field.dart';
import '../../cloud_service/local_storage.dart';
import '../../services/get_student_data_service.dart';
import '../../utils/common_data.dart';
import '../../utils/navigation_route.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/card_widgets/trip_card_widget.dart';
import '../trip_views/trip_detail_view.dart';

class ParentHomeView extends BaseView {
  ParentHomeView({
    super.key,
  });

  @override
  _ParentHomeViewState createState() => _ParentHomeViewState();
}

class _ParentHomeViewState extends BaseViewState<ParentHomeView> {
  LocalDataSource _appSharedData = LocalDataSource();

  @override
  void initState() {
    super.initState();
    if (mounted) {
      Future.delayed(const Duration(milliseconds: 10)).then(
        (value) => _fetch(),
      );
    }
    // Trigger weather fetch after first frame to avoid calling async work inside build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Provider.of<WeatherService>(context, listen: false).fetchWeather();
      } catch (e) {
        // ignore
      }
    });
  }

  @override
  Widget buildView(BuildContext context) {
    final userData = Provider.of<GetStudentDataService>(context);
    return Scaffold(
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
                          pageLoading: AppImages.walking,
                        ),
                      ),
                      Align(
                          alignment: Alignment.center,
                          child: PageLoadingWidget()),
                    ],
                  )
                : SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(
                          height: 1.h,
                        ),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Flexible(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TitleTextWidget(
                                      title:
                                          "Hi, ${userData.user?.registerDetails?.firstName ?? ""} ${userData.user?.registerDetails?.lastName ?? ""}",
                                      color: AppColors.primaryTextTitleColor,
                                      fontWeight: FontWeight.w500,
                                      size: 14.sp,
                                    ),
                                    TitleTextWidget(
                                      title: greeting(),
                                      color: AppColors.indicator,
                                      fontWeight: FontWeight.w400,
                                      size: 12.sp,
                                    ),
                                  ],
                                ),
                              ),
                              SizedBox(width: 2.w),
                              Consumer<WeatherService>(
                                builder: (context, weatherService, _) {
                                  return WeatherCard(
                                    weather: weatherService.currentWeather,
                                    isLoading: weatherService.isLoading,
                                    error: weatherService.error,
                                    onRefresh: () => weatherService.refresh(),
                                  );
                                },
                              ),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, Routes.ACCOUNT_VIEW,
                                      arguments: true);
                                },
                                child: CircleAvatar(
                                  radius: 6.w,
                                  child: CachedNetworkImage(
                                    imageUrl: userData.user?.registerDetails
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
                                      radius: 6.w,
                                    ),
                                    errorWidget: (context, url, error) =>
                                        CirclePlaceHolder(
                                      radius: 6.w,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        SizedBox(
                          height: 1.5.h,
                        ),
                        Visibility(
                          visible: userData.user?.connections != null &&
                              userData.user!.connections!.isEmpty,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 5.h,
                              ),
                              SizedBox(
                                height: MediaQuery.sizeOf(context).height / 1.3,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 5.w),
                                      child: Container(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 3.w, vertical: 3.h),
                                        decoration: BoxDecoration(
                                            color: AppColors.whiteColor,
                                            borderRadius:
                                                BorderRadius.circular(2.5.w)),
                                        child: Column(
                                          children: [
                                            BoldTextWidget(
                                              title: "Empty Connection",
                                              color: AppColors
                                                  .primaryBackgroundColor,
                                              size: 14.sp,
                                              fontWeight: FontWeight.w600,
                                            ),
                                            SizedBox(
                                              height: 2.h,
                                            ),
                                            SubTitleWidget(
                                              textAlign: TextAlign.center,
                                              title:
                                                  "It looks like you haven't completed the connection with your child yet. Please click the button to establish a secure connection and access all features.",
                                              color: AppColors.indicator,
                                              size: 13.sp,
                                              fontWeight: FontWeight.normal,
                                            ),
                                            SizedBox(
                                              height: 2.h,
                                            ),
                                            CircleAvatar(
                                              radius: 5.5.w,
                                              backgroundColor: AppColors
                                                  .primaryBackgroundColor,
                                              child: IconButton(
                                                  onPressed: () {
                                                    Navigator.pushNamed(
                                                            context,
                                                            Routes
                                                                .SEARCH_CONNECTION_VIEW)
                                                        .then(
                                                      (value) {
                                                        if (value == true) {}
                                                      },
                                                    );
                                                  },
                                                  icon: const Icon(
                                                    Icons.arrow_forward,
                                                    color: Colors.white,
                                                  )),
                                            )
                                          ],
                                        ),
                                      ),
                                    ),
                                    SizedBox(
                                      height: 3.h,
                                    ),
                                    PageLoadingWidget(
                                      pageLoading: AppImages.walking,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Visibility(
                          visible: userData.user?.connections != null &&
                              userData.user!.connections!.isNotEmpty,
                          child: tripDataService.joinedTripDetailsList !=
                                      null &&
                                  tripDataService
                                      .joinedTripDetailsList!.isNotEmpty
                              ? Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 3.w),
                                  child: ListView.builder(
                                    padding:
                                        EdgeInsets.symmetric(vertical: 2.h),
                                    physics:
                                        const NeverScrollableScrollPhysics(),
                                    shrinkWrap: true,
                                    itemCount: tripDataService
                                        .joinedTripDetailsList?.length,
                                    itemBuilder: (context, index) {
                                      return Padding(
                                        padding: EdgeInsets.only(bottom: 2.h),
                                        child: InkWell(
                                          onTap: () {
                                            _callTripById(
                                                tripDataService
                                                    .joinedTripDetailsList?[
                                                        index]
                                                    .tripId,
                                                tripDataService,
                                                true);
                                          },
                                          child: TripCardWidget(
                                            imageUrl: tripDataService
                                                    .joinedTripDetailsList?[
                                                        index]
                                                    .bannerUrl ??
                                                "",
                                            title: tripDataService
                                                .joinedTripDetailsList?[index]
                                                .title,
                                            subTitle: tripDataService
                                                .joinedTripDetailsList?[index]
                                                .startDate,
                                            bannerVisibility: false,
                                            bannerText: "Joined",
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    SizedBox(
                                      height: 5.h,
                                    ),
                                    SizedBox(
                                      height:
                                          MediaQuery.sizeOf(context).height /
                                              1.3,
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 5.w),
                                            child: Container(
                                              padding: EdgeInsets.symmetric(
                                                  horizontal: 3.w,
                                                  vertical: 3.h),
                                              decoration: BoxDecoration(
                                                  color: AppColors.whiteColor,
                                                  borderRadius:
                                                      BorderRadius.circular(
                                                          2.5.w)),
                                              child: Column(
                                                children: [
                                                  BoldTextWidget(
                                                    title: "Trips Not Found",
                                                    color: AppColors
                                                        .primaryBackgroundColor,
                                                    size: 14.sp,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                  SizedBox(
                                                    height: 2.h,
                                                  ),
                                                  SubTitleWidget(
                                                    textAlign: TextAlign.center,
                                                    title:
                                                        "It looks like your child hasn't registered for any trips yet. ",
                                                    color: AppColors.indicator,
                                                    size: 13.sp,
                                                    fontWeight:
                                                        FontWeight.normal,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            height: 3.h,
                                          ),
                                          PageLoadingWidget(
                                            pageLoading: AppImages.walking,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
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

  Future<void> _fetch() async {
    final userData = Provider.of<GetStudentDataService>(context, listen: false);
    if (userData.user?.connections != null &&
        userData.user!.connections!.isNotEmpty) {
      bool? hasChildId = await _appSharedData.hasChildId();
      if (hasChildId != true) {
        await _appSharedData
            .setChildId(userData.user?.connections?.first ?? "");
      }
      await Provider.of<TripDataService>(context, listen: false)
          .fetchTripListAgainstUserId(
              userId: userData.user?.connections?.first,
              onFail: (error) {
                ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
              });
    }
  }

  Future<void> _callTripById(
      String? tripId, TripDataService tripDataService, bool? isJoined) async {
    await tripDataService.fetchTripById(
        tripId: tripId,
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });
    await tripDataService.fetchTripDetailsWithUsers(
        tripId: tripId,
        onSuccess: () {},
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });

    if (mounted) {
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: TripDetailView(
          tripId: tripId,
        ),
        withNavBar: false,
        pageTransitionAnimation: PageTransitionAnimation.fade,
      );
    }
  }
}
