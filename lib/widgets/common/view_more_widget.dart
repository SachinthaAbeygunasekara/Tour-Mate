import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class ViewModeWidget extends StatelessWidget {
  const ViewModeWidget({
    super.key,
    required this.colorScheme,
  });

  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(right: 3.w),
      child: SizedBox(
        width: 25.w,
        height: 15.h,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  "View More",
                  style: TextStyle(
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w500,
                      color: colorScheme.primary),
                ),
              ),
              Icon(
                Icons.arrow_right_alt,
                size: 16.sp,
                color: colorScheme.primary,
              )
            ],
          ),
        ),
      ),
    );
  }
}
