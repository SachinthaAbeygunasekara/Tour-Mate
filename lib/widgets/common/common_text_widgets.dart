import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class SubTitleWidget extends StatelessWidget {
  final String? title;
  final Color? color;
  final FontWeight? fontWeight;
  final double? size;
  TextAlign? textAlign;

  SubTitleWidget(
      {super.key,
      this.title,
      this.color,
      this.size,
      this.textAlign = TextAlign.start,
      this.fontWeight = FontWeight.w500});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      textAlign: textAlign,
      title ?? "",
      style: TextStyle(
          fontSize: size ?? 11.sp,
          fontWeight: fontWeight,
          color: color ?? colorScheme.primary.withOpacity(0.6)),
    );
  }
}

class TitleTextWidget extends StatelessWidget {
  final String? title;
  final double? size;
  Color? color;
  FontWeight? fontWeight;

  TitleTextWidget({
    super.key,
    this.title,
    this.size,
    this.color,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      title ?? "",
      style: TextStyle(
          fontSize: size ?? 14.sp,
          fontWeight: fontWeight ?? FontWeight.w700,
          color: color ?? colorScheme.primary),
    );
  }
}

class SecondaryTitleTextWidget extends StatelessWidget {
  final String? title;
  final double? size;
  final Color? color;

  const SecondaryTitleTextWidget({
    super.key,
    this.title,
    this.size,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      textAlign: TextAlign.center,
      title ?? "",
      style: TextStyle(
          fontSize: size ?? 12.sp,
          fontWeight: FontWeight.w500,
          color: color ?? colorScheme.primary),
    );
  }
}

class BoldTextWidget extends StatelessWidget {
  final String? title;
  final double? size;
  Color? color;
  FontWeight? fontWeight;

  BoldTextWidget({
    super.key,
    this.title,
    this.size,
    this.color,
    this.fontWeight,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Text(
      textAlign: TextAlign.left,
      title ?? "",
      style: TextStyle(
          fontSize: size ?? 20.sp,
          fontWeight: fontWeight ?? FontWeight.w700,
          color: color ?? colorScheme.primary),
    );
  }
}
