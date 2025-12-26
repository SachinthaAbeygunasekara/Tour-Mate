import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../utils/app_colors.dart';

class BackButtonWidget extends StatelessWidget {
   void Function()? onPressed;
   BackButtonWidget({
    super.key,
     this.onPressed
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: 5.5.w,
      backgroundColor: AppColors.primaryBackgroundColor,
      child: IconButton(
          onPressed: onPressed,
          icon: const Icon(
            Icons.arrow_back,
            color: Colors.white,
          )),
    );
  }
}
