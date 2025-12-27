import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/services/Teacher/teacher_register_service.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_images.dart';
import 'package:tourmate/utils/app_messages.dart';
import 'package:tourmate/widgets/page_loading_widget.dart';
import '../../services/user_register_service.dart';
import '../../utils/enums.dart';
import '../../utils/navigation_route.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';
import '../../widgets/common/common_text_widgets.dart';

class WaitingView extends BaseView {
  UserBean userBean;

  WaitingView({super.key, required this.userBean});

  @override
  _WaitingViewState createState() => _WaitingViewState();
}

class _WaitingViewState extends BaseViewState<WaitingView> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primaryBackgroundColor,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              Consumer<UserRegisterService>(
                builder: (_, userRegisterService, __) {
                  return userRegisterService.user?.requestStatus !=
                          RequestStatus.APPROVED.name
                      ? Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 5.h,
                              ),
                              BoldTextWidget(
                                title: "Pending Approval",
                                color: AppColors.whiteColor,
                                size: 14.sp,
                                fontWeight: FontWeight.w600,
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              SubTitleWidget(
                                textAlign: TextAlign.center,
                                title: AppMessages.requestWaitingMsg,
                                color: AppColors.indicator,
                                size: 13.sp,
                                fontWeight: FontWeight.normal,
                              ),
                              SizedBox(
                                height: 3.h,
                              ),
                              PageLoadingWidget(),
                              SizedBox(
                                height: 2.h,
                              ),
                              CommonButton(
                                buttonLabel: "Back to Login",
                                width: 100.w,
                                onTap: () {
                                  Navigator.pushNamedAndRemoveUntil(
                                    context,
                                    Routes.LOGIN_VIEW,
                                        (route) => false,
                                  );
                                },
                              ),

                            ],
                          ),
                        )
                      : Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: Column(
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 5.h,
                                  ),
                                  BoldTextWidget(
                                    title: "Account Approved!",
                                    color: AppColors.whiteColor,
                                    size: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  SizedBox(
                                    height: 2.h,
                                  ),
                                  SubTitleWidget(
                                    textAlign: TextAlign.center,
                                    title: AppMessages.requestApprovedMsg,
                                    color: AppColors.indicator,
                                    size: 13.sp,
                                    fontWeight: FontWeight.normal,
                                  ),
                                  PageLoadingWidget(
                                    pageLoading: AppImages.verifiedAnim,
                                  ),
                                ],
                              ),
                              SizedBox(
                                height: 2.h,
                              ),
                              CircleAvatar(
                                radius: 10.w,
                                backgroundColor: AppColors.whiteColor,
                                child: IconButton(
                                    onPressed: () {
                                      Navigator.pushNamedAndRemoveUntil(context,
                                          Routes.LOGIN_VIEW, (route) => false);
                                    },
                                    icon: Icon(
                                      Icons.arrow_forward,
                                      size: 25.sp,
                                      color: AppColors.primaryBackgroundColor,
                                    )),
                              )
                            ],
                          ),
                        );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class BannerPlaceHolder extends StatelessWidget {
  const BannerPlaceHolder({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Lottie.asset(
        AppImages.loadingAnimation,
        height: MediaQuery.sizeOf(context).height / 3,
        fit: BoxFit.fill,
      ),
    );
  }
}

class UserBean {
  String? uid;
  String? userRoleType;

  UserBean({this.uid, required this.userRoleType});
}
