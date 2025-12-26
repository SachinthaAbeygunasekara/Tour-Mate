import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../utils/app_colors.dart';
import '../../../../utils/app_constants.dart';

class LoginAppBarWidget extends StatelessWidget implements PreferredSizeWidget {
  const LoginAppBarWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return AppBar(
      surfaceTintColor: Colors.transparent,
        backgroundColor: colorScheme.secondary,
        automaticallyImplyLeading: false,
        elevation: 0,
        centerTitle: false,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  "ZONE",
                  style: TextStyle(
                      fontFamily: AppConstants.poppins,
                      fontSize: 25.sp,
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700),
                ),
                SizedBox(
                    width: 4.w,
                    height: 3.h,
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: CircleAvatar(
                        radius: 1.2.w,
                        backgroundColor: AppColors.secondaryPrimaryColor,
                      ),
                    ))
              ],
            ),
            IconButton(
                onPressed: null,
                icon: Icon(
                  Icons.settings_outlined,
                  size: 22.sp,
                  color: AppColors.indicator,
                ))
          ],
        ));
  }

  @override
  Size get preferredSize => Size.fromHeight(6.h);
}
