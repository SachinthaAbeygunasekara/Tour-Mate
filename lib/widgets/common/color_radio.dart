import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

class ColorChoiceRadio extends StatefulWidget {
  final List<Color> colors;
  final ValueChanged<Color> onColorSelected;
  final bool isEnable;

  const ColorChoiceRadio(
      {Key? key,
      required this.colors,
      required this.onColorSelected,
      this.isEnable = true})
      : super(key: key);

  @override
  State<ColorChoiceRadio> createState() => _ColorChoiceRadioState();
}

class _ColorChoiceRadioState extends State<ColorChoiceRadio> {
  int _selectedColorIndex = -1; // -1 indicates no selection

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: widget.colors.asMap().entries.map((entry) {
          final int index = entry.key;
          final Color color = entry.value;
          return GestureDetector(
            onTap: widget.isEnable == true
                ? () {
                    setState(() {
                      _selectedColorIndex = index;
                    });
                    widget.onColorSelected(color); // Notify selection change
                  }
                : () {},
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              child: Container(
                width: 13.w,
                height: 6.h,
                decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.rectangle,
                    borderRadius: BorderRadius.all(Radius.circular(2.5.w))),
                child: _selectedColorIndex == index
                    ? Icon(
                        CupertinoIcons.checkmark,
                        size: 16.sp,
                        color: Colors.white,
                      )
                    : null,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
