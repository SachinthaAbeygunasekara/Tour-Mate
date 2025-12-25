
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import 'image_place_holder_widget.dart';

class ImageCachedWidget extends StatelessWidget {
  final String imageUrl;
  final BoxFit? fit;

  const ImageCachedWidget({
    required this.imageUrl,
    this.fit = BoxFit.fill,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl,
      imageBuilder: (context, imageProvider) => Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5.w),
          image: DecorationImage(
            image: imageProvider,
            fit: fit,
          ),
        ),
      ),
      placeholder: (context, url) =>
          const Center(child: IamgePlaceHolderWdget()),
      errorWidget: (context, url, error) => ImageErrorWidget(),
    );
  }
}
