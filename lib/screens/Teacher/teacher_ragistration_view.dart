import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/student_register_data.dart';
import 'package:tourmate/screens/bottom_nav_bar/waiting_view.dart';
import 'package:tourmate/services/user_register_service.dart';
import 'package:tourmate/services/user_auth_service.dart';
import 'package:tourmate/utils/app_colors.dart';
import '../../cloud_service/notification_service.dart';
import '../../cloud_service/push_service.dart';
import '../../utils/app_images.dart';
import '../../utils/app_messages.dart';
import '../../utils/enums.dart';
import '../../utils/image_cropper.dart';
import '../../utils/navigation_route.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/card_widgets/image_card_widgets.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/page_loading_widget.dart';
import '../../widgets/text_fields/floating_text-field.dart';

class TeacherRegistrationView extends BaseView {
  String? uid;

  TeacherRegistrationView({super.key, this.uid});

  @override
  _TeacherRegistrationViewState createState() =>
      _TeacherRegistrationViewState();
}

class _TeacherRegistrationViewState
    extends BaseViewState<TeacherRegistrationView> {
  int activeStep = 1;
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController gradeController = TextEditingController();
  TextEditingController teacherIdController = TextEditingController();
  final GlobalKey<FormState> identificationFormKey = GlobalKey<FormState>();
  final GlobalKey<FormState> contactFormKey = GlobalKey<FormState>();

  TextEditingController mobileController = TextEditingController();
  TextEditingController cityController = TextEditingController();

  String _imageUrl = "";
  File? _selectedImageFile;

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
    final userAuth = Provider.of<UserAuth>(context);
    return Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        body: SafeArea(
          child: Consumer<UserRegisterService>(
            builder: (_, userRegisterService, __) {
              return userRegisterService.isLoading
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
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(
                              vertical: 1.5.h, horizontal: 3.w),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Visibility(
                                visible: userAuth.userRole != null,
                                child: BoldTextWidget(
                                    title: userAuth.userRole ==
                                            UserRoleType.TEACHER.name
                                        ? "Teacher Registration"
                                        : "Parent Registration"),
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              SubTitleWidget(
                                title:
                                    "Provide the necessary details to create your account and start your adventure with us.",
                                color: AppColors.indicator,
                                size: 11.sp,
                                fontWeight: FontWeight.w500,
                              ),
                            ],
                          ),
                        ),
                        Center(
                          child: SubTitleWidget(
                            title: "$activeStep of 2 Steps",
                            color: AppColors.indicator,
                            size: 11.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Expanded(
                            child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                vertical: 2.h, horizontal: 3.w),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Visibility(
                                    visible: activeStep == 1,
                                    child: Form(
                                      key: identificationFormKey,
                                      child: Container(
                                        padding: EdgeInsets.only(
                                            top: 3.h, left: 5.w, right: 5.w),
                                        decoration: BoxDecoration(
                                          color: AppColors.whiteColor,
                                          borderRadius:
                                              BorderRadius.circular(2.5.w),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Column(
                                              children: [
                                                Center(
                                                  child: InkWell(
                                                    onTap: () {
                                                      showModalBottomSheet(
                                                          context: context,
                                                          enableDrag: true,
                                                          builder: (context) {
                                                            return ImageSelectBottomSheet(
                                                              cameraOnTap:
                                                                  () async {
                                                                Navigator.pop(
                                                                    context);
                                                                File? image =
                                                                    await showCamera();
                                                                setState(() {
                                                                  _selectedImageFile =
                                                                      image;
                                                                });
                                                              },
                                                              galleryOnTap:
                                                                  () async {
                                                                Navigator.pop(
                                                                    context);
                                                                File? image =
                                                                    await showGallery();
                                                                setState(() {
                                                                  _selectedImageFile =
                                                                      image;
                                                                });
                                                              },
                                                              removeOnTap: () {
                                                                setState(() {
                                                                  _imageUrl =
                                                                      "";
                                                                  _selectedImageFile =
                                                                      null;
                                                                });
                                                                Navigator.pop(
                                                                    context);
                                                              },
                                                            );
                                                          });
                                                    },
                                                    child: _imageUrl.isNotEmpty
                                                        ? CircleAvatar(
                                                            radius: 15.w,
                                                            child:
                                                                CachedNetworkImage(
                                                              imageUrl:
                                                                  _imageUrl,
                                                              imageBuilder:
                                                                  (context,
                                                                          imageProvider) =>
                                                                      Container(
                                                                decoration:
                                                                    BoxDecoration(
                                                                  shape: BoxShape
                                                                      .circle,
                                                                  image:
                                                                      DecorationImage(
                                                                    image:
                                                                        imageProvider,
                                                                    fit: BoxFit
                                                                        .cover,
                                                                  ),
                                                                ),
                                                              ),
                                                              placeholder: (context,
                                                                      url) =>
                                                                  CirclePlaceHolder(
                                                                radius: 15.w,
                                                              ),
                                                              errorWidget: (context,
                                                                      url,
                                                                      error) =>
                                                                  CirclePlaceHolder(
                                                                radius: 15.w,
                                                              ),
                                                            ),
                                                          )
                                                        : CircleAvatar(
                                                            backgroundColor:
                                                                AppColors
                                                                    .whiteColor,
                                                            radius: 15.w,
                                                            backgroundImage: _selectedImageFile !=
                                                                    null
                                                                ? FileImage(File(
                                                                    _selectedImageFile!
                                                                        .path))
                                                                : const AssetImage(
                                                                    AppImages
                                                                        .profilePhoto),
                                                          ),
                                                  ),
                                                ),
                                                SizedBox(height: 3.h),
                                                Row(
                                                  children: [
                                                    SubTitleWidget(
                                                      title:
                                                          "Identification Details",
                                                      size: 14.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors
                                                          .primaryBackgroundColor,
                                                    ),
                                                    SizedBox(
                                                      width: 2.w,
                                                    ),
                                                    Flexible(
                                                      child: Divider(
                                                        height: 1.w,
                                                        color:
                                                            AppColors.indicator,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                SizedBox(height: 3.h),
                                                FloatingTextField(
                                                  maxLength: 20,
                                                  controller:
                                                      firstNameController,
                                                  isInfoIconVisible: false,
                                                  keyboardType:
                                                      TextInputType.name,
                                                  textCapitalization:
                                                      TextCapitalization.words,
                                                  password: false,
                                                  autofill: "First Name",
                                                  formatter: [
                                                    FilteringTextInputFormatter
                                                        .allow(
                                                            RegExp('[a-zA-Z]')),
                                                  ],
                                                  onChange: (value) {
                                                    setState(() {
                                                      identificationFormKey
                                                          .currentState!
                                                          .validate();
                                                    });
                                                  },
                                                  validator: (value) {
                                                    if (value == null ||
                                                        value.isEmpty) {
                                                      return AppMessages
                                                          .fillMsg;
                                                    }
                                                    return null;
                                                  },
                                                ),
                                                FloatingTextField(
                                                  textCapitalization:
                                                      TextCapitalization.words,
                                                  maxLength: 20,
                                                  controller:
                                                      lastNameController,
                                                  isInfoIconVisible: false,
                                                  keyboardType:
                                                      TextInputType.name,
                                                  password: false,
                                                  autofill: "Last Name",
                                                  formatter: [
                                                    FilteringTextInputFormatter
                                                        .allow(
                                                            RegExp('[a-zA-Z]')),
                                                  ],
                                                  onChange: (value) {
                                                    setState(() {
                                                      identificationFormKey
                                                          .currentState!
                                                          .validate();
                                                    });
                                                  },
                                                  validator: (value) {
                                                    if (value == null ||
                                                        value.isEmpty) {
                                                      return AppMessages
                                                          .fillMsg;
                                                    }
                                                    return null;
                                                  },
                                                ),
                                                Visibility(
                                                  visible: userAuth.userRole ==
                                                      UserRoleType.TEACHER.name,
                                                  child: Column(
                                                    children: [
                                                      FloatingTextField(
                                                        maxLength: 8,
                                                        controller:
                                                            teacherIdController,
                                                        isInfoIconVisible:
                                                            false,
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                        password: false,
                                                        autofill: "Teacher Id",
                                                        formatter: [
                                                          FilteringTextInputFormatter
                                                              .digitsOnly,
                                                        ],
                                                        onChange: (value) {
                                                          setState(() {
                                                            identificationFormKey
                                                                .currentState!
                                                                .validate();
                                                          });
                                                        },
                                                        validator: (value) {
                                                          if (value == null ||
                                                              value.isEmpty) {
                                                            return AppMessages
                                                                .fillMsg;
                                                          } else if (value
                                                                  .length <
                                                              8) {
                                                            return AppMessages
                                                                .minimumLengthMsg;
                                                          }
                                                          return null;
                                                        },
                                                      ),
                                                      FloatingTextField(
                                                        maxLength: 2,
                                                        controller:
                                                            gradeController,
                                                        isInfoIconVisible:
                                                            false,
                                                        keyboardType:
                                                            TextInputType
                                                                .number,
                                                        password: false,
                                                        autofill: "Grade",
                                                        formatter: [
                                                          FilteringTextInputFormatter
                                                              .digitsOnly,
                                                          RangeInputFormatter(
                                                              minValue: 1,
                                                              maxValue: 13),
                                                        ],
                                                        onChange: (value) {
                                                          setState(() {
                                                            identificationFormKey
                                                                .currentState!
                                                                .validate();
                                                          });
                                                        },
                                                        validator: (value) {
                                                          if (value == null ||
                                                              value.isEmpty) {
                                                            return AppMessages
                                                                .fillMsg;
                                                          }
                                                          return null;
                                                        },
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    )),
                                Visibility(
                                    visible: activeStep == 2,
                                    child: Form(
                                      key: contactFormKey,
                                      child: Container(
                                        padding: EdgeInsets.only(
                                            top: 3.h, left: 5.w, right: 5.w),
                                        decoration: BoxDecoration(
                                          color: AppColors.whiteColor,
                                          borderRadius:
                                              BorderRadius.circular(2.5.w),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Column(
                                              children: [
                                                Row(
                                                  children: [
                                                    SubTitleWidget(
                                                      title: "Contact Details",
                                                      size: 14.sp,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: AppColors
                                                          .primaryBackgroundColor,
                                                    ),
                                                    SizedBox(
                                                      width: 2.w,
                                                    ),
                                                    Flexible(
                                                      child: Divider(
                                                        height: 1.w,
                                                        color:
                                                            AppColors.indicator,
                                                      ),
                                                    )
                                                  ],
                                                ),
                                                SizedBox(height: 3.h),
                                                FloatingTextField(
                                                  maxLength: 10,
                                                  controller: mobileController,
                                                  isInfoIconVisible: false,
                                                  keyboardType:
                                                      TextInputType.number,
                                                  textCapitalization:
                                                      TextCapitalization.words,
                                                  password: false,
                                                  autofill: "Mobile Number",
                                                  formatter: [
                                                    FilteringTextInputFormatter
                                                        .digitsOnly,
                                                  ],
                                                  onChange: (value) {
                                                    setState(() {
                                                      contactFormKey
                                                          .currentState!
                                                          .validate();
                                                    });
                                                  },
                                                  validator: (value) {
                                                    if (value == null ||
                                                        value.isEmpty) {
                                                      return AppMessages
                                                          .fillMsg;
                                                    } else if (value.length <
                                                        10) {
                                                      return AppMessages
                                                          .minimumLengthMobileMsg;
                                                    }
                                                    return null;
                                                  },
                                                ),
                                                FloatingTextField(
                                                  textCapitalization:
                                                      TextCapitalization.words,
                                                  maxLength: 20,
                                                  controller: cityController,
                                                  isInfoIconVisible: false,
                                                  keyboardType:
                                                      TextInputType.name,
                                                  password: false,
                                                  autofill: "City",
                                                  formatter: const [],
                                                  onChange: (value) {
                                                    setState(() {
                                                      contactFormKey
                                                          .currentState!
                                                          .validate();
                                                    });
                                                  },
                                                  validator: (value) {
                                                    if (value == null ||
                                                        value.isEmpty) {
                                                      return AppMessages
                                                          .fillMsg;
                                                    }
                                                    return null;
                                                  },
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    )),
                              ],
                            ),
                          ),
                        )),
                        Padding(
                          padding: EdgeInsets.only(bottom: 1.5.h, top: 1.5.h),
                          child: Row(
                            children: [
                              Visibility(
                                visible: activeStep == 2,
                                child: Flexible(
                                  child: OutLineCommonButton(
                                      buttonLabel: "Back",
                                      width: MediaQuery.sizeOf(context).width /
                                          2.3,
                                      onTap: () {
                                        setState(() {
                                          activeStep = 1;
                                        });
                                      }),
                                ),
                              ),
                              Flexible(
                                child: CommonButton(
                                    buttonLabel: "Next",
                                    width: activeStep == 2
                                        ? MediaQuery.sizeOf(context).width / 2.3
                                        : double.maxFinite,
                                    onTap: () {
                                      if (activeStep == 1) {
                                        if (identificationFormKey.currentState!
                                            .validate()) {
                                          if (_selectedImageFile != null) {
                                            setState(() {
                                              activeStep = 2;
                                            });
                                          } else {
                                            ToastUtils.showCustomToast(
                                                context,
                                                AppMessages.selectProfileImgMsg,
                                                ToastStatus.ERROR);
                                          }
                                        }
                                      } else if (activeStep == 2) {
                                        if (contactFormKey.currentState!
                                            .validate()) {
                                          FocusScope.of(context)
                                              .requestFocus(FocusNode());
                                          userRegisterService.uploadImage(
                                              image: _selectedImageFile,
                                              onSuccess: () {
                                                _nextCall(userRegisterService,
                                                    userAuth);
                                              },
                                              onFail: (error) {
                                                ToastUtils.showCustomToast(
                                                    context,
                                                    error,
                                                    ToastStatus.ERROR);
                                              });
                                        }
                                      }
                                    }),
                              ),
                            ],
                          ),
                        ),
                      ],
                    );
            },
          ),
        ));
  }

  void _nextCall(UserRegisterService userRegisterService, UserAuth userAuth) {
    userRegisterService.updateUser(
        id: widget.uid,
        userRegisterData: UserRegisterData(
            registerDetails: RegisterDetails(
                firstName: firstNameController.text,
                lastName: lastNameController.text,
                teacherId: teacherIdController.text,
                grade: gradeController.text,
                mobileNo: mobileController.text,
                city: cityController.text,
                userImageUrl: userRegisterService.imageUrl)),
        onSuccess: () async {
          await userRegisterService.updateUserActiveStatus(
              widget.uid ?? "", RequestStatus.REQUESTED.name);
          await userRegisterService.fetchUser(widget.uid ?? "");

          if (userAuth.user?.userType == UserRoleType.TEACHER.name) {
            await NotificationService.instance.subscribeToTopic("ALL");
            PushNotificationService.pushNotificationToTopic(
                topic: UserRoleType.ADMIN.name,
                title: "New Teacher request",
                body: "New teacher has been registered.");
          } else {
            PushNotificationService.pushNotificationToTopic(
                topic: UserRoleType.ADMIN.name,
                title: "New Parent request",
                body: "New Parent has been registered.");
          }

          Navigator.pushNamedAndRemoveUntil(
              context,
              Routes.WAITING_VIEW,
              arguments:
                  UserBean(userRoleType: userAuth.userRole, uid: widget.uid),
              (route) => false);
        },
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });
  }

  _fetch() async {
    final userAuth = Provider.of<UserAuth>(context, listen: false);
    await userAuth.fetchUserRole(widget.uid);
  }
}

class RangeInputFormatter extends TextInputFormatter {
  final int minValue;
  final int maxValue;

  RangeInputFormatter({this.minValue = 1, this.maxValue = 13});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }

    int value = int.tryParse(newValue.text) ?? minValue;
    if (value < minValue || value > maxValue) {
      return oldValue;
    }

    return newValue.copyWith(
      text: value.toString(),
    );
  }
}
