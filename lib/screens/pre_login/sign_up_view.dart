import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/user_data.dart';
import 'package:tourmate/services/user_auth_service.dart';
import 'package:tourmate/utils/enums.dart';

import '../../cloud_service/local_storage.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_constants.dart';
import '../../utils/app_images.dart';
import '../../utils/app_messages.dart';
import '../../utils/app_validator.dart';
import '../../utils/common_data.dart';
import '../../utils/navigation_route.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/buttons/back_button.dart';
import '../../widgets/card_widgets/common_list_tile_option.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';
import '../../widgets/common/common_text_widgets.dart';

import '../../widgets/page_loading_widget.dart';
import '../../widgets/pop_up_widgets/drop_down_option_pop_up.dart';
import '../../widgets/text_fields/floating_text-field.dart';

class SignUpView extends BaseView {
  SignUpView({super.key});

  @override
  _SignUpState createState() => _SignUpState();
}

class _SignUpState extends BaseViewState<SignUpView>
    with SingleTickerProviderStateMixin {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();
  final AppValidator appValidator = AppValidator();
  LocalDataSource _appSharedData = LocalDataSource();

  @override
  void initState() {
    clearValues();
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
            child: Lottie.asset(
              AppImages.noTrips,
              repeat: true,
              fit: BoxFit.cover,
              width: MediaQuery.sizeOf(context).width,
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
                                      top: 4.h,
                                    ),
                                    child: Column(
                                      children: [
                                        BoldTextWidget(title: "TourMate"),
                                        SizedBox(
                                          height: 1.h,
                                        ),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SubTitleWidget(
                                                title:
                                                    "Already have an account?"),
                                            SizedBox(
                                              width: 1.5.w,
                                            ),
                                            InkWell(
                                              splashColor:
                                                  AppColors.primaryColor,
                                              onTap: () {
                                                Navigator.pushReplacementNamed(
                                                    context, Routes.LOGIN_VIEW);
                                              },
                                              child: SubTitleWidget(
                                                fontWeight: FontWeight.w600,
                                                title: "Login",
                                                color: AppColors
                                                    .secondaryPrimaryColor,
                                              ),
                                            ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 2.5.h,
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            AppConstants.userRoleDroDownValue !=
                                                    null
                                                ? Material(
                                                    color: Colors.transparent,
                                                    child: ListTile(
                                                      onTap: () {
                                                        showDialog(
                                                          barrierColor:
                                                              colorScheme
                                                                  .primary
                                                                  .withOpacity(
                                                                      0.7),
                                                          context: context,
                                                          builder: (_) =>
                                                              const DropDownOptionsPopUpWidget(),
                                                        ).then((value) =>
                                                            setState(() {}));
                                                      },
                                                      selectedTileColor: AppColors
                                                          .primaryBackgroundColor,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                              vertical: 0.5.h,
                                                              horizontal: 5.w),
                                                      leading: Icon(
                                                        CupertinoIcons
                                                            .checkmark_alt_circle,
                                                        color: AppColors
                                                            .secondaryPrimaryColor,
                                                        size: 14.sp,
                                                      ),
                                                      title: Text(
                                                        AppConstants
                                                                .userRoleDroDownValue
                                                                ?.title ??
                                                            "",
                                                        style: TextStyle(
                                                            fontSize: 11.sp,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: AppColors
                                                                .whiteColor),
                                                      ),
                                                      trailing: Icon(
                                                        AppConstants
                                                            .userRoleDroDownValue
                                                            ?.iconData,
                                                        color: AppColors
                                                            .whiteColor,
                                                        size: 13.sp,
                                                      ),
                                                      selected: true,
                                                      shape:
                                                          RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(2.w),
                                                        side: BorderSide(
                                                            color: colorScheme
                                                                .primary,
                                                            width: 0.3.w),
                                                      ),
                                                    ),
                                                  )
                                                : CommonListTileOptionWidget(
                                                    onTap: () {
                                                      showDialog(
                                                        barrierColor:
                                                            colorScheme.primary
                                                                .withOpacity(
                                                                    0.7),
                                                        context: context,
                                                        builder: (_) =>
                                                            const DropDownOptionsPopUpWidget(),
                                                      ).then((value) =>
                                                          setState(() {}));
                                                    },
                                                    title: "Select User Type",
                                                  ),
                                          ],
                                        ),
                                        SizedBox(
                                          height: 3.h,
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
                                        FloatingTextField(
                                          controller: confirmPasswordController,
                                          isInfoIconVisible: false,
                                          password: true,
                                          title: "",
                                          autofill: "Confirm Password",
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
                                            } else if (password != null &&
                                                password.trim() != "" &&
                                                password.length >= 8 &&
                                                password !=
                                                    passwordController.text) {
                                              return AppMessages
                                                  .missMatchPasswordMsg;
                                            }
                                            return null;
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.only(
                                      left: 2.w,
                                      bottom: 2.5.h,
                                      right: 2.w,
                                    ),
                                    child: CommonButton(
                                        buttonLabel: "Sign Up",
                                        width: 100.w,
                                        onTap: () async {
                                          if (formKey.currentState!
                                              .validate()) {
                                            FocusScope.of(context)
                                                .requestFocus(FocusNode());
                                            AppConstants.userRoleDroDownValue !=
                                                    null
                                                ? userAuth.signUp(
                                                    userData: UserData(
                                                        token:
                                                            await _appSharedData
                                                                .getPushToken(),
                                                        userType: AppConstants
                                                            .userRoleDroDownValue
                                                            ?.id,
                                                        email: emailController
                                                            .text,
                                                        password:
                                                            passwordController
                                                                .text,
                                                        status: false,
                                                        connectionCode:
                                                            _setConnectionCode(
                                                                AppConstants
                                                                    .userRoleDroDownValue
                                                                    ?.id),
                                                        requestStatus:
                                                            RequestStatus
                                                                .PENDING.name),
                                                    onSuccess: () {
                                                      Navigator.pushNamedAndRemoveUntil(
                                                          context,
                                                          AppConstants.userRoleDroDownValue
                                                                          ?.id ==
                                                                      UserRoleType
                                                                          .TEACHER
                                                                          .name ||
                                                                  AppConstants
                                                                          .userRoleDroDownValue
                                                                          ?.id ==
                                                                      UserRoleType
                                                                          .PARENT
                                                                          .name
                                                              ? Routes
                                                                  .TEACHER_REGISTRATION_VIEW
                                                              : Routes
                                                                  .ACCOUNT_REGISTRATION_VIEW,
                                                          arguments: userAuth
                                                              .auth
                                                              .currentUser
                                                              ?.uid,
                                                          (route) => false);
                                                    },
                                                    onFail: (error) {
                                                      ToastUtils
                                                          .showCustomToast(
                                                              context,
                                                              error,
                                                              ToastStatus
                                                                  .ERROR);
                                                    })
                                                : ToastUtils.showCustomToast(
                                                    context,
                                                    AppMessages
                                                        .selectUserRoleMsg,
                                                    ToastStatus.WARNING);
                                          }
                                        }),
                                  ),
                                  BackButtonWidget(
                                    onPressed: () {
                                      Navigator.pop(context, false);
                                    },
                                  ),
                                  SizedBox(
                                    height: 3.h,
                                  )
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

  void clearValues() {
    if (mounted) {
      setState(() {
        AppConstants.userRoleDroDownValue = null;
      });
    }
  }

  _setConnectionCode(String? userRole) {
    if (userRole == UserRoleType.STUDENT.name) {
      return generateRandomId(10);
    } else {
      return "";
    }
  }
}
