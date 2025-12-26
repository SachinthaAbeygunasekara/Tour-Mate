import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class SmallText extends StatelessWidget {
  final String text;
  Color? color;
  double size;
  FontWeight fontWeight;

  SmallText({
    Key? key,
    required this.text,
    this.color = const Color(0xFFccc7c5),
    this.size = 12,
    this.fontWeight = FontWeight.normal,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: size.sp,
        color: color,
        fontWeight: fontWeight,
      ),
    );
  }
}
