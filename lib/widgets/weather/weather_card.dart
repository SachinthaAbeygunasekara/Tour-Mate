import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../models/weather/weather.dart';
import '../../utils/app_colors.dart';

class WeatherCard extends StatelessWidget {
  final Weather? weather;
  final bool isLoading;
  final String? error;
  final VoidCallback? onRefresh;

  const WeatherCard({
    Key? key,
    this.weather,
    this.isLoading = false,
    this.error,
    this.onRefresh,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(2.w),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isLoading)
            SizedBox(
              width: 8.w,
              height: 8.w,
              child: const CircularProgressIndicator(strokeWidth: 2),
            )
          else if (weather != null)
            Image.network(
              weather!.iconUrl,
              width: 8.w,
              height: 8.w,
              errorBuilder: (c, e, s) => const SizedBox.shrink(),
            )
          else
            Icon(Icons.cloud, size: 8.w, color: AppColors.indicator),
          SizedBox(width: 2.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                weather != null ? '${weather!.tempC.toStringAsFixed(0)}°C' : (isLoading ? '...' : '--°C'),
                style: TextStyle(fontSize: 12.sp, fontWeight: FontWeight.w600),
              ),
              SizedBox(height: 0.5.h),
              SizedBox(
                width: 28.w,
                child: Text(
                  weather != null ? weather!.condition : (error ?? ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 9.sp, color: AppColors.indicator),
                ),
              ),
            ],
          ),
          SizedBox(width: 2.w),
          IconButton(
            onPressed: onRefresh,
            icon: const Icon(Icons.refresh),
            splashRadius: 20,
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}
