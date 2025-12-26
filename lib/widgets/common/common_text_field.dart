import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:sizer/sizer.dart';

import '../../../../utils/app_colors.dart';
import '../../../../utils/app_validator.dart';

class CommonTextField extends StatefulWidget {
  final String? title;
  final List<TextInputFormatter>? formatter;
  final TextEditingController? controller;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  bool? readonly = false;
  String? autofill;
  bool? password = false;
  bool? haveTitle = true;
  Function(String)? onChange;
  double? width;

  CommonTextField({
    Key? key,
    this.title,
    this.formatter = null,
    this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.autofill,
    this.password,
    this.readonly,
    this.onChange,
    this.haveTitle,
    this.width,
  }) : super(key: key);

  @override
  _CommonTextFieldState createState() => _CommonTextFieldState();
}

class _CommonTextFieldState extends State<CommonTextField> {
  late FocusNode myFocusNode;
  late bool _showPassword;

  @override
  void initState() {
    super.initState();
    myFocusNode = FocusNode();
    setState(() {
      _showPassword = false;
    });
  }

  @override
  void dispose() {
    myFocusNode.dispose();
    super.dispose();
  }

  void _requestFocus() {
    setState(() {
      FocusScope.of(context).requestFocus(myFocusNode);
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.only(bottom: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          widget.haveTitle == true
              ? Padding(
                  padding: EdgeInsets.only(bottom: 1.h),
                  child: Text(
                    widget.title ?? "",
                    style: TextStyle(
                      color: colorScheme.primary,
                      fontSize: 12.sp,
                    ),
                  ),
                )
              : const SizedBox.shrink(),
          Container(
            height: 8.h,
            width: widget.width ?? MediaQuery.sizeOf(context).width,
            decoration: BoxDecoration(
              color: colorScheme.primary.withOpacity(0.06),
              borderRadius: BorderRadius.all(
                Radius.circular(2.5.w),
              ),
            ),
            child: TextFormField(
              inputFormatters: [
                if (widget.formatter != null) ...?widget.formatter,
                FilteringTextInputFormatter.deny(
                  RegExp(AppValidator().emojiRegexp),
                ),
              ],
              obscureText: widget.password == true
                  ? (_showPassword == false ? true : false)
                  : false,
              onTap: _requestFocus,
              onChanged: widget.onChange,
              controller: widget.controller,
              keyboardType: widget.keyboardType,
              focusNode: myFocusNode,
              decoration: InputDecoration(
                floatingLabelBehavior: FloatingLabelBehavior.never,
                labelStyle: TextStyle(
                  color: Colors.grey,
                  fontSize: 12.sp,
                ),
                border: const OutlineInputBorder(borderSide: BorderSide.none),
                focusedBorder:
                    const OutlineInputBorder(borderSide: BorderSide.none),
                label: Text(
                  widget.autofill ?? "",
                ),
                suffixIconColor: colorScheme.primary,
                suffixIcon: widget.password!
                    ? GestureDetector(
                        onTap: () {
                          setState(() {
                            _showPassword = !_showPassword;
                          });
                        },
                        child: Icon(
                          _showPassword == true
                              ? CupertinoIcons.eye_slash_fill
                              : CupertinoIcons.eye_fill,
                          color: AppColors.indicator,
                          size: 15.sp,
                        ),
                      )
                    : null,
              ),
              style: TextStyle(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: colorScheme.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
