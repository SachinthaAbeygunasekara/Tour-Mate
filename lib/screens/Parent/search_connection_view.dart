import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/request/all_users_data.dart';
import 'package:tourmate/services/Trip/trip_data_service.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_constants.dart';
import 'package:tourmate/utils/common_data.dart';
import 'package:tourmate/utils/enums.dart';

import '../../../cloud_service/push_service.dart';
import '../../../models/payment/paymets_with_users.dart';
import '../../../services/user_register_service.dart';
import '../../../utils/app_images.dart';
import '../../../widgets/bottom_sheet/bottom_sheet.dart';
import '../../../widgets/card_widgets/image_card_widgets.dart';
import '../../../widgets/common/base_view.dart';
import '../../../widgets/common/common_button.dart';
import '../../../widgets/common/common_text_widgets.dart';
import '../../../widgets/common_app_bar.dart';
import '../../../widgets/page_loading_widget.dart';
import '../../../widgets/text_fields/floating_text-field.dart';
import '../../cloud_service/local_storage.dart';
import '../../cloud_service/notification_service.dart';
import '../../models/all_student_data.dart';
import '../../services/get_student_data_service.dart';
import '../../utils/app_messages.dart';
import '../../utils/toast_widget.dart';

class SearchConnectionView extends BaseView {
  SearchConnectionView({
    super.key,
  });

  @override
  _SearchConnectionViewState createState() => _SearchConnectionViewState();
}

