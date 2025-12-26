import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../../../utils/app_colors.dart';

class DatePicker extends StatefulWidget {
  DatePicker({
    super.key,
    this.firstDate,
    this.lastDate,
    required this.onChange,
    this.labelText,
    this.title,
    this.initialValue,
    this.initialDate,
  });

  final Function onChange;
  final String? labelText;
  String? initialValue;
  String? title;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final DateTime? initialDate;

  @override
  _DatePickerState createState() => _DatePickerState();
}

class _DatePickerState extends State<DatePicker> {
  DateTime? selectedDate;

  @override
  void initState() {
    super.initState();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      locale: const Locale('en', 'IN'),
      initialDate: widget.initialDate ?? DateTime.now(),
      firstDate: widget.firstDate ?? DateTime(1955),
      lastDate: widget.lastDate ?? DateTime(3000),
      initialEntryMode: DatePickerEntryMode.calendarOnly,
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.secondaryPrimaryColor,
              onPrimary: AppColors.whiteColor,
              surface: AppColors.whiteColor,
              background: AppColors.secondaryPrimaryColor,
              onBackground: AppColors.secondaryPrimaryColor,
              secondary: AppColors.secondaryPrimaryColor,
              onSecondary: AppColors.secondaryPrimaryColor,
              onSurface: AppColors.primaryTextDarkColor,
            ),
            dialogBackgroundColor: AppColors.whiteColor,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        final DateFormat dateFormat = DateFormat('yyyy-MM-dd');
        final String formattedDate = dateFormat.format(selectedDate!);
        widget.onChange(formattedDate);
        // text = formattedDate;
        widget.initialValue = formattedDate;
      });
    } else if (picked != null && picked == selectedDate) {
      setState(() {
        selectedDate = picked;
        final DateFormat dateFormat = DateFormat('yyyy-MM-dd');
        final String formattedDate = dateFormat.format(selectedDate!);
        widget.onChange(formattedDate);
        // text = formattedDate;
        widget.initialValue = formattedDate;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: GestureDetector(
        onTap: () async {
          _selectDate(context);
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              widget.title ?? "",
              style: TextStyle(
                color: colorScheme.primary,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(
              height: 1.h,
            ),
            Container(
              height: 8.h,
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.06),
                borderRadius: BorderRadius.all(
                  Radius.circular(2.5.w),
                ),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 3.w),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    widget.initialValue != ""
                        ? Text(
                            widget.initialValue!,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12.sp,
                            ),
                          )
                        : Text(
                            widget.labelText ?? "",
                            style: TextStyle(
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                              color: colorScheme.primary,
                            ),
                          ),
                    Icon(
                      CupertinoIcons.calendar,
                      color: AppColors.indicator,
                      size: 16.sp,
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
