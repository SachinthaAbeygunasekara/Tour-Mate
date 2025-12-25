import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../utils/app_colors.dart';

class CommonListTileOptionWidget extends StatelessWidget {
  const CommonListTileOptionWidget({
    super.key,
    required this.colorScheme,
    required this.title,
  });

  final ColorScheme colorScheme;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 5.w),
      child: ListTile(
        contentPadding: EdgeInsets.symmetric(vertical: 1.2.h, horizontal: 5.w),
        leading: const SizedBox.shrink(),
        title: Text(
          title,
          style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.w500,
              color: colorScheme.primary),
        ),
        trailing: Icon(
          CupertinoIcons.right_chevron,
          color: AppColors.indicator,
          size: 14.sp,
        ),
        selected: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(2.5.w),
          side: BorderSide(color: colorScheme.primary, width: 0.3.w),
        ),
      ),
    );
  }
}
