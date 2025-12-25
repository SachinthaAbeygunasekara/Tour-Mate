import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../../utils/app_colors.dart';
import '../../../../utils/app_constants.dart';
import '../../utils/common_data.dart';

class DropDownOptionsPopUpWidget extends StatefulWidget {
  const DropDownOptionsPopUpWidget({
    super.key,
  });

  @override
  State<DropDownOptionsPopUpWidget> createState() =>
      _DropDownOptionsPopUpWidgetState();
}

class _DropDownOptionsPopUpWidgetState
    extends State<DropDownOptionsPopUpWidget> {
  void _onDeliverySelected(int index) {
    setState(() {
      AppConstants.selectedUserRoleIndex = index;
      AppConstants.userRoleDroDownValue = IconDropDownOption(
          id: AppCommonData.userRoleList[index].id,
          title: AppCommonData.userRoleList[index].title,
          iconData: AppCommonData.userRoleList[index].iconData);
    });

    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 90.w,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(5.w),
        ),
        child: Padding(
          padding:
              EdgeInsets.only(left: 6.w, right: 6.w, bottom: 2.h, top: 2.h),
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Material(
                  color: Colors.transparent,
                  child: SizedBox(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      child: Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 2.h,
                            ),
                            Text(
                              "Select User Type",
                              style: TextStyle(
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.primaryBackgroundColor),
                            ),
                            SizedBox(
                              height: 2.h,
                            ),
                            ListView.builder(
                              shrinkWrap: true,
                              itemCount: AppCommonData.userRoleList.length,
                              itemBuilder: (context, index) {
                                final option =
                                    AppCommonData.userRoleList[index];
                                final isSelected =
                                    AppConstants.selectedUserRoleIndex == index;
                                return Padding(
                                  padding: EdgeInsets.symmetric(
                                      vertical: 1.h, horizontal: 2.w),
                                  child: ListTile(
                                    selectedTileColor:
                                        AppColors.primaryBackgroundColor,
                                    contentPadding: EdgeInsets.symmetric(
                                        vertical: 1.h, horizontal: 5.w),
                                    leading: Icon(
                                      isSelected
                                          ? CupertinoIcons.checkmark_alt_circle
                                          : CupertinoIcons.circle,
                                      color: isSelected
                                          ? AppColors.secondaryPrimaryColor
                                          : AppColors.indicator,
                                      size: 16.sp,
                                    ),
                                    title: Text(
                                      option.title,
                                      style: TextStyle(
                                          fontSize: 12.sp,
                                          fontWeight: FontWeight.w500,
                                          color: isSelected
                                              ? AppColors.whiteColor
                                              : AppColors
                                                  .primaryBackgroundColor),
                                    ),
                                    trailing: Icon(
                                      option.iconData,
                                      color: isSelected
                                          ? AppColors.whiteColor
                                          : AppColors.primaryBackgroundColor,
                                      size: 13.sp,
                                    ),
                                    selected: isSelected,
                                    shape: isSelected
                                        ? RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(2.5.w),
                                            side: BorderSide(
                                                color: AppColors
                                                    .primaryBackgroundColor,
                                                width: 0.3.w),
                                          )
                                        : RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(2.5.w),
                                            side: BorderSide(
                                                color: AppColors.indicator
                                                    .withOpacity(0.3),
                                                width: 0.2.w),
                                          ),
                                    onTap: () => _onDeliverySelected(index),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
