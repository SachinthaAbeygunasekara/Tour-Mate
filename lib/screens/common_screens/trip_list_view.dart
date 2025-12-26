import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../models/Trip/trip_details_list.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../utils/app_messages.dart';
import '../../widgets/card_widgets/trip_card_widget.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/page_loading_widget.dart';

class FilterTripListView extends StatefulWidget {
  TabController tabController;
  List<Tab> tabs;
  void Function(int index) onTapTripPast;
  void Function(int index) onTapTripCurrent;
  void Function(int index) onTapTripFuture;
  List<TripDetailsList>? tripDetailsListPast;
  List<TripDetailsList>? tripDetailsListCurrent;
  List<TripDetailsList>? tripDetailsListFuture;
  String userId;

  FilterTripListView({
    super.key,
    required this.tabController,
    required this.tripDetailsListPast,
    required this.tripDetailsListCurrent,
    required this.tripDetailsListFuture,
    required this.tabs,
    required this.onTapTripPast,
    required this.onTapTripCurrent,
    required this.onTapTripFuture,
    required this.userId,
  });

  @override
  State<FilterTripListView> createState() => _FilterTripListViewState();
}

class _FilterTripListViewState extends State<FilterTripListView> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          child: TabBar(
              padding: EdgeInsets.only(bottom: 1.h, top: 0.5.h),
              controller: widget.tabController,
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
              tabs: widget.tabs,
              onTap: (index) async {
                setState(() {
                  widget.tabController.animateTo(index);
                });
              }),
        ),
        Expanded(
          child: TabBarView(
              controller: widget.tabController,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                ///PAST
                SingleChildScrollView(
                  child: widget.tripDetailsListPast != null &&
                          widget.tripDetailsListPast!.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(vertical: 2.h),
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: widget.tripDetailsListPast?.length,
                            itemBuilder: (context, index) {
                              bool isJoined = widget
                                      .tripDetailsListPast?[index].tripMembers
                                      ?.contains(widget.userId) ??
                                  false;
                              return Padding(
                                padding: EdgeInsets.only(bottom: 2.h),
                                child: InkWell(
                                  onTap: () {
                                    widget.onTapTripPast(index);
                                  },
                                  child: TripCardWidget(
                                    imageUrl: widget.tripDetailsListPast?[index]
                                            .bannerUrl ??
                                        "",
                                    title: widget
                                        .tripDetailsListPast?[index].title,
                                    subTitle: widget
                                        .tripDetailsListPast?[index].startDate,
                                    bannerVisibility: isJoined,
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
                                            title: "No Trips Found",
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
                                            title: AppMessages.noTripsMsg,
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
                ),

                ///Current
                SingleChildScrollView(
                  child: widget.tripDetailsListCurrent != null &&
                          widget.tripDetailsListCurrent!.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(vertical: 2.h),
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: widget.tripDetailsListCurrent?.length,
                            itemBuilder: (context, index) {
                              bool isJoined = widget
                                      .tripDetailsListCurrent?[index]
                                      .tripMembers
                                      ?.contains(widget.userId) ??
                                  false;
                              return Padding(
                                padding: EdgeInsets.only(bottom: 2.h),
                                child: InkWell(
                                  onTap: () {
                                    widget.onTapTripCurrent(index);
                                  },
                                  child: TripCardWidget(
                                    imageUrl: widget
                                            .tripDetailsListCurrent?[index]
                                            .bannerUrl ??
                                        "",
                                    title: widget
                                        .tripDetailsListCurrent?[index].title,
                                    subTitle: widget
                                        .tripDetailsListCurrent?[index]
                                        .startDate,
                                    bannerVisibility: isJoined,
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
                                            title: "No Trips Found",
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
                                            title: AppMessages.noTripsMsg,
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
                ),

                ///FUTURE
                SingleChildScrollView(
                  child: widget.tripDetailsListFuture != null &&
                          widget.tripDetailsListFuture!.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(vertical: 2.h),
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: widget.tripDetailsListFuture?.length,
                            itemBuilder: (context, index) {
                              bool isJoined = widget
                                      .tripDetailsListFuture?[index].tripMembers
                                      ?.contains(widget.userId) ??
                                  false;
                              return Padding(
                                padding: EdgeInsets.only(bottom: 2.h),
                                child: InkWell(
                                  onTap: () {
                                    widget.onTapTripFuture(index);
                                  },
                                  child: TripCardWidget(
                                    imageUrl: widget
                                            .tripDetailsListFuture?[index]
                                            .bannerUrl ??
                                        "",
                                    title: widget
                                        .tripDetailsListFuture?[index].title,
                                    subTitle: widget
                                        .tripDetailsListFuture?[index]
                                        .startDate,
                                    bannerVisibility: isJoined,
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
                                            title: "No Trips Found",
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
                                            title: AppMessages.noTripsMsg,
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
                ),
              ]),
        ),
      ],
    );
  }
}
