import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:intl/intl.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/services/Post/post_service.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_images.dart';
import 'package:tourmate/utils/common_data.dart';
import 'package:tourmate/utils/enums.dart';
import 'package:tourmate/utils/navigation_route.dart';
import 'package:tourmate/widgets/card_widgets/post_card_widget.dart';
import '../../cloud_service/local_storage.dart';
import '../../models/Trip/trip_detail_data.dart';
import '../../models/all_student_data.dart';
import '../../services/Trip/trip_data_service.dart';
import '../../utils/app_messages.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/common_app_bar.dart';
import '../../widgets/page_loading_widget.dart';

class PinPostView extends BaseView {
  TripDetails? tripDetails;

  PinPostView({super.key, this.tripDetails});

  @override
  _PinPostViewState createState() => _PinPostViewState();
}

class _PinPostViewState extends BaseViewState<PinPostView> {
  LocalDataSource _appSharedData = LocalDataSource();
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
    _getUserData();
  }

  @override
  Widget buildView(BuildContext context) {
    final tripDataProvider =
        Provider.of<TripDataService>(context, listen: false);
    return Scaffold(
      appBar: const CommonAppBar(
        title: "Post",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      floatingActionButton: _userData?.userType != UserRoleType.PARENT.name &&
              _checkTripMemberList(tripDataProvider.tripDetails?.tripMembers)
          ? FloatingActionButton(
              backgroundColor: AppColors.primaryColor,
              child: const Icon(
                Icons.post_add,
                color: AppColors.primaryBackgroundColor,
              ),
              onPressed: () {
                Navigator.pushNamed(context, Routes.CREATE_POST_VIEW,
                    arguments: widget.tripDetails?.tripId);
              })
          : null,
      body: Consumer<PostService>(
        builder: (_, postService, __) {
          postService.posts.sort((a, b) {
            final aDateTime =
                DateFormat('yyyy-MM-dd HH:mm:ss').parse(a.postTime!);
            final bDateTime =
                DateFormat('yyyy-MM-dd HH:mm:ss').parse(b.postTime!);
            return bDateTime.compareTo(aDateTime);
          });
          return postService.isLoading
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        color: Colors.white,
                        padding: EdgeInsets.only(bottom: 2.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CachedNetworkImage(
                              imageUrl: widget.tripDetails?.bannerUrl ??
                                  AppCommonData.default_img_url,
                              imageBuilder: (context, imageProvider) =>
                                  Container(
                                height: MediaQuery.sizeOf(context).height / 5,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: imageProvider,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              placeholder: (context, url) =>
                                  const SpinKitFadingCircle(
                                color: AppColors.lightColor,
                              ),
                              errorWidget: (context, url, error) =>
                                  const BannerPlaceHolder(),
                            ),
                            SizedBox(
                              height: 1.h,
                            ),
                            Padding(
                              padding: EdgeInsets.symmetric(horizontal: 3.w),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  BoldTextWidget(
                                      title: widget.tripDetails?.title),
                                  SizedBox(
                                    height: 0.5.h,
                                  ),
                                  SubTitleWidget(
                                    title:
                                        "${_formatDate(widget.tripDetails?.startDate)} - ${_formatDate(widget.tripDetails?.endDate)}",
                                    color: AppColors.indicator,
                                    size: 11.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      Visibility(
                        visible: postService.posts.isNotEmpty,
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 3.w),
                          child: Row(
                            children: [
                              Chip(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5.w),
                                ),
                                backgroundColor: AppColors.primaryColor,
                                side:
                                    const BorderSide(color: Colors.transparent),
                                label: SubTitleWidget(
                                  title: "All Post",
                                  color: AppColors.whiteColor,
                                ),
                                padding: EdgeInsets.symmetric(horizontal: 3.w),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 0.5.h,
                      ),
                      postService.posts.isNotEmpty
                          ? ListView.builder(
                              physics: const NeverScrollableScrollPhysics(),
                              padding: EdgeInsets.only(bottom: 2.h),
                              itemCount: postService.posts.length,
                              shrinkWrap: true,
                              itemBuilder: (context, index) => Padding(
                                padding: EdgeInsets.symmetric(vertical: 0.5.h),
                                child: PostCardWidget(
                                    userType:
                                        postService.posts[index].userType ?? "",
                                    imageUrlList:
                                        postService.posts[index].imgUrlList,
                                    profileImageUrl:
                                        postService.posts[index].userImageUrl ??
                                            "",
                                    userName:
                                        "${postService.posts[index].firstName} ${postService.posts[index].lastName}",
                                    postTime: formatTimeAgo(
                                        postService.posts[index].postTime),
                                    imageCount: postService
                                            .posts[index].imgUrlList?.length ??
                                        0,
                                    imagePost: postService.posts[index]
                                            .imgUrlList?.isNotEmpty ??
                                        false,
                                    showTextPost: postService.posts[index]
                                            .textPost?.isNotEmpty ??
                                        false,
                                    textPost:
                                        postService.posts[index].textPost),
                              ),
                            )
                          : Column(
                              children: [
                                SizedBox(
                                  height: 1.h,
                                ),
                                Align(
                                  alignment: Alignment.center,
                                  child: Padding(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 5.w),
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
                                            title: "No Post Found",
                                            color: AppColors
                                                .primaryBackgroundColor,
                                            size: 14.sp,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          SizedBox(
                                            height: 1.5.h,
                                          ),
                                          SubTitleWidget(
                                            textAlign: TextAlign.center,
                                            title: AppMessages.emptyPostMsg,
                                            color: AppColors.indicator,
                                            size: 12.sp,
                                            fontWeight: FontWeight.normal,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                                PageLoadingWidget(
                                  pageLoading: AppImages.walking,
                                ),
                              ],
                            ),
                    ],
                  ),
                );
        },
      ),
    );
  }

  String _formatDate(String? dateString) {
    DateTime dateTime = DateTime.parse(dateString ?? "");
    String formattedDate = DateFormat('dd MMMM yyyy').format(dateTime);
    return formattedDate;
  }

  Future<void> _getUserData() async {
    if (mounted) {
      _userData = await _appSharedData.getUserData();
      setState(() {});
    }
  }

  bool _checkTripMemberList(List<String>? tripMembers) {
    if (tripMembers != null && tripMembers.isNotEmpty) {
      return tripMembers.contains(_userData?.id);
    } else {
      return false;
    }
  }
}

class BannerPlaceHolder extends StatelessWidget {
  const BannerPlaceHolder({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Lottie.asset(
        AppImages.loadingAnimation,
        height: MediaQuery.sizeOf(context).height / 3,
        fit: BoxFit.fill,
      ),
    );
  }
}
