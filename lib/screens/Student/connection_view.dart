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
import '../../models/all_student_data.dart';
import '../../services/get_student_data_service.dart';
import '../../utils/common_data.dart';

class ConnectionView extends BaseView {
  AllStudentData? allStudentData;

  ConnectionView({super.key, this.allStudentData});

  @override
  _ConnectionViewState createState() => _ConnectionViewState();
}

class _ConnectionViewState extends BaseViewState<ConnectionView> {
  final String _textToShare =
      "This code simplifies tracking your child's activity within the Tour Mate app. Simply enter this code to easily monitor their progress and location.\nCODE : ";
  final String _subject = "Welcome to Tour Mate! Your Child's Safety Code";
  List<AllStudentData>? _connectionData = [];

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
        title: "Connect with Parents",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<GetStudentDataService>(
          builder: (_, studentDataService, __) {
            return studentDataService.isLoading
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
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: Column(
                            children: [
                              SizedBox(
                                height: 2.h,
                              ),
                              Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 3.w, vertical: 3.h),
                                  decoration: BoxDecoration(
                                      color: AppColors.whiteColor,
                                      borderRadius:
                                          BorderRadius.circular(2.5.w)),
                                  child: Column(
                                    children: [
                                      BoldTextWidget(
                                        title:
                                            'CODE: ${widget.allStudentData?.connectionCode ?? ""}',
                                        color: AppColors.primaryBackgroundColor,
                                        size: 14.sp,
                                        fontWeight: FontWeight.w600,
                                      ),
                                      SizedBox(
                                        height: 2.h,
                                      ),
                                      SubTitleWidget(
                                        textAlign: TextAlign.center,
                                        title:
                                            "This code is your unique link to safety and support in the Tour Mate app. Share it with your parents so they can easily monitor your journey and ensure you're having a great time!",
                                        color: AppColors.indicator,
                                        size: 11.sp,
                                        fontWeight: FontWeight.normal,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              CommonButton(
                                  width: double.maxFinite,
                                  buttonLabel: "Share Code",
                                  onTap: () {
                                    Share.share(
                                        _textToShare +
                                            "${widget.allStudentData?.connectionCode ?? ""}",
                                        subject: _subject);
                                  }),
                              SizedBox(
                                height: 5.h,
                              ),
                              Row(
                                children: [
                                  SubTitleWidget(
                                    title: _connectionData != null &&
                                            _connectionData!.isNotEmpty
                                        ? "Parent Connections"
                                        : "Empty Connections",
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
                                height: 2.h,
                              ),
                              Visibility(
                                visible: _connectionData != null &&
                                    _connectionData!.isNotEmpty,
                                child: ListView.builder(
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount: _connectionData?.length,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: EdgeInsets.symmetric(
                                          vertical: 1.h, horizontal: 3.w),
                                      child: ListTile(
                                        tileColor: AppColors.whiteColor,
                                        onTap: () {},
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical: 0.1.h, horizontal: 3.w),
                                        leading: CircleAvatar(
                                          radius: 7.w,
                                          child: CachedNetworkImage(
                                            imageUrl: _connectionData?[index]
                                                    .registerDetails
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
                                              radius: 7.w,
                                            ),
                                            errorWidget:
                                                (context, url, error) =>
                                                    CirclePlaceHolder(
                                              radius: 7.w,
                                            ),
                                          ),
                                        ),
                                        trailing: Icon(
                                          color: AppColors.indicator,
                                          CupertinoIcons.person,
                                          size: 20.sp,
                                        ),
                                        title: Text(
                                          '${_connectionData?[index].registerDetails?.firstName ?? ""} ${_connectionData?[index].registerDetails?.lastName ?? ""}',
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.normal,
                                          ),
                                          softWrap: true,
                                        ),
                                        subtitle: Padding(
                                          padding: EdgeInsets.only(top: 0.1.h),
                                          child: Text(
                                            'Mobile No: ${_connectionData?[index].registerDetails?.mobileNo ?? ""}',
                                            style: TextStyle(
                                                fontWeight: FontWeight.w400,
                                                fontSize: 11.sp,
                                                color: AppColors.indicator),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        PageLoadingWidget(
                          pageLoading: AppImages.parent,
                        ),
                      ],
                    ),
                  );
          },
        ),
      ),
    );
  }

  Future<void> _fetch() async {
    _connectionData =
        await Provider.of<GetStudentDataService>(context, listen: false)
            .getUserDetailsAgainstIdList(widget.allStudentData?.connections ?? []);
  }
}
