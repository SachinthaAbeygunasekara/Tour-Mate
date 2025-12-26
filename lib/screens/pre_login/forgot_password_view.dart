import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/services/user_auth_service.dart';
import 'package:tourmate/utils/app_colors.dart';

import '../../models/user_data.dart';
import '../../utils/app_images.dart';
import '../../utils/app_messages.dart';
import '../../utils/app_validator.dart';
import '../../utils/enums.dart';
import '../../utils/navigation_route.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/buttons/back_button.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/page_loading_widget.dart';
import '../../widgets/text_fields/floating_text-field.dart';

class ForgotPasswordView extends BaseView {
  const ForgotPasswordView({super.key});

  @override
  _ForgotPasswordState createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends BaseViewState<ForgotPasswordView> {
  TextEditingController emailController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AppValidator appValidator = AppValidator();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      body: Center(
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
                          padding: EdgeInsets.symmetric(vertical: 5.h),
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
                                padding: EdgeInsets.only(left: 5.w, right: 5.w),
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.only(bottom: 2.h),
                                      child: SvgPicture.asset(
                                        width: 40.w,
                                        AppImages.forgotPassword,
                                      ),
                                    ),
                                    BoldTextWidget(
                                        title: "Forgot Your Password?"),
                                    SizedBox(
                                      height: 1.5.h,
                                    ),
                                    FloatingTextField(
                                      controller: emailController,
                                      isInfoIconVisible: false,
                                      keyboardType: TextInputType.emailAddress,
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
                                          return AppMessages.invalidEmailMsg;
                                        } else if (email != null &&
                                            email.trim() == "") {
                                          return AppMessages.fillMsg;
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
                                    bottom: 2.h,
                                    right: 2.w,
                                    top: 3.h),
                                child: CommonButton(
                                    buttonLabel: "Reset Password",
                                    width: 100.w,
                                    onTap: () {
                                      if (formKey.currentState!.validate()) {
                                        FocusScope.of(context)
                                            .requestFocus(FocusNode());
                                        userAuth.passwordReset(
                                            userData: UserData(
                                              email: emailController.text,
                                            ),
                                            onSuccess: () {
                                              Navigator.pop(context);
                                              ToastUtils.showCustomToast(
                                                  context,
                                                  AppMessages.resetPasswordMsg,
                                                  ToastStatus.SUCCESS);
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
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                                child: SubTitleWidget(
                                    title:
                                        "Please enter the email address associated with your account and We will email you a link to reset your password."),
                              ),
                              SizedBox(
                                height: 2.5.h,
                              ),
                              BackButtonWidget(
                                onPressed: () {
                                  Navigator.pop(context, false);
                                },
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
    );
  }
}
