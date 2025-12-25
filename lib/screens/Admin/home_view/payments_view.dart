import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/models/request/all_users_data.dart';
import 'package:tourmate/services/Trip/trip_data_service.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/common_data.dart';
import 'package:tourmate/utils/enums.dart';

import '../../../cloud_service/local_storage.dart';
import '../../../cloud_service/push_service.dart';
import '../../../models/all_student_data.dart';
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

class AllPaymentsView extends BaseView {
  String? filterPayments;

  AllPaymentsView({super.key, this.filterPayments});

  @override
  _AllPaymentsViewState createState() => _AllPaymentsViewState();
}

class _AllPaymentsViewState extends BaseViewState<AllPaymentsView> {
  LocalDataSource _appSharedData = LocalDataSource();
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
        title: "View All Payments",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<TripDataService>(
          builder: (_, tripDataService, __) {
            tripDataService.paymentsWithUsers?.sort((a, b) {
              final aStartDate = DateTime.parse(a.date);
              final bStartDate = DateTime.parse(b.date);
              return bStartDate.compareTo(aStartDate); // Descending order
            });

            if (widget.filterPayments != null) {
              tripDataService.paymentsWithUsers
                  ?.where(
                      (payment) => payment.studentId == widget.filterPayments)
                  .toList();
            }
            return tripDataService.isLoading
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
                      SingleChildScrollView(
                        child: (_userData?.userType == UserRoleType.ADMIN &&
                                    tripDataService.paymentsWithUsers != null &&
                                    tripDataService
                                        .paymentsWithUsers!.isNotEmpty) ||
                                (widget.filterPayments != null &&
                                    (_userData?.userType ==
                                            UserRoleType.STUDENT ||
                                        _userData?.userType ==
                                            UserRoleType.PARENT))
                            ? Padding(
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                                child: ListView.builder(
                                  padding: EdgeInsets.symmetric(vertical: 2.h),
                                  physics: const NeverScrollableScrollPhysics(),
                                  shrinkWrap: true,
                                  itemCount:
                                      tripDataService.paymentsWithUsers?.length,
                                  itemBuilder: (context, index) {
                                    PaymentsWithUsers? _detail = tripDataService
                                        .paymentsWithUsers?[index];
                                    return Padding(
                                      padding: EdgeInsets.only(bottom: 1.h),
                                      child: ListTile(
                                        tileColor: AppColors.whiteColor,
                                        onTap: () {
                                          _showBottomSheet(_detail);
                                        },
                                        shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(
                                            vertical: 0.1.h, horizontal: 3.w),
                                        leading: CircleAvatar(
                                          radius: 7.w,
                                          child: CachedNetworkImage(
                                            imageUrl: _detail?.userImageUrl ??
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
                                          CupertinoIcons.creditcard,
                                          size: 20.sp,
                                        ),
                                        title: Text(
                                          _detail?.userName ?? "",
                                          style: TextStyle(
                                            fontSize: 12.sp,
                                            fontWeight: FontWeight.normal,
                                          ),
                                          softWrap: true,
                                        ),
                                        subtitle: Padding(
                                          padding: EdgeInsets.only(top: 0.1.h),
                                          child: Text(
                                            _detail?.date ?? "",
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
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SizedBox(
                                    height: 5.h,
                                  ),
                                  SizedBox(
                                    height:
                                        MediaQuery.sizeOf(context).height / 1.3,
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Padding(
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5.w),
                                          child: Container(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 3.w, vertical: 3.h),
                                            decoration: BoxDecoration(
                                                color: AppColors.whiteColor,
                                                borderRadius:
                                                    BorderRadius.circular(
                                                        2.5.w)),
                                            child: Column(
                                              children: [
                                                BoldTextWidget(
                                                  title: "Empty Payments",
                                                  color: AppColors
                                                      .primaryBackgroundColor,
                                                  size: 14.sp,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                                SizedBox(
                                                  height: 2.h,
                                                ),
                                                SubTitleWidget(
                                                  textAlign: TextAlign.center,
                                                  title:
                                                      "You currently have no payments",
                                                  color: AppColors.indicator,
                                                  size: 13.sp,
                                                  fontWeight: FontWeight.normal,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 3.h,
                                        ),
                                        PageLoadingWidget(
                                          pageLoading: AppImages.walking,
                                        ),
                                      ],
                                    ),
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

  void _showBottomSheet(PaymentsWithUsers? paymentsWithUsers) {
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
                      title: paymentsWithUsers?.tripTitle ?? "",
                      size: 12.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 15.w,
                            child: CachedNetworkImage(
                              imageUrl: paymentsWithUsers?.userImageUrl ??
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
                            controller: TextEditingController(
                                text: "${paymentsWithUsers?.userName}"),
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
                            controller: TextEditingController(
                                text: "LKR ${paymentsWithUsers?.amount}"),
                            isInfoIconVisible: false,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
                            password: false,
                            autofill: "Amount",
                            readonly: true,
                            validator: (value) {
                              return null;
                            },
                          ),
                          FloatingTextField(
                            isViewOnly: true,
                            controller: TextEditingController(
                                text: '${paymentsWithUsers?.date}'),
                            isInfoIconVisible: false,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
                            password: false,
                            autofill: "Date & Time",
                            readonly: true,
                            validator: (value) {
                              return null;
                            },
                          ),
                          FloatingTextField(
                            isTextArea: true,
                            isViewOnly: true,
                            controller: TextEditingController(
                                text: "${paymentsWithUsers?.paymentId}"),
                            isInfoIconVisible: false,
                            keyboardType: TextInputType.name,
                            textCapitalization: TextCapitalization.words,
                            password: false,
                            autofill: "Payment Id",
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

  Future<void> _fetch() async {
    _userData = await _appSharedData.getUserData();
    setState(() {});
    await Provider.of<TripDataService>(context, listen: false)
        .fetchPaymentsWithUsers();
  }
}
