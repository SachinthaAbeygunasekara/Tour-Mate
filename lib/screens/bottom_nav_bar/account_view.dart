import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/screens/Student/connection_view.dart';
import 'package:tourmate/screens/bottom_nav_bar/personal_info.dart';
import 'package:tourmate/screens/common_screens/trip_history_view.dart';
import 'package:tourmate/screens/pre_login/splash_view.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/enums.dart';
import '../../cloud_service/local_storage.dart';
import '../../models/all_student_data.dart';
import '../../services/get_student_data_service.dart';
import '../../utils/app_images.dart';
import '../../utils/common_data.dart';
import '../../widgets/card_widgets/image_card_widgets.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/common_app_bar.dart';
import '../../widgets/page_loading_widget.dart';
import '../Admin/home_view/payments_view.dart';
import '../Parent/search_connection_view.dart';

class AccountView extends BaseView {
  final bool? showAppBar;

  const AccountView({super.key, this.showAppBar = false});

  @override
  _AccountViewState createState() => _AccountViewState();
}

class _AccountViewState extends BaseViewState<AccountView> {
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
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: widget.showAppBar == true
          ? const CommonAppBar(
              title: "My Account",
            )
          : null,
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                ///personal

                Consumer<GetStudentDataService>(
                  builder: (_, studentData, __) {
                    // userData = studentData.user;
                    // Show loading only if the provider is loading AND we don't have cached user data.
                    if (studentData.isLoading && _userData == null) {
                      return Stack(
                        children: [
                          Positioned(
                            bottom: 0,
                            child: PageLoadingWidget(
                              pageLoading: AppImages.walking,
                            ),
                          ),
                          Align(alignment: Alignment.center, child: PageLoadingWidget()),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 14.w,
                          backgroundColor: AppColors.whiteColor,
                          child: CachedNetworkImage(
                            imageUrl: studentData.user?.registerDetails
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
                              radius: 14.w,
                            ),
                            errorWidget: (context, url, error) =>
                                CirclePlaceHolder(
                              radius: 14.w,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 2.h,
                        ),
                        TitleTextWidget(
                          title:
                              "${studentData.user?.registerDetails?.firstName ?? ""} ${studentData.user?.registerDetails?.lastName ?? ""}",
                          color: AppColors.primaryBackgroundColor,
                          fontWeight: FontWeight.w700,
                          size: 16.sp,
                        ),
                        SizedBox(
                          height: 4.h,
                        ),
                        MenuListTileWidget(
                          colorScheme: colorScheme,
                          icon: CupertinoIcons.person,
                          title: "Personal Info",
                          onTap: () {
                            PersistentNavBarNavigator.pushNewScreen(
                              context,
                              screen: PersonalInfoView(
                                allStudentData: studentData.user,
                              ),
                              withNavBar: false,
                              pageTransitionAnimation:
                                  PageTransitionAnimation.fade,
                            );
                          },
                        ),
                        Visibility(
                          visible: studentData.user?.userType ==
                              UserRoleType.STUDENT.name,
                          child: MenuListTileWidget(
                              colorScheme: colorScheme,
                              icon: CupertinoIcons.add_circled,
                              title: "Connect With Parent",
                              onTap: () {
                                PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: ConnectionView(
                                    allStudentData: studentData.user,
                                  ),
                                  withNavBar: false,
                                  pageTransitionAnimation:
                                      PageTransitionAnimation.fade,
                                );
                              }),
                        ),
                        Visibility(
                          visible: studentData.user?.userType ==
                                  UserRoleType.STUDENT.name ||
                              studentData.user?.userType ==
                                  UserRoleType.TEACHER.name,
                          child: MenuListTileWidget(
                              colorScheme: colorScheme,
                              icon: CupertinoIcons.location_circle,
                              title: "Trip History",
                              onTap: () {
                                PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: TripHistoryView(),
                                  withNavBar: false,
                                  pageTransitionAnimation:
                                      PageTransitionAnimation.fade,
                                );
                              }),
                        ),
                        Visibility(
                          visible: studentData.user?.userType ==
                              UserRoleType.PARENT.name,
                          child: MenuListTileWidget(
                              colorScheme: colorScheme,
                              icon: CupertinoIcons.add_circled,
                              title: "Connect with child",
                              onTap: () {
                                PersistentNavBarNavigator.pushNewScreen(
                                  context,
                                  screen: SearchConnectionView(),
                                  withNavBar: false,
                                  pageTransitionAnimation:
                                      PageTransitionAnimation.fade,
                                );
                              }),
                        ),
                        // Replace the Visibility for "View Payments" with a Builder that
                        // checks both the provider user and the locally cached _userData.
                        Builder(
                          builder: (context) {
                            final bool visible = (studentData.user?.userType ==
                                        UserRoleType.STUDENT.name) ||
                                    (studentData.user?.userType ==
                                        UserRoleType.PARENT.name) ||
                                    (_userData?.userType ==
                                        UserRoleType.STUDENT.name) ||
                                    (_userData?.userType ==
                                        UserRoleType.PARENT.name);

                            if (!visible) return SizedBox();

                            return MenuListTileWidget(
                                colorScheme: colorScheme,
                                icon: CupertinoIcons.creditcard,
                                title: "View Payments",
                                onTap: () async {
                                  String? filterId;

                                  // Prefer the provider user info; fall back to locally cached user
                                  final String? effectiveUserType =
                                      studentData.user?.userType ??
                                          _userData?.userType;

                                  if (effectiveUserType ==
                                      UserRoleType.PARENT.name) {
                                    // For parents, try to get the selected child id from local storage
                                    try {
                                      filterId = await _appSharedData.getChildId();
                                    } catch (_) {
                                      filterId = _userData?.id ??
                                          studentData.user?.id;
                                    }
                                  } else {
                                    // For students (and other roles that should see payments), use their own id
                                    filterId = studentData.user?.id ?? _userData?.id;
                                  }

                                  PersistentNavBarNavigator.pushNewScreen(
                                    context,
                                    screen: AllPaymentsView(
                                      filterPayments: filterId,
                                    ),
                                    withNavBar: false,
                                    pageTransitionAnimation:
                                        PageTransitionAnimation.fade,
                                  );
                                });
                          },
                        ),
                        MenuListTileWidget(
                            colorScheme: colorScheme,
                            icon: Icons.logout,
                            title: "Logout",
                            onTap: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Exit App'),
                                  content: const Text(
                                      'Are you sure you want to exit the application?'),
                                  actions: <Widget>[
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context)
                                              .pop(false),
                                      child: const Text('No'),
                                    ),
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text('Yes'),
                                    ),
                                  ],
                                ),
                              ).then(
                                (value) async {
                                  if (value == true) {
                                    await _appSharedData.clearAll();
                                    if (mounted) {
                                      PersistentNavBarNavigator
                                          .pushNewScreen(
                                        context,
                                        screen: const SplashView(),
                                        withNavBar: false,
                                        pageTransitionAnimation:
                                            PageTransitionAnimation.fade,
                                      );
                                    }
                                  }
                                },
                              );
                            }),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  _fetch() async {
    _userData = await _appSharedData.getUserData();
    setState(() {});

    await Provider.of<GetStudentDataService>(context, listen: false)
        .fetchStudentDetails(_userData?.id ?? "");
  }
}

