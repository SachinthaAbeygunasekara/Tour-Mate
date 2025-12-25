import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../utils/app_colors.dart';
import '../common/common_button.dart';
import '../common/common_text_widgets.dart';

class BottomSheetBuilder extends StatefulWidget {
  final Widget title;
  final List<Widget> children;
  final Widget? buttons;
  final bool? isSearch;
  final void Function(String)? onSearch;
  final bool isAttachmentSheet;
  final bool isTwoButton;

  const BottomSheetBuilder({
    Key? key,
    required this.title,
    required this.children,
    this.buttons,
    this.isSearch = false,
    this.onSearch,
    this.isAttachmentSheet = false,
    this.isTwoButton = false,
  }) : super(key: key);

  @override
  State<BottomSheetBuilder> createState() => _BottomSheetBuilderState();
}

class _BottomSheetBuilderState extends State<BottomSheetBuilder> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 6, sigmaY: 6),
      child: Container(
        width: double.maxFinite,
        decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(5.w), topRight: Radius.circular(5.w))),
        child: Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: SizedBox(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                Padding(
                  padding: EdgeInsets.only(top: 0.5.h, bottom: 1.h),
                  child: Container(
                    height: 1.h,
                    width: 15.w,
                    margin: EdgeInsets.only(top: 1.3.h),
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(Radius.circular(10.w)),
                        color: AppColors.lightColor),
                  ),
                ),
                widget.title,
                SizedBox(
                  height: 1.5.h,
                ),
                Flexible(
                  child: SingleChildScrollView(
                    physics: const ClampingScrollPhysics(),
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ...widget.children,
                        ],
                      ),
                    ),
                  ),
                ),
                // widget.buttons!=null?  3.64.verticalSpace:3.64.verticalSpace,

                widget.buttons ?? const SizedBox.shrink(),
                SizedBox(
                  height: 1.h,
                ),
              ])),
        ),
      ),
    );
  }

  void _showBottomSheet() {
    showModalBottomSheet(
        isScrollControlled: true,
        useRootNavigator: true,
        useSafeArea: true,
        context: context,
        barrierColor: AppColors.primaryBackgroundColor.withOpacity(0.5),
        backgroundColor: Colors.transparent,
        builder: (
          context,
        ) =>
            StatefulBuilder(
              builder: (context, setState) {
                return GestureDetector(
                  onTap: () {
                    FocusScope.of(context).requestFocus(FocusNode());
                  },
                  child: BottomSheetBuilder(
                    isAttachmentSheet: true,
                    title: SubTitleWidget(
                      title: "Add New Trip",
                      size: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primaryBackgroundColor,
                    ),
                    buttons: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 2.w),
                      child: CommonButton(
                          buttonLabel: "Back",
                          width: MediaQuery.sizeOf(context).width,
                          onTap: () {
                            setState(() {});
                          }),
                    ),
                    children: [],
                  ),
                );
              },
            ));
  }
}
