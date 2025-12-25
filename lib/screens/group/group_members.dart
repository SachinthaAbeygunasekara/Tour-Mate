import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_images.dart';
import 'package:tourmate/utils/enums.dart';
import '../../models/response/trip_user_response.dart';
import '../../services/Trip/trip_data_service.dart';
import '../../utils/app_messages.dart';
import '../../widgets/buttons/back_button.dart';
import '../../widgets/card_widgets/image_card_widgets.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/common_app_bar.dart';
import '../../widgets/page_loading_widget.dart';

class AllGroupMembersView extends BaseView {
  EnrichedTripDetails? tripDetailsWithUser;

  AllGroupMembersView({super.key, this.tripDetailsWithUser});

  @override
  _AllGroupMembersViewState createState() => _AllGroupMembersViewState();
}

class _AllGroupMembersViewState extends BaseViewState<AllGroupMembersView> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    final tripDataProvider = Provider.of<TripDataService>(context);
    return Scaffold(
      appBar: const CommonAppBar(
        title: "Group Members",
      ),
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 1.h,
                  ),
                  Center(
                    child: Lottie.asset(AppImages.contact,
                        fit: BoxFit.fill, height: 20.h),
                  ),
                  SizedBox(
                    height: 2.h,
                  ),
                  Row(
                    children: [
                      TitleTextWidget(
                        title: "Group Admin",
                        size: 12.sp,
                      ),
                      SizedBox(
                        width: 3.w,
                      ),
                      const Expanded(
                          child:
                              Divider(thickness: 1, color: AppColors.indicator))
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  _getTeacherCard(
                      widget.tripDetailsWithUser?.tripMembersDetails,
                      tripDataProvider.tripDetails?.teacherId),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Row(
                    children: [
                      TitleTextWidget(
                        title: "Members",
                        size: 12.sp,
                      ),
                      SizedBox(
                        width: 3.w,
                      ),
                      const Expanded(
                          child:
                              Divider(thickness: 1, color: AppColors.indicator))
                    ],
                  ),
                  SizedBox(
                    height: 1.5.h,
                  ),
                  Column(
                    children: [
                      ListView.builder(
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: widget
                            .tripDetailsWithUser?.tripMembersDetails?.length,
                        shrinkWrap: true,
                        itemBuilder: (context, index) {
                          return widget.tripDetailsWithUser
                                      ?.tripMembersDetails?[index].userType ==
                                  UserRoleType.STUDENT.name
                              ? MemberCardWidget(
                                  onTap: () {},
                                  imgUrl: widget
                                          .tripDetailsWithUser
                                          ?.tripMembersDetails?[index]
                                          .newRegisterDetails
                                          ?.userImageUrl ??
                                      "",
                                  name:
                                      '${widget.tripDetailsWithUser?.tripMembersDetails?[index].newRegisterDetails?.firstName ?? ""} ${widget.tripDetailsWithUser?.tripMembersDetails?[index].newRegisterDetails?.lastName ?? ""}',
                                  desc: widget.tripDetailsWithUser
                                          ?.tripMembersDetails?[index].email ??
                                      "")
                              : const SizedBox.shrink();
                        },
                      )
                    ],
                  ),
                  SizedBox(
                    height: 2.5.h,
                  ),
                ],
              )),
        ),
      ),
    );
  }

  Widget _getTeacherCard(
      List<TripMembersDetail>? tripMembersDetails, String? teacherId) {
    TripMembersDetail? matchingMember = tripMembersDetails?.firstWhere(
      (member) => member.id == teacherId,
      orElse: () => TripMembersDetail(),
    );

    if (matchingMember != null) {
      return MemberCardWidget(
          showTrailing: true,
          onTap: () {},
          imgUrl: matchingMember.newRegisterDetails?.userImageUrl ?? "",
          name:
              "${matchingMember.newRegisterDetails?.firstName} ${matchingMember.newRegisterDetails?.lastName}",
          desc: "${matchingMember.newRegisterDetails?.mobileNo}");
    } else {
      return const SizedBox.shrink();
    }
  }
}
