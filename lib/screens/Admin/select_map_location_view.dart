import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:place_picker_google/place_picker_google.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/utils/app_constants.dart';
import 'package:tourmate/utils/app_messages.dart';
import 'package:tourmate/utils/common_data.dart';
import 'package:tourmate/widgets/common/common_text_widgets.dart';

import '../../utils/app_colors.dart';
import '../../utils/enums.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_button.dart';

import '../../widgets/common_app_bar.dart';
import '../../utils/map.dart';

class SelectMapLocationView extends BaseView {
  const SelectMapLocationView({super.key});

  @override
  _SelectMapLocationState createState() => _SelectMapLocationState();
}

class _SelectMapLocationState extends BaseViewState<SelectMapLocationView> {
  late GoogleMapController _mapController;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget buildView(BuildContext context) {
    return Scaffold(
      appBar: const CommonAppBar(
        title: "Select Locations",
      ),
      backgroundColor: AppColors.scaffoldBackground,
      body: PlacePickerNew(
        usePinPointingSearch: true,
        apiKey: AppCommonData.MAP_API_KEY,
        enableNearbyPlaces: false,
        showSearchInput: true,
        myLocationEnabled: true,
        myLocationButtonEnabled: false,
        onMapCreated: (controller) {
          _mapController = controller;
        },

        searchInputConfig: SearchInputConfig(
          padding: EdgeInsets.symmetric(
            horizontal: 5.w,
            vertical: 2.h,
          ),
          autofocus: false,
          textDirection: TextDirection.ltr,
        ),
        searchInputDecorationConfig: const SearchInputDecorationConfig(
          hintText: "Search Location",
        ),
        selectedPlaceWidgetBuilder: (ctx, state, result, selectedPlace) {
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 2.h),
            child: Column(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: Visibility(
                          visible: selectedPlace != null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SubTitleWidget(
                                title: selectedPlace?.placeName ?? "",
                                size: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primaryBackgroundColor,
                              ),
                              SizedBox(
                                height: 0.5.h,
                              ),
                              SubTitleWidget(
                                title: selectedPlace?.placeDesc ?? "",
                                color: AppColors.indicator,
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                            ],
                          )),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.w),
                      child: Visibility(
                          visible: selectedPlace == null && result != null,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SubTitleWidget(
                                title: AppMessages.locationMoveMsg,
                                size: 11.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.overlay,
                              ),
                              SizedBox(
                                height: 1.h,
                              ),
                              SubTitleWidget(
                                title: result?.name ?? "",
                                size: 13.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.primaryBackgroundColor,
                              ),
                              SizedBox(
                                height: 0.5.h,
                              ),
                              SubTitleWidget(
                                title: result?.formattedAddress ?? "",
                                color: AppColors.indicator,
                              ),
                              SizedBox(
                                height: 1.5.h,
                              ),
                            ],
                          )),
                    ),
                    CommonButton(
                        buttonType: selectedPlace != null
                            ? ButtonType.ENABLED
                            : ButtonType.DISABLED,
                        buttonLabel: "Select Location",
                        width: MediaQuery.sizeOf(context).width,
                        onTap: () {
                          if (selectedPlace != null) {
                            if (AppConstants.selectedPlacesList.any(
                                (existingPlace) =>
                                    existingPlace.id == selectedPlace.id)) {
                              ToastUtils.showCustomToast(
                                  context,
                                  AppMessages.locationDuplicateMsg,
                                  ToastStatus.ERROR);
                            } else {
                              setState(() {
                                AppConstants.selectedPlacesList
                                    .add(selectedPlace);
                              });
                              ToastUtils.showCustomToast(context,
                                  "Location selected!", ToastStatus.SUCCESS);
                              Navigator.pop(context);
                            }
                          }
                        }),
                  ],
                ),
              ],
            ),
          );
        },
        // autocompletePlacesSearchRadius: 0,
      ),
    );
  }
}
