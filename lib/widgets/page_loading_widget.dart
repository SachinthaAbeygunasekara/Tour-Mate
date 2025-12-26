import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

import '../utils/app_images.dart';

class PageLoadingWidget extends StatelessWidget {
  String? pageLoading;

  PageLoadingWidget({super.key, this.pageLoading});

  @override
  Widget build(BuildContext context) {
    return Container(
      child: Lottie.asset(pageLoading ?? AppImages.pageLoading,
          fit: BoxFit.fill, width: MediaQuery.sizeOf(context).width),
    );
  }
}
