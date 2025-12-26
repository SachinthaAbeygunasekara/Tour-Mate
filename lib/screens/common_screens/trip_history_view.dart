import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/services/Trip/trip_data_service.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/common_data.dart';
import 'package:tourmate/utils/enums.dart';

import '../../../utils/app_images.dart';
import '../../../widgets/common/base_view.dart';
import '../../../widgets/common/common_text_widgets.dart';
import '../../../widgets/common_app_bar.dart';
import '../../../widgets/page_loading_widget.dart';
import '../../cloud_service/local_storage.dart';
import '../../models/all_student_data.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/card_widgets/trip_card_widget.dart';
import '../trip_views/trip_detail_view.dart';

class TripHistoryView extends BaseView {
  TripHistoryView({
    super.key,
  });

  @override
  _TripHistoryViewState createState() => _TripHistoryViewState();
}

class _TripHistoryViewState extends BaseViewState<TripHistoryView> {
  LocalDataSource _appSharedData = LocalDataSource();
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
    if (mounted) {
      Future.delayed(const Duration(milliseconds: 10)).then(
        (value) => _fetch(),
      );
    }
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(
        title: "View Trip History",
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
                        tripDataService.joinedTripDetailsList != null &&
                                tripDataService
                                    .joinedTripDetailsList!.isNotEmpty
                            ? Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                                child: ListView.builder(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  physics: const NeverScrollableScrollPhysics(),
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
                                                  .joinedTripDetailsList?[index]
                                                  .tripId,
                                              tripDataService,
                                              true);
                                        },
                                        child: TripCardWidget(
                                          imageUrl: tripDataService
                                                  .joinedTripDetailsList?[index]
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
                                        MediaQuery.sizeOf(context).height / 1.3,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5.w),
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 3.w, vertical: 3.h),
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
                                                      "It looks like you haven't registered for any trips yet. ",
                                                  color: AppColors.indicator,
                                                  size: 13.sp,
                                                  fontWeight: FontWeight.normal,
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
                      ],
                    ),
                  );
          },
        ),
      ),
    );
  }

  Future<void> _fetch() async {
    _userData = await _appSharedData.getUserData();
    setState(() {});
    await Provider.of<TripDataService>(context, listen: false)
        .fetchTripListAgainstUserId(
            userId: _userData?.id,
            onFail: (error) {
              ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
            });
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
