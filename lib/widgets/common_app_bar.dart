import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../cloud_service/local_storage.dart';
import '../utils/app_colors.dart';
import '../utils/navigation_route.dart';
import 'common/common_text_widgets.dart';

class CommonAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final bool? showAction;

  const CommonAppBar({super.key, this.title, this.showAction = false})
      : preferredSize = const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    LocalDataSource _appSharedData = LocalDataSource();
    return AppBar(
      actions: [
        showAction == true
            ? IconButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Exit App'),
                      content: const Text(
                          'Are you sure you want to exit the application?'),
                      actions: <Widget>[
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('No'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Yes'),
                        ),
                      ],
                    ),
                  ).then(
                    (value) async {
                      if (value == true) {
                        await _appSharedData.clearAll();
                        Navigator.pushNamedAndRemoveUntil(
                            context, Routes.SPLASH_VIEW, (route) => false);
                      }
                    },
                  );
                },
                icon: const Icon(Icons.exit_to_app))
            : const SizedBox.shrink()
      ],
      centerTitle: true,
      title: TitleTextWidget(
        title: title,
        color: AppColors.whiteColor,
        fontWeight: FontWeight.w600,
        size: 14.sp,
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1),
        child: Container(
          height: 0.5.h,
          width: double.infinity,
          color: AppColors.primaryColor,
        ),
      ),
      backgroundColor: AppColors.primaryBackgroundColor,
      foregroundColor: Colors.white,
    );
  }

  @override
  final Size preferredSize;
}
