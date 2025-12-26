import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../utils/app_colors.dart';

class CommonListTileOptionWidget extends StatelessWidget {
  CommonListTileOptionWidget({
    super.key,
    required this.title,
    this.onTap,
  });

  final String title;
  void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        onTap: onTap,
        contentPadding:
            EdgeInsets.only(top: 0.3.h, bottom: 0.3.h, right: 5.w, left: 3.w),
        title: Text(
          title,
          style: TextStyle(
              fontSize: 12.sp, fontWeight: FontWeight.w500, color: Colors.grey),
        ),
        trailing: Icon(
          CupertinoIcons.right_chevron,
          color: AppColors.indicator,
          size: 14.sp,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.w),
          side:
              BorderSide(color: AppColors.primaryBackgroundColor, width: 0.2.w),
        ),
      ),
    );
  }
}
