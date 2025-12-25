import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lottie/lottie.dart';
import 'package:sizer/sizer.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';
import '../common/common_text_widgets.dart';

class TripCardWidget extends StatelessWidget {
  String imageUrl;
  String? title;
  String? subTitle;
  String? bannerText;
  bool bannerVisibility;

  TripCardWidget({
    required this.imageUrl,
    this.title,
    this.subTitle,
    this.bannerVisibility = false,
    this.bannerText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            Container(
              height: 20.h,
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                imageBuilder: (context, imageProvider) => Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2.5.w),
                    image: DecorationImage(
                      image: imageProvider,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                placeholder: (context, url) => const SpinKitFadingCircle(
                  color: AppColors.lightColor,
                ),
                errorWidget: (context, url, error) => const BannerPlaceHolder(),
              ),
            ),
            Container(
              height: 20.h,
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(2.5.w),
                  gradient: const LinearGradient(
                    colors: [
                      Color.fromARGB(255, 0, 0, 0),
                      Color.fromARGB(200, 0, 0, 0),
                      Color.fromARGB(50, 0, 0, 0),
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  )),
            ),
            Positioned(
              bottom: 0,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BoldTextWidget(
                      title: title ?? "",
                      color: AppColors.whiteColor,
                      size: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                    TitleTextWidget(
                      title: subTitle ?? "",
                      color: AppColors.indicator,
                      fontWeight: FontWeight.w400,
                      size: 12.sp,
                    )
                  ],
                ),
              ),
            ),
            Visibility(
              visible: bannerVisibility,
              child: Align(
                alignment: Alignment.topRight,
                child: CustomPaint(
                  painter: BannerPainter(
                      message: bannerText ?? "",
                      textDirection: Directionality.of(context),
                      layoutDirection: Directionality.of(context),
                      location: BannerLocation.topEnd,
                      color: Colors.red),
                ),
              ),
            ),
          ],
        )
      ],
    );
  }
}

class BannerPlaceHolder extends StatelessWidget {
  const BannerPlaceHolder({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(5.w)),
      child: Lottie.asset(AppImages.loadingAnimation,
          fit: BoxFit.fill, width: MediaQuery.sizeOf(context).width),
    );
  }
}
