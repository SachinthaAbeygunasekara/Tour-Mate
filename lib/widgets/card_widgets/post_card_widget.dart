import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:sizer/sizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:tourmate/utils/enums.dart';

import '../../screens/pin_post/main_banner_post.dart';
import '../../screens/pin_post/pin_post_view.dart';
import '../../utils/app_colors.dart';
import '../../utils/common_data.dart';
import '../common/common_text_widgets.dart';
import 'image_card_widgets.dart';

class PostCardWidget extends StatefulWidget {
  List<String>? imageUrlList;
  String profileImageUrl;
  String userName;
  String postTime;
  void Function()? iconOnTap;
  bool showTextPost;
  bool imagePost;
  String? textPost;
  int imageCount;
  String? userType;

  PostCardWidget(
      {this.imageUrlList,
      required this.profileImageUrl,
      required this.userName,
      required this.postTime,
      this.iconOnTap,
      this.showTextPost = false,
      this.imagePost = false,
      this.textPost,
      this.imageCount = 0,
      this.userType,
      super.key});

  @override
  State<PostCardWidget> createState() => _PostCardWidgetState();
}

int _current = 0;

class _PostCardWidgetState extends State<PostCardWidget> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          color: Colors.white,
          child: Padding(
            padding:
                EdgeInsets.only(top: 2.h, bottom: 3.h, left: 3.w, right: 3.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 5.w,
                      child: CachedNetworkImage(
                        imageUrl: widget.profileImageUrl,
                        imageBuilder: (context, imageProvider) => Container(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            image: DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        placeholder: (context, url) => CirclePlaceHolder(
                          radius: 5.w,
                        ),
                        errorWidget: (context, url, error) => CirclePlaceHolder(
                          radius: 5.w,
                        ),
                      ),
                    ),
                    SizedBox(
                      width: 3.w,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SubTitleWidget(
                          title: widget.userName,
                          color: AppColors.primaryTextTitleColor,
                          size: 12.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        SubTitleWidget(
                          title: widget.postTime,
                          color: AppColors.indicator,
                          size: 10.sp,
                          fontWeight: FontWeight.normal,
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(
                  height: 2.h,
                ),

                ///Post
                Visibility(
                  visible: widget.showTextPost,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 2.h),
                    child: SubTitleWidget(
                      title: widget.textPost,
                      color: AppColors.primaryTextTitleColor,
                      size: 12.sp,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                ///Image
                Visibility(
                  visible: widget.imagePost,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(2.5.w),
                        child: CarouselSlider.builder(
                          itemCount: widget.imageUrlList?.length,
                          options: CarouselOptions(
                              enableInfiniteScroll: false,
                              viewportFraction: 1.0,
                              scrollPhysics: const ClampingScrollPhysics(),
                              autoPlay: false,
                              enlargeCenterPage: false,
                              height: MediaQuery.sizeOf(context).height / 2.5,
                              onPageChanged: (index, reason) {
                                setState(() {
                                  _current = index;
                                });
                              }),
                          itemBuilder: (BuildContext context, int itemIndex,
                                  int pageViewIndex) =>
                              CachedNetworkImage(
                            imageUrl: widget.imageUrlList?[itemIndex] ??
                                AppCommonData.default_img_url,
                            imageBuilder: (context, imageProvider) => Container(
                              height: MediaQuery.sizeOf(context).height / 2.5,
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
                        ),
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),

                      ///Indicator
                      Visibility(
                        visible: widget.imageCount > 1,
                        child: AnimatedSmoothIndicator(
                          activeIndex: _current,
                          count: widget.imageCount,
                          effect: WormEffect(
                            activeDotColor: AppColors.primaryBackgroundColor,
                            dotWidth: 2.w,
                            dotHeight: 2.w,
                            spacing: 1.w,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
        Visibility(
          visible: widget.userType == UserRoleType.TEACHER.name,
          child: Positioned(
            right: 0,
            child: CustomPaint(
              painter: BannerPainter(
                  message: "Teacher" ?? "",
                  textDirection: Directionality.of(context),
                  layoutDirection: Directionality.of(context),
                  location: BannerLocation.topEnd,
                  color: AppColors.primaryColor),
            ),
          ),
        ),
      ],
    );
  }
}