class _SearchConnectionViewState extends BaseViewState<SearchConnectionView> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  TextEditingController codeController = TextEditingController();
  AllUsersData? _selectedUser;
  LocalDataSource _appSharedData = LocalDataSource();
  bool _showButtons = false;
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
    return Scaffold(
      appBar: const CommonAppBar(
        title: "Connect with child",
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
                : SingleChildScrollView(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: Column(
                        children: [
                          Visibility(
                            visible: _selectedUser == null,
                            child: Column(
                              children: [
                                SizedBox(
                                  height: 3.h,
                                ),
                                SubTitleWidget(
                                  textAlign: TextAlign.center,
                                  title:
                                      "Enter your child's code to locate and begin monitoring their tourMate activity",
                                  color: AppColors.indicator,
                                  size: 12.sp,
                                  fontWeight: FontWeight.normal,
                                ),
                                SizedBox(
                                  height: 3.5.h,
                                ),
                                Padding(
                                  padding:
                                      EdgeInsets.symmetric(horizontal: 3.w),
                                  child: Form(
                                    key: formKey,
                                    child: FloatingTextField(
                                      maxLength: 10,
                                      controller: codeController,
                                      isInfoIconVisible: false,
                                      keyboardType: TextInputType.text,
                                      password: false,
                                      title: "",
                                      autofill: "Enter child's code",
                                      formatter: [
                                        FilteringTextInputFormatter.deny(
                                            RegExp(r"\s"))
                                      ],
                                      onChange: (value) {
                                        setState(() {
                                          formKey.currentState?.validate();
                                        });
                                      },
                                      validator: (value) {
                                        if (value != null &&
                                            value.trim() == "") {
                                          return AppMessages.fillMsg;
                                        } else if (value != null &&
                                            value.length < 10) {
                                          return "Invalid code length. Please enter a 10-character code.";
                                        }
                                        return null;
                                      },
                                    ),
                                  ),
                                ),
                                CircleAvatar(
                                  radius: 6.w,
                                  backgroundColor:
                                      AppColors.primaryBackgroundColor,
                                  child: IconButton(
                                      onPressed: () async {
                                        if (formKey.currentState!.validate()) {
                                          AllUsersData? user =
                                              await getStudentDataService
                                                  .getUserByConnectionCode(
                                                      keyValue:
                                                          "connectionCode",
                                                      notFound: () {
                                                        ToastUtils.showCustomToast(
                                                            context,
                                                            "The code you entered does not match any registered child in our system.",
                                                            ToastStatus.ERROR);
                                                        codeController.clear();
                                                      },
                                                      onFail: (error) {
                                                        ToastUtils
                                                            .showCustomToast(
                                                                context,
                                                                error,
                                                                ToastStatus
                                                                    .ERROR);
                                                        codeController.clear();
                                                      },
                                                      searchValue:
                                                          codeController.text);

                                          setState(() {
                                            _showButtons = true;
                                            codeController.clear();
                                            _selectedUser = user;
                                          });
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.search,
                                        color: Colors.white,
                                      )),
                                ),
                                SizedBox(
                                  height: 5.h,
                                ),
                                PageLoadingWidget(
                                  pageLoading: AppImages.parent,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(
                            height: 3.h,
                          ),
                          Visibility(
                            visible: _selectedUser != null,
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 3.w, vertical: 3.h),
                              decoration: BoxDecoration(
                                  color: AppColors.whiteColor,
                                  borderRadius: BorderRadius.circular(2.5.w)),
                              child: Column(
                                children: [
                                  Row(
                                    children: [
                                      SubTitleWidget(
                                        title: "Child Connection",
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
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      CircleAvatar(
                                        radius: 15.w,
                                        child: CachedNetworkImage(
                                          imageUrl: _selectedUser
                                                  ?.registerDetails
                                                  ?.userImageUrl ??
                                              AppCommonData.default_img_url,
                                          imageBuilder:
                                              (context, imageProvider) =>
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
                                            radius: 15.w,
                                          ),
                                          errorWidget: (context, url, error) =>
                                              CirclePlaceHolder(
                                            radius: 15.w,
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: 3.h,
                                      ),
                                      FloatingTextField(
                                        isViewOnly: true,
                                        maxLength: 20,
                                        controller: TextEditingController(
                                            text:
                                                "${_selectedUser?.registerDetails?.firstName} ${_selectedUser?.registerDetails?.lastName}"),
                                        isInfoIconVisible: false,
                                        keyboardType: TextInputType.name,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        password: false,
                                        autofill: "Name",
                                        readonly: true,
                                        validator: (value) {
                                          return null;
                                        },
                                      ),
                                      FloatingTextField(
                                        isViewOnly: true,
                                        maxLength: 20,
                                        controller: TextEditingController(
                                            text:
                                                "${_selectedUser?.registerDetails?.grade}"),
                                        isInfoIconVisible: false,
                                        keyboardType: TextInputType.name,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        password: false,
                                        autofill: "Grade",
                                        readonly: true,
                                        validator: (value) {
                                          return null;
                                        },
                                      ),
                                      FloatingTextField(
                                        isViewOnly: true,
                                        maxLength: 20,
                                        controller: TextEditingController(
                                            text:
                                                "${_selectedUser?.registerDetails?.studentId}"),
                                        isInfoIconVisible: false,
                                        keyboardType: TextInputType.name,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        password: false,
                                        autofill: "Student Id",
                                        readonly: true,
                                        validator: (value) {
                                          return null;
                                        },
                                      ),
                                      FloatingTextField(
                                        isViewOnly: true,
                                        maxLength: 20,
                                        controller: TextEditingController(
                                            text:
                                                '${_selectedUser?.registerDetails?.mobileNo}'),
                                        isInfoIconVisible: false,
                                        keyboardType: TextInputType.name,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        password: false,
                                        autofill: "Mobile No",
                                        readonly: true,
                                        validator: (value) {
                                          return null;
                                        },
                                      ),
                                      FloatingTextField(
                                        isViewOnly: true,
                                        maxLength: 20,
                                        controller: TextEditingController(
                                            text: "${_selectedUser?.email}"),
                                        isInfoIconVisible: false,
                                        keyboardType: TextInputType.name,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        password: false,
                                        autofill: "Email",
                                        readonly: true,
                                        validator: (value) {
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                  Visibility(
                                    visible: _showButtons == true,
                                    child: Padding(
                                      padding: EdgeInsets.only(
                                          bottom: 1.5.h, top: 1.5.h),
                                      child: Row(
                                        children: [
                                          Flexible(
                                            child: OutLineCommonButton(
                                                buttonLabel: "Cancel",
                                                width:
                                                    MediaQuery.sizeOf(context)
                                                            .width /
                                                        2.3,
                                                onTap: () {
                                                  setState(() {
                                                    _selectedUser = null;
                                                    _showButtons = false;
                                                  });
                                                }),
                                          ),
                                          Flexible(
                                            child: CommonButton(
                                                buttonLabel: "Connect",
                                                width:
                                                    MediaQuery.sizeOf(context)
                                                            .width /
                                                        2.3,
                                                onTap: () {
                                                  getStudentDataService
                                                      .updateUserConnection(
                                                          onFail: (error) {
                                                            ToastUtils
                                                                .showCustomToast(
                                                                    context,
                                                                    error,
                                                                    ToastStatus
                                                                        .ERROR);
                                                          },
                                                          onSuccess: () async {
                                                            await Provider.of<
                                                                        TripDataService>(
                                                                    context,
                                                                    listen:
                                                                        false)
                                                                .fetchTripListAgainstUserId(
                                                                    userId:
                                                                        _selectedUser
                                                                            ?.id,
                                                                    onFail:
                                                                        (error) {
                                                                      ToastUtils.showCustomToast(
                                                                          context,
                                                                          error,
                                                                          ToastStatus
                                                                              .ERROR);
                                                                    });
                                                            _sendNotificationToUser(
                                                                _selectedUser);

                                                            getStudentDataService
                                                                .updateUserConnection(
                                                                    onFail:
                                                                        (error) {
                                                                      ToastUtils.showCustomToast(
                                                                          context,
                                                                          error,
                                                                          ToastStatus
                                                                              .ERROR);
                                                                    },
                                                                    onSuccess:
                                                                        () {
                                                                      _sendNotificationToChild(
                                                                          _selectedUser,
                                                                          getStudentDataService);
                                                                    },
                                                                    connectionId:
                                                                        _userData
                                                                            ?.id,
                                                                    userId:
                                                                        _selectedUser
                                                                            ?.id);
                                                          },
                                                          userId: _userData?.id,
                                                          connectionId:
                                                              _selectedUser
                                                                  ?.id);
                                                }),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
          },
        ),
      ),
    );
  }

  Future<void> _fetch() async {
    _userData = await _appSharedData.getUserData();
    setState(() {});

    final userProvider =
        Provider.of<GetStudentDataService>(context, listen: false);
    if (userProvider.user?.connections != null &&
        userProvider.user!.connections!.isNotEmpty) {
      AllUsersData? user = await userProvider.getUserByConnectionCode(
          keyValue: "id",
          notFound: () {
            ToastUtils.showCustomToast(
                context, "Empty User", ToastStatus.ERROR);
            codeController.clear();
          },
          onFail: (error) {
            ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
            codeController.clear();
          },
          searchValue: userProvider.user?.connections?.first);

      setState(() {
        _selectedUser = user;
      });
    }
  }

  Future<void> _sendNotificationToUser(AllUsersData? child) async {
    NotificationService.instance.subscribeToTopic(child?.id ?? "");

    ///Notification for mother
    PushNotificationService.pushNotificationToToken(
        userToken: await _appSharedData.getPushToken(),
        title: "You're Connected with ${child?.registerDetails?.firstName}",
        body:
            "Congratulations! Your child has been added to your connections.");
  }

  Future<void> _sendNotificationToChild(
      AllUsersData? child, GetStudentDataService getStudentDataService) async {
    PushNotificationService.pushNotificationToToken(
        userToken: _selectedUser?.token,
        title: "You're Now Connected",
        body:
            "Welcome! ${getStudentDataService.user?.registerDetails?.firstName} can now get updates on your activities.");

    await _appSharedData.setChildId(_selectedUser?.id ?? "");
    setState(() {
      _showButtons = false;
    });
    Navigator.pop(context, true);
  }
}
