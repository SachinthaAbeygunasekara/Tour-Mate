import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../utils/app_colors.dart';
import '../../utils/app_images.dart';

class MemberCardWidget extends StatefulWidget {
  MemberCardWidget({
    super.key,
    required this.imgUrl,
    required this.name,
    this.desc,
    this.onTap,
    this.showTrailing = false,
  });

  final String name;
  final String? desc;
  void Function()? onTap;
  final String imgUrl;
  final bool? showTrailing;

  @override
  State<MemberCardWidget> createState() => _MemberCardWidgetState();
}

class _MemberCardWidgetState extends State<MemberCardWidget> {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: widget.onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      contentPadding: EdgeInsets.symmetric(vertical: 0.1.h, horizontal: 1.w),
      leading: CircleAvatar(
        radius: 7.w,
        child: CachedNetworkImage(
          imageUrl: widget.imgUrl,
          imageBuilder: (context, imageProvider) => Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              image: DecorationImage(
                image: imageProvider,
                fit: BoxFit.cover,
              ),
            ),
          ),
          placeholder: (context, url) => CirclePlaceHolder(
            radius: 7.w,
          ),
          errorWidget: (context, url, error) => CirclePlaceHolder(
            radius: 7.w,
          ),
        ),
      ),
      trailing: widget.showTrailing == true
          ? Icon(
              CupertinoIcons.phone_circle_fill,
              size: 20.sp,

            )
          : null,
      title: Text(
        widget.name,
        style: TextStyle(
          fontSize: 12.sp,
          fontWeight: FontWeight.normal,
        ),
        softWrap: true,
      ),
      subtitle: (widget.desc != null && widget.desc != "")
          ? Padding(
              padding: EdgeInsets.only(top: 0.1.h),
              child: Text(
                widget.desc ?? "",
                style: TextStyle(
                    fontWeight: FontWeight.w400,
                    fontSize: 11.sp,
                    color: AppColors.indicator),
              ),
            )
          : null,
    );
  }
}

class CirclePlaceHolder extends StatelessWidget {
  double? radius;

  CirclePlaceHolder({
    this.radius,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundImage: const AssetImage(AppImages.profilePhoto),
    );
  }
}
