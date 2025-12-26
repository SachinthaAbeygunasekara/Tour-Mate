import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/utils/app_colors.dart';

import '../widgets/common/common_text_widgets.dart';

class AppImageCropper {
  Future<CroppedFile?> getCroppedImage(
      PickedFile file, BuildContext context) async {
    return ImageCropper().cropImage(
      compressQuality: 100,
      sourcePath: file.path,
      uiSettings: [
        AndroidUiSettings(
            toolbarTitle: 'Crop Image',
            toolbarColor: AppColors.primaryBackgroundColor,
            toolbarWidgetColor: AppColors.primaryColor,
            initAspectRatio: CropAspectRatioPreset.square,
            lockAspectRatio: false),
        IOSUiSettings(
          minimumAspectRatio: 1.0,
        ),
      ],
    );
  }
}

class ImageSelectBottomSheet extends StatelessWidget {
  void Function()? cameraOnTap;
  void Function()? galleryOnTap;
  void Function()? removeOnTap;

  ImageSelectBottomSheet({
    super.key,
    this.cameraOnTap,
    this.galleryOnTap,
    this.removeOnTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20.w), topRight: Radius.circular(20.w)),
          color: AppColors.scaffoldBackground),
      height: 25.h,
      child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              height: 1.3.h,
              width: 20.w,
              margin: EdgeInsets.only(top: 1.3.h),
              decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(10.w)),
                  color: AppColors.lightColor),
            ),
            const Spacer(),
            Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: cameraOnTap,
                        child: Container(
                            width: 18.w,
                            height: 18.w,
                            decoration: BoxDecoration(
                                color: AppColors.whiteColor,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(50.w)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.2),
                                    spreadRadius: 2,
                                    blurRadius: 7,
                                  )
                                ]),
                            child: Icon(Icons.linked_camera_outlined,
                                color: AppColors.primaryBackgroundColor,
                                size: 8.w)),
                      ),
                      SizedBox(height: 1.h),
                      Center(
                        child: SecondaryTitleTextWidget(
                          title: "Open\nCamera",
                          color: AppColors.primaryBackgroundColor,
                          size: 11.sp,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: galleryOnTap,
                        child: Container(
                            width: 18.w,
                            height: 18.w,
                            decoration: BoxDecoration(
                                color: AppColors.whiteColor,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(50.w)),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.grey.withOpacity(0.2),
                                    spreadRadius: 2,
                                    blurRadius: 7,
                                  )
                                ]),
                            child: Icon(Icons.photo_library_outlined,
                                color: AppColors.primaryBackgroundColor,
                                size: 8.w)),
                      ),
                      SizedBox(height: 1.h),
                      Center(
                        child: SecondaryTitleTextWidget(
                          title: "Select from\nGallery",
                          color: AppColors.primaryBackgroundColor,
                          size: 11.sp,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      InkWell(
                        onTap: removeOnTap,
                        child: Container(
                            width: 18.w,
                            height: 18.w,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF5555).withOpacity(0.2),
                              borderRadius:
                                  BorderRadius.all(Radius.circular(50.w)),
                            ),
                            child: Icon(Icons.remove_circle_outline,
                                color: const Color(0xFFFF5555), size: 8.w)),
                      ),
                      SizedBox(height: 1.h),
                      Center(
                        child: SecondaryTitleTextWidget(
                          title: "Remove\nPicture",
                          color: AppColors.primaryBackgroundColor,
                          size: 11.sp,
                        ),
                      ),
                    ],
                  ),
                ]),
            const Spacer(),
          ]),
    );
  }
}