class MenuListTileWidget extends StatelessWidget {
  const MenuListTileWidget({
    super.key,
    required this.colorScheme,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final ColorScheme colorScheme;
  final IconData? icon;
  final String? title;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          onTap: onTap,
          tileColor: AppColors.whiteColor,
          contentPadding:
              EdgeInsets.only(top: 1.2.h, left: 3.w, right: 3.w, bottom: 1.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2.5.w),
          ),
          title: SubTitleWidget(
            title: title,
            color: AppColors.primaryTextTitleColor,
            size: 12.sp,
            fontWeight: FontWeight.normal,
          ),
          leading: Icon(
            icon,
            color: AppColors.primaryBackgroundColor,
            size: 20.sp,
          ),
          trailing: Icon(
            CupertinoIcons.chevron_right,
            color: AppColors.indicator,
            size: 14.sp,
          ),
        ),
        SizedBox(
          height: 1.5.h,
        ),
      ],
    );
  }
}

class IconCardWidget extends StatelessWidget {
  const IconCardWidget({
    super.key,
    required this.colorScheme,
    required this.name,
    required this.icon,
    this.onTap,
  });

  final ColorScheme colorScheme;
  final String name;
  final IconData icon;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18.sp,
          ),
          Text(
            name,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
                fontSize: 11.sp,
                fontWeight: FontWeight.w500,
                color: colorScheme.primary),
          ),
        ],
      ),
    );
  }
}
