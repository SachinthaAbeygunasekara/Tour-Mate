import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../../utils/app_colors.dart';

import '../../../../utils/enums.dart';

class CommonButton extends StatelessWidget {
  final String buttonLabel;
  final double width;
  final VoidCallback onTap;
  final ButtonType buttonType;

  const CommonButton(
      {required this.buttonLabel,
      this.width = 66,
      required this.onTap,
      this.buttonType = ButtonType.ENABLED});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(splashFactory: NoSplash.splashFactory),
      onPressed: buttonType == ButtonType.ENABLED ? onTap : null,
      child: Container(
        height: 7.h,
        width: width,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(2.5.w),
            color: buttonType == ButtonType.ENABLED
                ? AppColors.primaryBackgroundColor
                : AppColors.primaryBackgroundColor.withOpacity(0.5)),
        child: Center(
            child: Text(
          buttonLabel,
          style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.whiteColor,
              fontWeight: FontWeight.w600),
        )),
      ),
    );
  }
}

class OutLineCommonButton extends StatelessWidget {
  final String buttonLabel;
  final double width;
  final VoidCallback onTap;
  final ButtonType buttonType;

  const OutLineCommonButton(
      {required this.buttonLabel,
      this.width = 66,
      required this.onTap,
      this.buttonType = ButtonType.ENABLED});

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(splashFactory: NoSplash.splashFactory),
      onPressed: buttonType == ButtonType.ENABLED ? onTap : null,
      child: Container(
        height: 7.h,
        width: width,
        decoration: BoxDecoration(
            border:
                Border.all(color: AppColors.primaryBackgroundColor, width: 1.5),
            borderRadius: BorderRadius.circular(2.5.w),
            color: Colors.transparent),
        child: Center(
            child: Text(
          buttonLabel,
          style: TextStyle(
              fontSize: 13.sp,
              color: AppColors.primaryBackgroundColor,
              fontWeight: FontWeight.w600),
        )),
      ),
    );
  }
}
