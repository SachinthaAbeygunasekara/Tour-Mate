import 'dart:io';
import 'dart:ui';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/screens/Admin/home_view/add_new_trip_view.dart';
import 'package:tourmate/screens/Admin/home_view/payments_view.dart';
import 'package:tourmate/screens/common_screens/user_list_view.dart';
import 'package:tourmate/services/Admin/dashboard_services.dart';
import 'package:tourmate/utils/app_colors.dart';

import '../../../services/Teacher/teachers_services.dart';
import '../../../services/Trip/trip_data_service.dart';
import '../../../services/get_student_data_service.dart';
import '../../../utils/app_constants.dart';
import '../../../utils/app_images.dart';
import '../../../utils/enums.dart';
import '../../../utils/toast_widget.dart';
import '../../../widgets/card_widgets/image_card_widgets.dart';
import '../../../widgets/common/base_view.dart';
import '../../../widgets/common/common_text_widgets.dart';
import '../../../widgets/common_app_bar.dart';
import '../../../widgets/page_loading_widget.dart';
import 'admin_all_trips.dart';
import 'admin_user_accept.dart';

class AdminHomeView extends BaseView {
  const AdminHomeView({super.key});

  @override
  _AdminHomeViewState createState() => _AdminHomeViewState();
}

class _AdminHomeViewState extends BaseViewState<AdminHomeView> {
  List<String> userImageList = [
    "https://th.bing.com/th/id/R.139ba3f17d2966ca1fcfbfe34491d3d6?rik=bgSItoyASVfBIg&riu=http%3a%2f%2fimages.statusfacebook.com%2fprofile_pictures%2fstylish-girls%2fstylish-girls-profile-pictures-06.jpg&ehk=kWv6V6UoRzOKd6EZhppwqyTtbYvzCiWpUxEHHjwKtiY%3d&risl=&pid=ImgRaw&r=0",
    "https://th.bing.com/th/id/OIP.IGNf7GuQaCqz_RPq5wCkPgHaLH?rs=1&pid=ImgDetMain",
    "https://th.bing.com/th/id/R.139ba3f17d2966ca1fcfbfe34491d3d6?rik=bgSItoyASVfBIg&riu=http%3a%2f%2fimages.statusfacebook.com%2fprofile_pictures%2fstylish-girls%2fstylish-girls-profile-pictures-06.jpg&ehk=kWv6V6UoRzOKd6EZhppwqyTtbYvzCiWpUxEHHjwKtiY%3d&risl=&pid=ImgRaw&r=0",
    "https://th.bing.com/th/id/R.139ba3f17d2966ca1fcfbfe34491d3d6?rik=bgSItoyASVfBIg&riu=http%3a%2f%2fimages.statusfacebook.com%2fprofile_pictures%2fstylish-girls%2fstylish-girls-profile-pictures-06.jpg&ehk=kWv6V6UoRzOKd6EZhppwqyTtbYvzCiWpUxEHHjwKtiY%3d&risl=&pid=ImgRaw&r=0",
    "https://th.bing.com/th/id/OIP.IGNf7GuQaCqz_RPq5wCkPgHaLH?rs=1&pid=ImgDetMain",
    "https://th.bing.com/th/id/R.139ba3f17d2966ca1fcfbfe34491d3d6?rik=bgSItoyASVfBIg&riu=http%3a%2f%2fimages.statusfacebook.com%2fprofile_pictures%2fstylish-girls%2fstylish-girls-profile-pictures-06.jpg&ehk=kWv6V6UoRzOKd6EZhppwqyTtbYvzCiWpUxEHHjwKtiY%3d&risl=&pid=ImgRaw&r=0",
  ];
  AdminDashboard? _adminDashboard;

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
    final userDataService = Provider.of<GetStudentDataService>(context);
    final teachersService = Provider.of<TeachersService>(context);
    return Scaffold(
      appBar: const CommonAppBar(
        showAction: true,
        title: "Admin Panel",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<DashboardService>(
          builder: (_, dashboardService, __) {
            return dashboardService.isLoading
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
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 2.h,
                          ),
                          Row(
                            children: [
                              SubTitleWidget(
                                title: "Tasks",
                                size: 14.sp,
                              ),
                              SizedBox(
                                width: 3.w,
                              ),
                              const Expanded(
                                child: Divider(
                                  color: AppColors.indicator,
                                  thickness: 1,
                                ),
                              )
                            ],
                          ),
                          SizedBox(
                            height: 1.5.h,
                          ),
                          ListTile(
                            onTap: () async {
                              await teachersService.fetchTeachers();
                              _clear();
                              PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: AddNewTripView(),
                                withNavBar: false,
                                pageTransitionAnimation:
                                    PageTransitionAnimation.fade,
                              );
                              //  _showBottomSheet();
                            },
                            tileColor: AppColors.whiteColor,
                            contentPadding: EdgeInsets.only(
                                top: 1.h, left: 3.w, right: 3.w, bottom: 1.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2.5.w),
                            ),
                            title: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      AppColors.primaryColor.withOpacity(0.1),
                                  child: Icon(
                                    FontAwesomeIcons.suitcaseRolling,
                                    color: AppColors.primaryColor,
                                    size: 16.sp,
                                  ),
                                ),
                                SizedBox(
                                  width: 5.w,
                                ),
                                SubTitleWidget(
                                  textAlign: TextAlign.center,
                                  title: "Add New Trip",
                                  color: AppColors.primaryTextTitleColor,
                                  size: 11.5.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ],
                            ),
                            trailing: Icon(
                              CupertinoIcons.chevron_right,
                              color: AppColors.indicator,
                              size: 16.sp,
                            ),
                          ),
                          SizedBox(
                            height: 1.3.h,
                          ),
                          ListTile(
                            onTap: () async {
                              await userDataService.fetchAllUsersList(
                                  onFail: (error) {
                                print(error);
                                ToastUtils.showCustomToast(
                                    context, error, ToastStatus.ERROR);
                              }, onSuccess: () {
                                print("success");
                              });
                              PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: AdminUserAcceptView(),
                                withNavBar: false,
                                pageTransitionAnimation:
                                    PageTransitionAnimation.fade,
                              );
                            },
                            tileColor: AppColors.whiteColor,
                            contentPadding: EdgeInsets.only(
                                top: 1.h, left: 3.w, right: 3.w, bottom: 1.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2.5.w),
                            ),
                            title: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      AppColors.primaryColor.withOpacity(0.1),
                                  child: Icon(
                                    FontAwesomeIcons.userGroup,
                                    color: AppColors.primaryColor,
                                    size: 16.sp,
                                  ),
                                ),
                                SizedBox(
                                  width: 5.w,
                                ),
                                SubTitleWidget(
                                  textAlign: TextAlign.center,
                                  title: "User Requests",
                                  color: AppColors.primaryTextTitleColor,
                                  size: 11.5.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ],
                            ),
                            trailing: Icon(
                              CupertinoIcons.chevron_right,
                              color: AppColors.indicator,
                              size: 16.sp,
                            ),
                          ),
                          SizedBox(
                            height: 1.3.h,
                          ),
                          ListTile(
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: const AdminAllTripsView(),
                                withNavBar: false,
                                pageTransitionAnimation:
                                    PageTransitionAnimation.fade,
                              );
                            },
                            tileColor: AppColors.whiteColor,
                            contentPadding: EdgeInsets.only(
                                top: 1.h, left: 3.w, right: 3.w, bottom: 1.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2.5.w),
                            ),
                            title: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      AppColors.primaryColor.withOpacity(0.1),
                                  child: Icon(
                                    FontAwesomeIcons.locationArrow,
                                    color: AppColors.primaryColor,
                                    size: 16.sp,
                                  ),
                                ),
                                SizedBox(
                                  width: 5.w,
                                ),
                                SubTitleWidget(
                                  textAlign: TextAlign.center,
                                  title: "All Trips",
                                  color: AppColors.primaryTextTitleColor,
                                  size: 11.5.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ],
                            ),
                            trailing: Icon(
                              CupertinoIcons.chevron_right,
                              color: AppColors.indicator,
                              size: 16.sp,
                            ),
                          ),
                          SizedBox(
                            height: 1.3.h,
                          ),
                          ListTile(
                            onTap: () {
                              PersistentNavBarNavigator.pushNewScreen(
                                context,
                                screen: AllPaymentsView(),
                                withNavBar: false,
                                pageTransitionAnimation:
                                    PageTransitionAnimation.fade,
                              );
                            },
                            tileColor: AppColors.whiteColor,
                            contentPadding: EdgeInsets.only(
                                top: 1.h, left: 3.w, right: 3.w, bottom: 1.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(2.5.w),
                            ),
                            title: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      AppColors.primaryColor.withOpacity(0.1),
                                  child: Icon(
                                    FontAwesomeIcons.creditCard,
                                    color: AppColors.primaryColor,
                                    size: 16.sp,
                                  ),
                                ),
                                SizedBox(
                                  width: 5.w,
                                ),
                                SubTitleWidget(
                                  textAlign: TextAlign.center,
                                  title: "Payment Requests",
                                  color: AppColors.primaryTextTitleColor,
                                  size: 11.5.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ],
                            ),
                            trailing: Icon(
                              CupertinoIcons.chevron_right,
                              color: AppColors.indicator,
                              size: 16.sp,
                            ),
                          ),
                          SizedBox(
                            height: 1.h,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                height: 2.h,
                              ),
                              Row(
                                children: [
                                  SubTitleWidget(
                                    title: "Details",
                                    size: 14.sp,
                                  ),
                                  SizedBox(
                                    width: 3.w,
                                  ),
                                  const Expanded(
                                    child: Divider(
                                      color: AppColors.indicator,
                                      thickness: 1,
                                    ),
                                  ),
                                  IconButton(
                                      onPressed: () {
                                        _fetch();
                                      },
                                      icon: Icon(Icons.refresh))
                                ],
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              Row(
                                children: [
                                  Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 1.w),
                                    child: SizedBox(
                                      width: MediaQuery.sizeOf(context).width /
                                          3.5,
                                      child: ListTile(
                                        tileColor: AppColors.whiteColor,
                                        contentPadding: EdgeInsets.only(
                                            top: 1.h,
                                            left: 5.w,
                                            right: 5.w,
                                            bottom: 1.h),
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(2.5.w),
                                        ),
                                        title: Column(
                                          children: [
                                            Text(
                                              textAlign: TextAlign.right,
                                              "${_adminDashboard?.studentCount ?? " "}",
                                              style: TextStyle(
                                                  fontSize: 25.sp,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppColors
                                                      .primaryBackgroundColor),
                                            ),
                                            Text(
                                              textAlign: TextAlign.right,
                                              'Students',
                                              style: TextStyle(
                                                  fontSize: 11.sp,
                                                  fontWeight: FontWeight.w500,
                                                  color: AppColors.indicator),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                  Flexible(
                                    child: Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 1.w),
                                      child: SizedBox(
                                        width:
                                            MediaQuery.sizeOf(context).width /
                                                3.5,
                                        child: ListTile(
                                          tileColor: AppColors.whiteColor,
                                          contentPadding: EdgeInsets.only(
                                              top: 1.h,
                                              left: 5.w,
                                              right: 5.w,
                                              bottom: 1.h),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(2.5.w),
                                          ),
                                          title: Column(
                                            children: [
                                              Text(
                                                textAlign: TextAlign.right,
                                                "${_adminDashboard?.teachersCount ?? " "}",
                                                style: TextStyle(
                                                    fontSize: 25.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors
                                                        .primaryBackgroundColor),
                                              ),
                                              Text(
                                                textAlign: TextAlign.right,
                                                'Teachers',
                                                style: TextStyle(
                                                    fontSize: 11.sp,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors.indicator),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Flexible(
                                    child: Padding(
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 1.w),
                                      child: SizedBox(
                                        width:
                                            MediaQuery.sizeOf(context).width /
                                                3.5,
                                        child: ListTile(
                                          tileColor: AppColors.whiteColor,
                                          contentPadding: EdgeInsets.only(
                                              top: 1.h,
                                              left: 5.w,
                                              right: 5.w,
                                              bottom: 1.h),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(2.5.w),
                                          ),
                                          title: Column(
                                            children: [
                                              Text(
                                                textAlign: TextAlign.right,
                                                "${_adminDashboard?.parentCount ?? " "}",
                                                style: TextStyle(
                                                    fontSize: 25.sp,
                                                    fontWeight: FontWeight.w700,
                                                    color: AppColors
                                                        .primaryBackgroundColor),
                                              ),
                                              Text(
                                                textAlign: TextAlign.right,
                                                'Parents',
                                                style: TextStyle(
                                                    fontSize: 11.sp,
                                                    fontWeight: FontWeight.w500,
                                                    color: AppColors.indicator),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(
                                    horizontal: 1.w, vertical: 1.5.h),
                                child: SizedBox(
                                  width: double.maxFinite,
                                  child: ListTile(
                                    tileColor: AppColors.whiteColor,
                                    contentPadding: EdgeInsets.only(
                                        top: 1.h,
                                        left: 5.w,
                                        right: 5.w,
                                        bottom: 1.h),
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                          BorderRadius.circular(2.5.w),
                                    ),
                                    title: Column(
                                      children: [
                                        Text(
                                          textAlign: TextAlign.right,
                                          "${_adminDashboard?.tripCount ?? " "}",
                                          style: TextStyle(
                                              fontSize: 25.sp,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors
                                                  .primaryBackgroundColor),
                                        ),
                                        Text(
                                          textAlign: TextAlign.right,
                                          'All Trips',
                                          style: TextStyle(
                                              fontSize: 11.sp,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.indicator),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
          },
        ),
      ),
    );
  }

  void _clear() {
    setState(() {
      AppConstants.selectedPlacesList.clear();
      AppConstants.startLocation = null;
    });
  }

  Future<void> _fetch() async {
    await Provider.of<TripDataService>(context, listen: false).fetchTripList(
        onFail: (e) {
      print(e);
    }, onSuccess: () {
      print("Trip success");
    });
    _adminDashboard =
        await Provider.of<DashboardService>(context, listen: false)
            .fetchCounts();
  }
}
