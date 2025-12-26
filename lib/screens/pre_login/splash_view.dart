import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/all_student_data.dart';
import 'package:tourmate/models/request/all_users_data.dart';
import 'package:tourmate/utils/app_images.dart';

import '../../cloud_service/local_storage.dart';
import '../../cloud_service/notification_service.dart';
import '../../services/get_student_data_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/enums.dart';
import '../../utils/navigation_route.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/page_loading_widget.dart';
import '../bottom_nav_bar/waiting_view.dart';

class SplashView extends BaseView {
  const SplashView({super.key});

  @override
  _SplashViewState createState() => _SplashViewState();
}

class _SplashViewState extends BaseViewState<SplashView> {
  LocalDataSource _appSharedData = LocalDataSource();

  @override
  initState() {
    _checkPushToken();
    super.initState();
  }

  _navigate() {
    Navigator.pushNamedAndRemoveUntil(
        context, Routes.LOGIN_VIEW, (route) => false);
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Center(
              child: Image.asset(
            AppImages.logo,
            width: 250,
          )),
          Center(
            child: RichText(
                text: TextSpan(
                    text: "Tour",
                    style: TextStyle(
                        fontSize: 30.sp,
                        color: AppColors.blackColor,
                        fontWeight: FontWeight.w700),
                    children: [
                  TextSpan(
                    text: "Mate",
                    style: TextStyle(
                        fontSize: 30.sp,
                        color: AppColors.primaryColor,
                        fontWeight: FontWeight.w700),
                  ),
                ])),
          ),
        ],
      ),
    );
  }

  Future<void> _checkPushToken() async {
    bool? hasPushToken = await _appSharedData.hasPushToken();
    if (hasPushToken != true) {
      await NotificationService.instance.getPushToken().then(
            (value) => Future.delayed(const Duration(seconds: 3))
                .then((value) => _navigate()),
          );
    } else {
      bool? hasUserData = await _appSharedData.hasUserData();

      if (hasUserData != true) {
        Future.delayed(const Duration(seconds: 3)).then((value) => _navigate());
      } else {
        Future.delayed(const Duration(seconds: 1)).then((value) =>  _setNavigate());

      }
    }
  }

  Future<void> _setNavigate() async {
    AllStudentData? _user = await _appSharedData.getUserData();
    setState(() {});

    if (_user?.requestStatus == RequestStatus.APPROVED.name) {
      await Provider.of<GetStudentDataService>(context, listen: false)
          .fetchStudentDetails(_user?.id ?? "");

      if (_user?.userType == UserRoleType.ADMIN.name) {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.ADMIN_HOME_VIEW, (route) => false);
        await NotificationService.instance
            .subscribeToTopic(UserRoleType.ADMIN.name);
      } else if (_user?.userType == UserRoleType.TEACHER.name) {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.BOTTOM_NAV_VIEW, (route) => false);
      } else if (_user?.userType == UserRoleType.STUDENT.name) {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.BOTTOM_NAV_VIEW, (route) => false);
      } else {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.PARENT_HOME_VIEW, (route) => false);
      }
    } else if (_user?.requestStatus == RequestStatus.PENDING.name) {
      Navigator.pushNamedAndRemoveUntil(
          context,
          _user?.userType == UserRoleType.TEACHER.name ||
                  _user?.userType == UserRoleType.PARENT.name
              ? Routes.TEACHER_REGISTRATION_VIEW
              : Routes.ACCOUNT_REGISTRATION_VIEW,
          arguments: _user?.id,
          (route) => false);
    } else if (_user?.requestStatus == RequestStatus.REQUESTED.name) {
      Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.WAITING_VIEW,
          arguments: UserBean(userRoleType: _user?.userType, uid: _user?.id),
          (route) => false);
    }
  }
}
