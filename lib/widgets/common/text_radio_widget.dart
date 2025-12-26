import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';


import '../../utils/app_colors.dart';

class TextChoiceRadio extends StatefulWidget {
  final List<String> choices;
  final ValueChanged<String> onChoiceSelected;

  const TextChoiceRadio(
      {Key? key, required this.choices, required this.onChoiceSelected})
      : super(key: key);

  @override
  State<TextChoiceRadio> createState() => _TextChoiceRadioState();
}

class _TextChoiceRadioState extends State<TextChoiceRadio> {
  int _selectedChoiceIndex = -1; // -1 indicates no selection

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: widget.choices.asMap().entries.map((entry) {
          final int index = entry.key;
          final String choice = entry.value;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedChoiceIndex = index;
              });
              widget.onChoiceSelected(choice); // Notify selection change
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.w),
              child: Container(
                height: 7.h,
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2.5.w),
                    border: Border.all(
                      color: _selectedChoiceIndex == index
                          ? colorScheme.primary
                          : AppColors.indicator.withOpacity(0.5),
                      width: _selectedChoiceIndex == index ? 0.4.w : 0.2.w,
                    )),
                child: Center(
                  child: Text(
                    choice,
                    style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w500,
                        color: colorScheme.primary),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
