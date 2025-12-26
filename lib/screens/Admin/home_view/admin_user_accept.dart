import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/request/all_users_data.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/enums.dart';

import '../../../cloud_service/push_service.dart';
import '../../../services/get_student_data_service.dart';
import '../../../services/user_register_service.dart';
import '../../../utils/app_images.dart';
import '../../../utils/common_data.dart';
import '../../../widgets/bottom_sheet/bottom_sheet.dart';
import '../../../widgets/card_widgets/image_card_widgets.dart';
import '../../../widgets/common/base_view.dart';
import '../../../widgets/common/common_button.dart';
import '../../../widgets/common/common_text_widgets.dart';
import '../../../widgets/common_app_bar.dart';
import '../../../widgets/page_loading_widget.dart';
import '../../../widgets/text_fields/floating_text-field.dart';
import '../../common_screens/user_list_view.dart';

class AdminUserAcceptView extends BaseView {
  AdminUserAcceptView({
    super.key,
  });

  @override
  _AdminUserAcceptViewState createState() => _AdminUserAcceptViewState();
}

class _AdminUserAcceptViewState extends BaseViewState<AdminUserAcceptView>
    with TickerProviderStateMixin {
  List<Tab> tabs = <Tab>[
    const Tab(text: 'Requested'),
    const Tab(text: 'Approved'),
  ];
  late final TabController tabController =
      TabController(length: tabs.length, vsync: this);

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    final registerService = Provider.of<UserRegisterService>(context);
    return Scaffold(
      appBar: const CommonAppBar(
        title: "User Account Requests",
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
                    children: [
                      Expanded(
                        child: FilterUserListView(
                          tabController: tabController,
                          userDetailsListRequested:
                              getStudentDataService.allUsersDataReq,
                          userDetailsListApproved:
                              getStudentDataService.allUsersDataApr,
                          tabs: tabs,
                          onTapUserReq: (item) {
                            _showBottomSheet(
                                getStudentDataService.allUsersDataReq?[item],
                                registerService);
                          },
                          onTapUserApr: (item) {
                            _showBottomSheet(
                                getStudentDataService.allUsersDataApr?[item],
                                registerService);
                          },
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  void _showBottomSheet(
      AllUsersData? usersData, UserRegisterService registerService) {
    showModalBottomSheet(
        isScrollControlled: true,
        useRootNavigator: true,
        useSafeArea: true,
        context: context,
        barrierColor: AppColors.primaryBackgroundColor.withOpacity(0.5),
        backgroundColor: Colors.transparent,
        builder: (
          context,
        ) =>
            StatefulBuilder(
              builder: (context, changeState) {
                return GestureDetector(
                  onTap: () {
                    FocusScope.of(context).requestFocus(FocusNode());
                  },
                  child: BottomSheetBuilder(
                    isAttachmentSheet: true,
                    title: SubTitleWidget(
                      title: usersData?.userType ?? "",
                      size: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    buttons: Visibility(
                      visible: usersData?.requestStatus ==
                          RequestStatus.REQUESTED.name,
                      child: Padding(
                        padding: EdgeInsets.symmetric(horizontal: 2.w),
                        child: CommonButton(
                            buttonLabel:
                                "Approve ${usersData?.userType?.toLowerCase()}",
                            width: double.maxFinite,
                            onTap: () {
                              registerService.updateUserActiveStatus(
                                  usersData?.id ?? "",
                                  RequestStatus.APPROVED.name);
                              PushNotificationService.pushNotificationToToken(
                                  userToken: usersData?.token,
                                  title: "Approved",
                                  body:
                                      "Congrats!.Your TourMate account approved by the admin");
                              Navigator.pop(context);
                            }),
                      ),
                    ),
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 15.w,
                            child: CachedNetworkImage(
                              imageUrl:
                                  usersData?.registerDetails?.userImageUrl ??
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
                              placeholder: (context, url) => CirclePlaceHolder(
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
                                    "${usersData?.registerDetails?.firstName} ${usersData?.registerDetails?.lastName}"),
                            isInfoIconVisible: false,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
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
                                text: "${usersData?.registerDetails?.grade}"),
                            isInfoIconVisible: false,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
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
                                text: usersData?.userType ==
                                        UserRoleType.STUDENT.name
                                    ? "${usersData?.registerDetails?.studentId}"
                                    : "${usersData?.registerDetails?.teacherId}"),
                            isInfoIconVisible: false,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
                            password: false,
                            autofill:
                                usersData?.userType == UserRoleType.STUDENT.name
                                    ? "Student Id"
                                    : "Teacher Id",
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
                                    '${usersData?.registerDetails?.mobileNo}'),
                            isInfoIconVisible: false,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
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
                                text: "${usersData?.email}"),
                            isInfoIconVisible: false,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
                            password: false,
                            autofill: "Email",
                            readonly: true,
                            validator: (value) {
                              return null;
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            )).then(
      (value) => setState(() {}),
    );
  }
}
