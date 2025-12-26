import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../utils/app_colors.dart';
import 'image_cached_widget.dart';

class CartItemCard extends StatelessWidget {
  const CartItemCard({
    super.key,
    required this.colorScheme,
    required this.imgUrl,
    required this.productName,
    required this.description,
    required this.price,
    required this.qty,
  });

  final String imgUrl;
  final String productName;
  final String description;
  final String price;
  final ColorScheme colorScheme;
  final String qty;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Divider(
          color: AppColors.indicator.withOpacity(0.2),
          thickness: 0.3.w,
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(
              height: 18.h,
              width: 30.w,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 1.8.h),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(4.w)),
                    color: AppColors.indicator.withOpacity(0.12),
                  ),
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
                    child: ImageCachedWidget(
                      imageUrl: imgUrl,
                      fit: BoxFit.fitHeight,
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 3.w,
            ),
            Container(
              width: MediaQuery.sizeOf(context).width / 1.7,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    productName,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                    style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.primary),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Text(
                    description,
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: AppColors.indicator.withOpacity(0.5)),
                  ),
                  SizedBox(
                    height: 1.h,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        price,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: TextStyle(
                            fontSize: 13.sp,
                            fontWeight: FontWeight.w600,
                            color: colorScheme.primary),
                      ),
                      Row(
                        children: [
                          IconButton(
                              onPressed: null,
                              icon: Icon(
                                CupertinoIcons.minus_circle_fill,
                                size: 25.sp,
                              )),
                          Text(
                            qty,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                            style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w500,
                                color: colorScheme.primary),
                          ),
                          IconButton(
                              onPressed: null,
                              icon: Icon(
                                CupertinoIcons.plus_circle_fill,
                                size: 25.sp,
                              )),
                        ],
                      )
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}
