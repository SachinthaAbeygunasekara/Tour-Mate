import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../utils/app_colors.dart';

class SearchBarWidget extends StatefulWidget {
  String? autofill;
  final TextEditingController controller;
  Function(String)? onChange;
  Function()? onPressed;

  SearchBarWidget({
    Key? key,
    this.autofill,
    this.onChange,
    this.onPressed,
    required this.controller,
  }) : super(key: key);

  @override
  _SearchBarWidgetState createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget> {
  late FocusNode myFocusNode;

  @override
  void initState() {
    super.initState();
    myFocusNode = FocusNode();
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 8.h,
          decoration: BoxDecoration(
            color: colorScheme.primary.withOpacity(0.06),
            borderRadius: BorderRadius.all(
              Radius.circular(2.5.w),
            ),
          ),
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 1.w),
              child: TextFormField(
                controller: widget.controller,
                onTap: _requestFocus,
                onChanged: widget.onChange,
                focusNode: myFocusNode,
                decoration: InputDecoration(
                    floatingLabelBehavior: FloatingLabelBehavior.never,
                    labelStyle: TextStyle(
                      color: AppColors.indicator,
                      fontSize: 12.sp,
                    ),
                    border:
                        const OutlineInputBorder(borderSide: BorderSide.none),
                    focusedBorder:
                        const OutlineInputBorder(borderSide: BorderSide.none),
                    label: Text(
                      widget.autofill ?? "",
                    ),
                    prefixIcon: widget.controller.text.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              setState(() {
                                widget.controller.clear();
                              });
                            },
                            icon: Icon(
                              CupertinoIcons.xmark,
                              color: AppColors.indicator,
                              size: 15.sp,
                            ),
                          )
                        : null,
                    suffixIcon: IconButton(
                      onPressed: widget.onPressed,
                      icon: Icon(
                        CupertinoIcons.search,
                        color: AppColors.indicator,
                        size: 20.sp,
                      ),
                    )),
                style: TextStyle(
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w500,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
