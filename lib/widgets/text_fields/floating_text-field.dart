import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../../utils/app_colors.dart';
import '../../../../utils/app_validator.dart';

class FloatingTextField extends StatefulWidget {
  final String? title;
  final bool isInfoIconVisible;
  final List<TextInputFormatter>? formatter;
  final TextEditingController controller;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  bool? readonly = false;
  String? autofill;
  bool? password = false;
  Function(String)? onChange;
  int? maxLength;
  String? Function(String?)? validator;
  double? width;
  final bool? isTextArea;
  bool? isViewOnly = false;

  FloatingTextField({
    Key? key,
    this.title,
    required this.isInfoIconVisible,
    this.formatter = null,
    required this.controller,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.autofill,
    this.password,
    this.readonly,
    this.onChange,
    this.isTextArea = false,
    this.isViewOnly,
    required this.validator,
    this.maxLength = 35,
    this.width,
  }) : super(key: key);

  @override
  _FloatingTextFieldState createState() => _FloatingTextFieldState();
}

class _FloatingTextFieldState extends State<FloatingTextField> {
  late FocusNode myFocusNode;
  late bool _showPassword;
  bool _isValid = true;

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
    return Column(
      children: [
        Container(
          width: widget.width,
          height: null,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(
              Radius.circular(2.w),
            ),
            // color: AppColors.tooLightGrayColor,
          ),
          child: TextFormField(
            enabled: widget.readonly != true ? true : false,
            validator: widget.validator,
            maxLength: widget.isTextArea == true ? null : widget.maxLength,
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
            maxLengthEnforcement: MaxLengthEnforcement.enforced,
            maxLines: widget.isTextArea == true ? null : 1,
            buildCounter: (context,
                    {required currentLength,
                    required isFocused,
                    required maxLength}) =>
                null,
            onChanged: widget.readonly != true
                ? (value) {
                    widget.onChange?.call(value);
                    setState(() {
                      _isValid = widget.validator!(value) == null;
                    });
                  }
                : null,
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            textCapitalization: widget.textCapitalization,
            focusNode: myFocusNode,
            decoration: InputDecoration(
              floatingLabelStyle: TextStyle(
                  color: getTextColor(),
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w500),
              labelStyle: TextStyle(
                color: Colors.grey,
                fontSize: 12.sp,
              ),

              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(color: getBorderColor(), width: 1),
              ),
              border: OutlineInputBorder(
                borderSide: BorderSide(color: getBorderColor(), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: getBorderColor(), width: 1.5),
              ),
              errorMaxLines: 1,
              // hintStyle: TextStyle(fontSize:60.sp,),
              label: Text(
                widget.autofill!,
              ),
              suffixIconColor: AppColors.primaryTextDarkColor,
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
                        size: 12.sp,
                      ),
                    )
                  : null,
            ),
            style: TextStyle(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: widget.readonly != true
                  ? AppColors.secondaryTextDarkColor
                  : widget.isViewOnly != true
                      ? AppColors.indicator
                      : AppColors.primaryBackgroundColor,
            ),
          ),
        ),
        SizedBox(height: _isValid != true ? 3.h : 2.5.h),
      ],
    );
  }

  Color getTextColor() {
    if (widget.controller.text.isNotEmpty) {
      if (_isValid != true) {
        return Colors.red.shade900;
      } else {
        return AppColors.indicator;
      }
    } else {
      if (_isValid != true) {
        return Colors.red.shade900;
      } else {
        return AppColors.primaryTextDarkColor;
      }
    }
  }

  Color getBorderColor() {
    if (widget.controller.text.isNotEmpty) {
      if (_isValid != true) {
        return Colors.red.shade900;
      } else {
        return AppColors.indicator;
      }
    } else {
      if (_isValid != true) {
        return Colors.red.shade900;
      } else {
        return AppColors.primaryTextDarkColor;
      }
    }
  }
}
