import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sizer/sizer.dart';

import '../../utils/app_colors.dart';
import '../common/common_text_widgets.dart';

class MapCardWidget extends StatelessWidget {
  LatLng target;

  MapCardWidget({required this.target, super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30.h,
      padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(2.5.w),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SubTitleWidget(
                title: "View All Places",
                color: AppColors.primaryTextTitleColor,
                size: 12.sp,
                fontWeight: FontWeight.w600,
              ),
              Icon(
                CupertinoIcons.location_solid,
                color: AppColors.primaryBackgroundColor,
                size: 20.sp,
              ),
            ],
          ),
          SizedBox(
            height: 1.5.h,
          ),
          SizedBox(
            height: 20.h,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2.w),
              child: GoogleMap(
                  liteModeEnabled: true,
                  compassEnabled: false,
                  scrollGesturesEnabled: false,
                  zoomControlsEnabled: false,
                  zoomGesturesEnabled: false,
                  initialCameraPosition: CameraPosition(
                    target: target,
                    zoom: 15.0,
                  )),
            ),
          ),
        ],
      ),
    );
  }
}
