import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../models/request/all_users_data.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../utils/common_data.dart';
import '../../widgets/card_widgets/image_card_widgets.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/page_loading_widget.dart';

class FilterUserListView extends StatefulWidget {
  TabController tabController;
  List<Tab> tabs;
  void Function(int index) onTapUserReq;
  void Function(int index) onTapUserApr;
  List<AllUsersData>? userDetailsListRequested;
  List<AllUsersData>? userDetailsListApproved;

  FilterUserListView({
    super.key,
    required this.tabController,
    required this.userDetailsListRequested,
    required this.userDetailsListApproved,
    required this.tabs,
    required this.onTapUserReq,
    required this.onTapUserApr,
  });

  @override
  State<FilterUserListView> createState() => _FilterUserListViewState();
}

class _FilterUserListViewState extends State<FilterUserListView> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          color: AppColors.scaffoldBackground,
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
                ///Requested
                SingleChildScrollView(
                  child: widget.userDetailsListRequested != null &&
                          widget.userDetailsListRequested!.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(vertical: 2.h),
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: widget.userDetailsListRequested?.length,
                            itemBuilder: (context, index) {
                              AllUsersData? user =
                                  widget.userDetailsListRequested?[index];
                              return Padding(
                                padding: EdgeInsets.only(bottom: 1.h),
                                child: ListTile(
                                  tileColor: AppColors.whiteColor,
                                  onTap: () {
                                    widget.onTapUserReq(index);
                                  },
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 0.1.h, horizontal: 3.w),
                                  leading: CircleAvatar(
                                    radius: 7.w,
                                    child: CachedNetworkImage(
                                      imageUrl:
                                          user?.registerDetails?.userImageUrl ??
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
                                        radius: 7.w,
                                      ),
                                      errorWidget: (context, url, error) =>
                                          CirclePlaceHolder(
                                        radius: 7.w,
                                      ),
                                    ),
                                  ),
                                  trailing: Icon(
                                    color: AppColors.indicator,
                                    CupertinoIcons.check_mark_circled,
                                    size: 20.sp,
                                  ),
                                  title: Text(
                                    '${user?.registerDetails?.firstName ?? ""} ${user?.registerDetails?.lastName ?? ""}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.normal,
                                    ),
                                    softWrap: true,
                                  ),
                                  subtitle: Padding(
                                    padding: EdgeInsets.only(top: 0.1.h),
                                    child: Text(
                                      user?.userType ?? "",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 11.sp,
                                          color: AppColors.indicator),
                                    ),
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
                                            title: "Empty Requests",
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
                                                "You currently have no new user requests",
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

                ///Approved
                SingleChildScrollView(
                  child: widget.userDetailsListApproved != null &&
                          widget.userDetailsListApproved!.isNotEmpty
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: ListView.builder(
                            padding: EdgeInsets.symmetric(vertical: 2.h),
                            physics: const NeverScrollableScrollPhysics(),
                            shrinkWrap: true,
                            itemCount: widget.userDetailsListApproved?.length,
                            itemBuilder: (context, index) {
                              AllUsersData? user =
                                  widget.userDetailsListApproved?[index];
                              return Padding(
                                padding: EdgeInsets.only(bottom: 1.h),
                                child: ListTile(
                                  tileColor: AppColors.whiteColor,
                                  onTap: () {
                                    widget.onTapUserApr(index);
                                  },
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  contentPadding: EdgeInsets.symmetric(
                                      vertical: 0.1.h, horizontal: 3.w),
                                  leading: CircleAvatar(
                                    radius: 7.w,
                                    child: CachedNetworkImage(
                                      imageUrl:
                                          user?.registerDetails?.userImageUrl ??
                                              "",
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
                                        radius: 7.w,
                                      ),
                                      errorWidget: (context, url, error) =>
                                          CirclePlaceHolder(
                                        radius: 7.w,
                                      ),
                                    ),
                                  ),
                                  title: Text(
                                    '${user?.registerDetails?.firstName ?? ""} ${user?.registerDetails?.lastName ?? ""}',
                                    style: TextStyle(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.normal,
                                    ),
                                    softWrap: true,
                                  ),
                                  trailing: Icon(
                                    color: Colors.green,
                                    CupertinoIcons.check_mark_circled,
                                    size: 20.sp,
                                  ),
                                  subtitle: Padding(
                                    padding: EdgeInsets.only(top: 0.1.h),
                                    child: Text(
                                      user?.userType ?? "",
                                      style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 11.sp,
                                          color: AppColors.indicator),
                                    ),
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
                                            title: "Empty Requests",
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
                                                "You currently have no new user requests",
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
