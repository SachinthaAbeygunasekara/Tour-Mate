import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/utils/app_colors.dart';
import '../../cloud_service/local_storage.dart';
import '../../models/all_student_data.dart';
import '../../services/get_student_data_service.dart';
import '../../utils/app_images.dart';
import '../../utils/app_messages.dart';
import '../../utils/common_data.dart';
import '../../utils/enums.dart';
import '../../utils/image_cropper.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/card_widgets/image_card_widgets.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/common_app_bar.dart';
import '../../widgets/page_loading_widget.dart';
import '../../widgets/text_fields/floating_text-field.dart';
import '../account_registraion/account_registration_view.dart';

class PersonalInfoView extends BaseView {
  AllStudentData? allStudentData;

  PersonalInfoView({super.key, this.allStudentData});

  @override
  _PersonalInfoViewState createState() => _PersonalInfoViewState();
}

class _PersonalInfoViewState extends BaseViewState<PersonalInfoView> {
  TextEditingController mobileController = TextEditingController();
  TextEditingController firstNameController = TextEditingController();
  TextEditingController lastNameController = TextEditingController();
  TextEditingController gradeController = TextEditingController();
  TextEditingController studentIdController = TextEditingController();
  TextEditingController teacherIdController = TextEditingController();
  final GlobalKey<FormState> identificationFormKey = GlobalKey<FormState>();
  TextEditingController emailController = TextEditingController();
  File? _selectedImageFile;
  String _imageUrl = "";
  LocalDataSource _appSharedData = LocalDataSource();
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
    if (mounted) {
      _setData();
    }
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(
        title: "Edit Profile Details",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<GetStudentDataService>(
          builder: (_, getStudentDataService, __) {
            return getStudentDataService.isLoading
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
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ///personal
                      Expanded(
                        child: SingleChildScrollView(
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                                horizontal: 5.w, vertical: 2.h),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Form(
                                  key: identificationFormKey,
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
                                                              _imageUrl = "";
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
                                                              _imageUrl = "";
                                                              _selectedImageFile =
                                                                  image;
                                                            });
                                                          },
                                                          removeOnTap: () {
                                                            setState(() {
                                                              _imageUrl = "";
                                                              _selectedImageFile =
                                                                  null;
                                                            });
                                                            Navigator.pop(
                                                                context);
                                                          },
                                                        );
                                                      });
                                                },
                                                child: Stack(
                                                  children: [
                                                    _imageUrl.isNotEmpty
                                                        ? CircleAvatar(
                                                            radius: 14.w,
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
                                                                radius: 14.w,
                                                              ),
                                                              errorWidget: (context,
                                                                      url,
                                                                      error) =>
                                                                  CirclePlaceHolder(
                                                                radius: 14.w,
                                                              ),
                                                            ),
                                                          )
                                                        : CircleAvatar(
                                                            backgroundColor:
                                                                AppColors
                                                                    .whiteColor,
                                                            radius: 14.w,
                                                            backgroundImage: _selectedImageFile !=
                                                                    null
                                                                ? FileImage(File(
                                                                    _selectedImageFile!
                                                                        .path))
                                                                : const AssetImage(
                                                                    AppImages
                                                                        .profilePhoto),
                                                          ),
                                                    Positioned(
                                                        bottom: 0,
                                                        right: 10,
                                                        child: CircleAvatar(
                                                            radius: 4.w,
                                                            backgroundColor:
                                                                AppColors
                                                                    .whiteColor,
                                                            child: Icon(
                                                              Icons.camera_alt,
                                                              color: AppColors
                                                                  .primaryColor,
                                                              size: 14.sp,
                                                            )))
                                                  ],
                                                )),
                                          ),
                                          SizedBox(height: 3.h),
                                          Row(
                                            children: [
                                              SubTitleWidget(
                                                title: "Identification Details",
                                                size: 14.sp,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors
                                                    .primaryBackgroundColor,
                                              ),
                                              SizedBox(
                                                width: 2.w,
                                              ),
                                              Flexible(
                                                child: Divider(
                                                  height: 1.w,
                                                  color: AppColors.indicator,
                                                ),
                                              )
                                            ],
                                          ),
                                          SizedBox(height: 3.h),
                                          FloatingTextField(
                                            maxLength: 20,
                                            controller: firstNameController,
                                            isInfoIconVisible: false,
                                            keyboardType: TextInputType.name,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            password: false,
                                            autofill: "First Name",
                                            formatter: [
                                              FilteringTextInputFormatter.allow(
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
                                                return AppMessages.fillMsg;
                                              }
                                              return null;
                                            },
                                          ),
                                          FloatingTextField(
                                            textCapitalization:
                                                TextCapitalization.words,
                                            maxLength: 20,
                                            controller: lastNameController,
                                            isInfoIconVisible: false,
                                            keyboardType: TextInputType.name,
                                            password: false,
                                            autofill: "Last Name",
                                            formatter: [
                                              FilteringTextInputFormatter.allow(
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
                                                return AppMessages.fillMsg;
                                              }
                                              return null;
                                            },
                                          ),
                                          Visibility(
                                            visible: widget
                                                    .allStudentData?.userType ==
                                                UserRoleType.STUDENT.name,
                                            child: FloatingTextField(
                                              maxLength: 8,
                                              controller: studentIdController,
                                              isInfoIconVisible: false,
                                              keyboardType:
                                                  TextInputType.number,
                                              password: false,
                                              autofill: "Student Id",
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
                                                  return AppMessages.fillMsg;
                                                } else if (value.length < 8) {
                                                  return AppMessages
                                                      .minimumLengthMsg;
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          Visibility(
                                            visible: widget
                                                    .allStudentData?.userType ==
                                                UserRoleType.TEACHER.name,
                                            child: FloatingTextField(
                                              maxLength: 8,
                                              controller: teacherIdController,
                                              isInfoIconVisible: false,
                                              keyboardType:
                                                  TextInputType.number,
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
                                                  return AppMessages.fillMsg;
                                                } else if (value.length < 8) {
                                                  return AppMessages
                                                      .minimumLengthMsg;
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          Visibility(
                                            visible: widget
                                                    .allStudentData?.userType !=
                                                UserRoleType.PARENT.name,
                                            child: FloatingTextField(
                                              maxLength: 2,
                                              controller: gradeController,
                                              isInfoIconVisible: false,
                                              keyboardType:
                                                  TextInputType.number,
                                              password: false,
                                              autofill: "Grade",
                                              formatter: [
                                                FilteringTextInputFormatter
                                                    .digitsOnly,
                                                RangeInputFormatter(
                                                    minValue: 1, maxValue: 13),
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
                                                  return AppMessages.fillMsg;
                                                }
                                                return null;
                                              },
                                            ),
                                          ),
                                          Row(
                                            children: [
                                              SubTitleWidget(
                                                title: "Contact Details",
                                                size: 14.sp,
                                                fontWeight: FontWeight.w600,
                                                color: AppColors
                                                    .primaryBackgroundColor,
                                              ),
                                              SizedBox(
                                                width: 2.w,
                                              ),
                                              Flexible(
                                                child: Divider(
                                                  height: 1.w,
                                                  color: AppColors.indicator,
                                                ),
                                              )
                                            ],
                                          ),
                                          SizedBox(height: 3.h),
                                          FloatingTextField(
                                            maxLength: 10,
                                            controller: mobileController,
                                            isInfoIconVisible: false,
                                            keyboardType: TextInputType.number,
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
                                                identificationFormKey
                                                    .currentState!
                                                    .validate();
                                              });
                                            },
                                            validator: (value) {
                                              if (value == null ||
                                                  value.isEmpty) {
                                                return AppMessages.fillMsg;
                                              } else if (value.length < 10) {
                                                return AppMessages
                                                    .minimumLengthMobileMsg;
                                              }
                                              return null;
                                            },
                                          ),
                                          SizedBox(
                                            height: 0.5.h,
                                          ),
                                          FloatingTextField(
                                            readonly: true,
                                            maxLength: 10,
                                            controller: emailController,
                                            isInfoIconVisible: false,
                                            keyboardType:
                                                TextInputType.emailAddress,
                                            textCapitalization:
                                                TextCapitalization.words,
                                            password: false,
                                            autofill: "Email Address",
                                            onChange: (value) {},
                                            validator: (value) {
                                              return null;
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 1.5.h, top: 1.5.h),
                        child: Row(
                          children: [
                            OutLineCommonButton(
                                buttonLabel: "Cancel",
                                width: MediaQuery.sizeOf(context).width / 2.3,
                                onTap: () {
                                  Navigator.pop(context);
                                }),
                            Flexible(
                              child: CommonButton(
                                  buttonType: identificationFormKey
                                                  .currentState !=
                                              null &&
                                          identificationFormKey.currentState!
                                              .validate()
                                      ? ButtonType.ENABLED
                                      : ButtonType.DISABLED,
                                  buttonLabel: "Update",
                                  width: MediaQuery.sizeOf(context).width / 2.3,
                                  onTap: () {
                                    if (identificationFormKey.currentState!
                                        .validate()) {
                                      if (_selectedImageFile == null &&
                                          _imageUrl == "") {
                                        ToastUtils.showCustomToast(
                                            context,
                                            AppMessages.selectProfileImgMsg,
                                            ToastStatus.ERROR);
                                      } else {
                                        _selectedImageFile != null
                                            ? getStudentDataService.uploadImage(
                                                image: _selectedImageFile,
                                                onSuccess: () {
                                                  _imageUrl =
                                                      getStudentDataService
                                                          .imageUrl;
                                                  updateStudentDetails(
                                                      getStudentDataService);
                                                },
                                                onFail: (error) {
                                                  ToastUtils.showCustomToast(
                                                      context,
                                                      error,
                                                      ToastStatus.ERROR);
                                                })
                                            : updateStudentDetails(
                                                getStudentDataService);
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
      ),
    );
  }

  Future<void> _setData() async {
    _userData = await _appSharedData.getUserData();
    setState(() {
      _imageUrl = widget.allStudentData?.registerDetails?.userImageUrl ?? "";
      mobileController.text =
          widget.allStudentData?.registerDetails?.mobileNo ?? "";
      firstNameController.text =
          widget.allStudentData?.registerDetails?.firstName ?? "";
      lastNameController.text =
          widget.allStudentData?.registerDetails?.lastName ?? "";
      gradeController.text =
          widget.allStudentData?.registerDetails?.grade ?? "";
      studentIdController.text =
          widget.allStudentData?.registerDetails?.studentId ?? "";
      emailController.text = widget.allStudentData?.email ?? "";
      teacherIdController.text =
          widget.allStudentData?.registerDetails?.teacherId ?? "";
    });
  }

  void updateStudentDetails(GetStudentDataService studentData) {
    studentData.updateStudentDetails(
        studentDetails: AllStudentData(
            userType: widget.allStudentData?.userType,
            id: _userData?.id,
            email: emailController.text,
            connectionCode: widget.allStudentData?.connectionCode,
            connections: widget.allStudentData?.connections,
            registerDetails: RegisterDetails(
                teacherId: teacherIdController.text,
                firstName: firstNameController.text,
                lastName: lastNameController.text,
                studentId: studentIdController.text,
                mobileNo: mobileController.text,
                grade: gradeController.text,
                userImageUrl: _selectedImageFile != null
                    ? studentData.imageUrl
                    : _imageUrl)),
        onSuccess: () async {
          await studentData.fetchStudentDetails(_userData?.id ?? "");
          Navigator.pop(context);
        },
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });
  }
}
