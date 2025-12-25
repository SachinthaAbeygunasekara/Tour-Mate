import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/user_data.dart';
import 'package:tourmate/services/user_auth_service.dart';
import 'package:tourmate/utils/common_data.dart';

import '../../cloud_service/local_storage.dart';
import '../../cloud_service/notification_service.dart';
import '../../models/all_student_data.dart';
import '../../services/get_student_data_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../../utils/app_messages.dart';
import '../../utils/app_validator.dart';
import '../../utils/enums.dart';
import '../../utils/navigation_route.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';
import '../../widgets/common/common_text_widgets.dart';

import '../../widgets/page_loading_widget.dart';
import '../../widgets/text_fields/floating_text-field.dart';
import '../bottom_nav_bar/waiting_view.dart';

class LogInView extends BaseView {
  const LogInView({super.key});

  @override
  _LogInState createState() => _LogInState();
}

class _LogInState extends BaseViewState<LogInView> {
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AppValidator appValidator = AppValidator();
  LocalDataSource _appSharedData = LocalDataSource();
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: Stack(
        children: [
          Lottie.asset(
            AppImages.balloon,
            repeat: true,
            fit: BoxFit.fitWidth,
            width: MediaQuery.sizeOf(context).width,
          ),
          Positioned(
            bottom: 0,
            child: PageLoadingWidget(
              pageLoading: AppImages.noTrips,
            ),
          ),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 5.w),
                child: Form(
                  key: formKey,
                  child: Consumer<UserAuth>(
                    builder: (_, userAuth, __) {
                      return userAuth.isLoading
                          ? PageLoadingWidget()
                          : Container(
                              decoration: BoxDecoration(
                                color: colorScheme.secondary,
                                borderRadius: BorderRadius.circular(8),
                                boxShadow: [
                                  BoxShadow(
                                    color: colorScheme.shadow.withOpacity(0.1),
                                    spreadRadius: 8,
                                    blurRadius: 25,
                                    offset: const Offset(
                                        0, 0), // changes position of shadow
                                  ),
                                ],
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: 5.w,
                                      right: 5.w,
                                      top: 5.h,
                                    ),
                                    child: Column(
                                      children: [
                                        BoldTextWidget(title: "TourMate"),
                                        SizedBox(
                                          height: 2.h,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SubTitleWidget(
                                                title:
                                                    "Don't have an account?"),
                                            SizedBox(
                                              width: 1.5.w,
                                            ),
                                            InkWell(
                                              splashColor:
                                                  AppColors.primaryColor,
                                              onTap: () {
                                                Navigator.pushNamed(
                                                    context, Routes.SIGN_UP);
                                              },
                                              child: SubTitleWidget(
                                                fontWeight: FontWeight.w600,
                                                title: "Sign Up",
                                                color: AppColors
                                                    .secondaryPrimaryColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 2.5.h,
                                        ),
                                        FloatingTextField(
                                          controller: emailController,
                                          isInfoIconVisible: false,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          password: false,
                                          title: "",
                                          autofill: "Email address",
                                          formatter: [
                                            FilteringTextInputFormatter.deny(
                                                RegExp(r"\s"))
                                          ],
                                          onChange: (value) {
                                            setState(() {
                                              formKey.currentState!.validate();
                                            });
                                          },
                                          validator: (email) {
                                            if (email != null &&
                                                email.trim() != "" &&
                                                !appValidator
                                                    .validateEmail(email)) {
                                              return AppMessages
                                                  .invalidEmailMsg;
                                            } else if (email != null &&
                                                email.trim() == "") {
                                              return AppMessages.fillMsg;
                                            }
                                            return null;
                                          },
                                        ),
                                        FloatingTextField(
                                          controller: passwordController,
                                          isInfoIconVisible: false,
                                          password: true,
                                          title: "",
                                          autofill: "Password",
                                          formatter: [
                                            FilteringTextInputFormatter.deny(
                                                RegExp(r"\s"))
                                          ],
                                          onChange: (value) {
                                            setState(() {
                                              formKey.currentState!.validate();
                                            });
                                          },
                                          validator: (password) {
                                            if (password != null &&
                                                password.trim() != "" &&
                                                password.length < 8) {
                                              return AppMessages
                                                  .password8CharMsg;
                                            } else if (password != null &&
                                                password.trim() == "") {
                                              return AppMessages.fillMsg;
                                            }
                                            return null;
                                          },
                                        ),
                                        Align(
                                          alignment: Alignment.topRight,
                                          child: Padding(
                                            padding:
                                                EdgeInsets.only(bottom: 3.h),
                                            child: InkWell(
                                              onTap: () {
                                                Navigator.pushNamed(context,
                                                    Routes.FORGOT_PASSWORD);
                                              },
                                              child: Text(
                                                "Forgot password?",
                                                style: TextStyle(
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor: colorScheme
                                                        .primary
                                                        .withOpacity(0.6),
                                                    fontSize: 12.sp,
                                                    fontWeight: FontWeight.w500,
                                                    color: colorScheme.primary
                                                        .withOpacity(0.6)),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                        left: 2.w, bottom: 5.h, right: 2.w),
                                    child: CommonButton(
                                        buttonLabel: "Login",
                                        width: 100.w,
                                        onTap: () {
                                          if (formKey.currentState!
                                              .validate()) {
                                            FocusScope.of(context)
                                                .requestFocus(FocusNode());
                                            userAuth.signIn(
                                                userData: UserData(
                                                    email: emailController.text,
                                                    password: passwordController
                                                        .text),
                                                onSuccess: () async {
                                                  await userAuth.fetchUserRole(
                                                      userAuth.user?.id);
                                                  setUerData(userAuth);
                                                },
                                                onFail: (error) {
                                                  ToastUtils.showCustomToast(
                                                      context,
                                                      error,
                                                      ToastStatus.ERROR);
                                                });
                                          }
                                        }),
                                  ),
                                ],
                              ),
                            );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> setUerData(UserAuth userAuth) async {
    await _appSharedData.setUserData(AllStudentData(
      id: userAuth.user?.id,
      email: userAuth.user?.email,
      userType: userAuth.user?.userType,
      requestStatus: userAuth.user?.requestStatus,
    ));

    await Provider.of<GetStudentDataService>(context, listen: false)
        .updateUserPushToken(
      onFail: (error) {},
      userId: userAuth.user?.id,
      pushToken: await _appSharedData.getPushToken(),
    );

    if (userAuth.user?.requestStatus == RequestStatus.APPROVED.name) {
      await Provider.of<GetStudentDataService>(context, listen: false)
          .fetchStudentDetails(userAuth.user?.id ?? "");

      if (userAuth.user?.userType == UserRoleType.ADMIN.name) {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.ADMIN_HOME_VIEW, (route) => false);
        await NotificationService.instance
            .subscribeToTopic(UserRoleType.ADMIN.name);
      } else if (userAuth.user?.userType == UserRoleType.TEACHER.name) {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.BOTTOM_NAV_VIEW, (route) => false);
      } else if (userAuth.user?.userType == UserRoleType.STUDENT.name) {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.BOTTOM_NAV_VIEW, (route) => false);
      } else {
        Navigator.pushNamedAndRemoveUntil(
            context, Routes.PARENT_HOME_VIEW, (route) => false);
      }
    } else if (userAuth.user?.requestStatus == RequestStatus.PENDING.name) {
      Navigator.pushNamedAndRemoveUntil(
          context,
          userAuth.user?.userType == UserRoleType.TEACHER.name ||
                  userAuth.user?.userType == UserRoleType.PARENT.name
              ? Routes.TEACHER_REGISTRATION_VIEW
              : Routes.ACCOUNT_REGISTRATION_VIEW,
          arguments: userAuth.auth.currentUser?.uid,
          (route) => false);
    } else if (userAuth.user?.requestStatus == RequestStatus.REQUESTED.name) {
      Navigator.pushNamedAndRemoveUntil(
          context,
          Routes.WAITING_VIEW,
          arguments: UserBean(
              userRoleType: userAuth.user?.userType, uid: userAuth.user?.id),
          (route) => false);
    }
  }
}
