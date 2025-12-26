import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import '../../../../utils/app_colors.dart';

class ExpandableTextWidget extends StatefulWidget {
  final String text;

  const ExpandableTextWidget({Key? key, required this.text}) : super(key: key);

  @override
  State<ExpandableTextWidget> createState() => _ExpandableTextWidgetState();
}

class _ExpandableTextWidgetState extends State<ExpandableTextWidget> {
  late String firstHalf;
  late String secondHalf;
  bool hiddenText = true;
  int textHeight = 250;

  @override
  void initState() {
    super.initState();
    if (widget.text.length > textHeight) {
      firstHalf = widget.text.substring(0, textHeight);
      secondHalf = widget.text.substring(textHeight + 1, widget.text.length);
    } else {
      firstHalf = widget.text;
      secondHalf = "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: secondHalf.isEmpty
          ? Text(
              firstHalf,
              style: TextStyle(
                  fontSize: 11.sp,
                  color: AppColors.indicator,
                  fontWeight: FontWeight.w400),
            )
          : Column(
              children: [
                Text(
                  hiddenText ? ("$firstHalf...") : firstHalf + secondHalf,
                  style: TextStyle(
                      fontSize: 11.sp,
                      color: AppColors.indicator,
                      fontWeight: FontWeight.w400),
                ),
                GestureDetector(
                  child: Row(
                    children: [
                      Text(
                        hiddenText ? "Show more" : "Show less",
                        style: TextStyle(
                            fontSize: 11.sp,
                            color: AppColors.indicator,
                            fontWeight: FontWeight.w400),
                      ),
                      Icon(
                        hiddenText
                            ? Icons.arrow_drop_down
                            : Icons.arrow_drop_up,
                        color: AppColors.indicator,
                      ),
                    ],
                  ),
                  onTap: () {
                    setState(() {
                      hiddenText = !hiddenText;
                    });
                  },
                ),
              ],
            ),
    );
  }
}
