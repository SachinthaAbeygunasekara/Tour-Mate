import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:lottie/lottie.dart';
import 'package:overlap_stack/overlap_stack.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_images.dart';
import '../../widgets/buttons/back_button.dart';
import '../../widgets/card_widgets/image_card_widgets.dart';
import '../../widgets/card_widgets/trip_card_widget.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_text_widgets.dart';

class MainBannerPostView extends BaseView {
  const MainBannerPostView({super.key});

  @override
  _MainBannerPostState createState() => _MainBannerPostState();
}

class _MainBannerPostState extends BaseViewState<MainBannerPostView> {
  List<String> userImageList = [
    "https://th.bing.com/th/id/R.139ba3f17d2966ca1fcfbfe34491d3d6?rik=bgSItoyASVfBIg&riu=http%3a%2f%2fimages.statusfacebook.com%2fprofile_pictures%2fstylish-girls%2fstylish-girls-profile-pictures-06.jpg&ehk=kWv6V6UoRzOKd6EZhppwqyTtbYvzCiWpUxEHHjwKtiY%3d&risl=&pid=ImgRaw&r=0",
    "https://th.bing.com/th/id/OIP.IGNf7GuQaCqz_RPq5wCkPgHaLH?rs=1&pid=ImgDetMain",
    "https://th.bing.com/th/id/R.139ba3f17d2966ca1fcfbfe34491d3d6?rik=bgSItoyASVfBIg&riu=http%3a%2f%2fimages.statusfacebook.com%2fprofile_pictures%2fstylish-girls%2fstylish-girls-profile-pictures-06.jpg&ehk=kWv6V6UoRzOKd6EZhppwqyTtbYvzCiWpUxEHHjwKtiY%3d&risl=&pid=ImgRaw&r=0",
    "https://th.bing.com/th/id/R.139ba3f17d2966ca1fcfbfe34491d3d6?rik=bgSItoyASVfBIg&riu=http%3a%2f%2fimages.statusfacebook.com%2fprofile_pictures%2fstylish-girls%2fstylish-girls-profile-pictures-06.jpg&ehk=kWv6V6UoRzOKd6EZhppwqyTtbYvzCiWpUxEHHjwKtiY%3d&risl=&pid=ImgRaw&r=0",
    "https://th.bing.com/th/id/OIP.IGNf7GuQaCqz_RPq5wCkPgHaLH?rs=1&pid=ImgDetMain",
    "https://th.bing.com/th/id/R.139ba3f17d2966ca1fcfbfe34491d3d6?rik=bgSItoyASVfBIg&riu=http%3a%2f%2fimages.statusfacebook.com%2fprofile_pictures%2fstylish-girls%2fstylish-girls-profile-pictures-06.jpg&ehk=kWv6V6UoRzOKd6EZhppwqyTtbYvzCiWpUxEHHjwKtiY%3d&risl=&pid=ImgRaw&r=0",
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BackButtonWidget(
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                ),
                Stack(
                  children: [
                    Container(
                      height: MediaQuery.sizeOf(context).height / 1.8,
                      padding: EdgeInsets.symmetric(vertical: 4.h),
                      child: CachedNetworkImage(
                        imageUrl:
                            "https://th.bing.com/th/id/OIP.Hu0tK37bgX3vKNUvYc42ywHaEo?rs=1&pid=ImgDetMains",
                        imageBuilder: (context, imageProvider) => Container(
                          height: MediaQuery.sizeOf(context).height / 3,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(5.w),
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
                    Center(
                      child: CircleAvatar(
                        radius: 15.w,
                        backgroundImage:
                            const AssetImage(AppImages.profilePhoto),
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BoldTextWidget(title: "Traveling Group"),
                    SizedBox(
                      height: 0.5.h,
                    ),
                    SubTitleWidget(title: "${DateTime.now()}"),
                    SizedBox(
                      height: 2.5.h,
                    ),
                    ListTile(
                      onTap: () {},
                      splashColor: AppColors.primaryColor.withOpacity(0.5),
                      tileColor: AppColors.lightColor.withOpacity(0.2),
                      contentPadding: EdgeInsets.only(
                          top: 1.2.h, left: 3.w, right: 3.w, bottom: 1.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.w),
                      ),
                      leading: SizedBox(
                        width: MediaQuery.sizeOf(context).width / 3.5,
                        child: OverlapStack.builder(
                          minSpacing: 0.5,
                          maxSpacing: 0.5,
                          align: OverlapStackAlign.start,
                          leadIndex: userImageList.isNotEmpty
                              ? userImageList.length > 3
                                  ? 3
                                  : userImageList.length
                              : 0,
                          itemLimit: userImageList.isNotEmpty
                              ? userImageList.length > 3
                                  ? 3
                                  : userImageList.length
                              : 0,
                          itemCount: userImageList.isNotEmpty
                              ? userImageList.length
                              : 0,
                          itemBuilder: (context, index) {
                            return CircleAvatar(
                              radius: 6.5.w,
                              child: CachedNetworkImage(
                                imageUrl: userImageList[index],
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
                                placeholder: (context, url) =>
                                    CirclePlaceHolder(
                                  radius: 6.5.w,
                                ),
                                errorWidget: (context, url, error) =>
                                    CirclePlaceHolder(
                                  radius: 6.5.w,
                                ),
                              ),
                              // child: Container(
                              //   decoration: BoxDecoration(
                              //     shape: BoxShape.circle,
                              //     image: DecorationImage(
                              //       image: CachedNetworkImageProvider(
                              //         userImageList[index],
                              //       ),
                              //       fit: BoxFit.cover,
                              //     ),
                              //   ),
                              // ),
                            );
                          },
                        ),
                      ),
                      title: Text(
                        textAlign: TextAlign.center,
                        "${userImageList.length - 3}+ Members",
                        style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primaryTextTitleColor),
                      ),
                      trailing: Icon(
                        Icons.arrow_circle_right_sharp,
                        color: AppColors.primaryBackgroundColor,
                        size: 20.sp,
                      ),
                    ),
                    SizedBox(
                      height: 2.h,
                    ),
                    ListTile(
                      onTap: () {},
                      splashColor: AppColors.primaryColor.withOpacity(0.5),
                      tileColor: AppColors.lightColor.withOpacity(0.2),
                      contentPadding: EdgeInsets.only(
                          top: 1.h, left: 3.w, right: 3.w, bottom: 1.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5.w),
                      ),
                      leading: Text(
                        textAlign: TextAlign.center,
                        "Know more trip details",
                        style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                            color: AppColors.indicator),
                      ),
                      trailing: Icon(
                        Icons.arrow_circle_right_sharp,
                        color: AppColors.primaryBackgroundColor,
                        size: 20.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
