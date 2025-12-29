import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import '../../services/weather/weather_service.dart';
import '../../widgets/weather/weather_card.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/screens/common_screens/trip_list_view.dart';
import 'package:tourmate/screens/trip_views/trip_detail_view.dart';
import 'package:tourmate/utils/app_colors.dart';
import 'package:tourmate/utils/app_images.dart';
import 'package:tourmate/utils/common_data.dart';
import 'package:tourmate/widgets/card_widgets/trip_card_widget.dart';
import '../../cloud_service/local_storage.dart';
import '../../cloud_service/notification_service.dart';
import '../../models/Trip/trip_detail_data.dart';
import '../../models/all_student_data.dart';
import '../../services/Trip/trip_data_service.dart';
import '../../services/get_student_data_service.dart';
import '../../utils/app_messages.dart';
import '../../utils/enums.dart';
import '../../utils/navigation_route.dart';
import '../../utils/toast_widget.dart';
import '../../widgets/card_widgets/image_card_widgets.dart';
import '../../widgets/common/base_view.dart';
import '../../widgets/common/common_text_widgets.dart';
import '../../widgets/page_loading_widget.dart';

class HomeView extends BaseView {
  const HomeView({super.key});

  @override
  _HomeViewState createState() => _HomeViewState();
}

class _HomeViewState extends BaseViewState<HomeView>
    with TickerProviderStateMixin {
  List<Tab> tabs = <Tab>[
    const Tab(text: 'Past'),
    const Tab(text: 'Ongoing'),
    const Tab(text: 'Scheduled'),
  ];
  late final TabController tabController =
      TabController(length: tabs.length, vsync: this);
  LocalDataSource _appSharedData = LocalDataSource();
  AllStudentData? _userData;

  @override
  void initState() {
    super.initState();
    _getUserData();
    // trigger weather fetch after first frame to avoid starting async work inside build
    WidgetsBinding.instance.addPostFrameCallback((_) {
      try {
        Provider.of<WeatherService>(context, listen: false).fetchWeather();
      } catch (e) {
        // ignore
      }
    });
  }

  @override
  Widget buildView(BuildContext context) {
    final userData = Provider.of<GetStudentDataService>(context);
    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground,
      body: SafeArea(
        child: Consumer<TripDataService>(
          builder: (_, tripDataService, __) {
            tripDataService.tripDetailsList?.sort((a, b) {
              final aStartDate = DateTime.parse(a.startDate!);
              final bStartDate = DateTime.parse(b.startDate!);
              return bStartDate.compareTo(aStartDate); // Descending order
            });
            tripDataService.tripDetailsListPast?.sort((a, b) {
              final aStartDate = DateTime.parse(a.startDate!);
              final bStartDate = DateTime.parse(b.startDate!);
              return bStartDate.compareTo(aStartDate); // Descending order
            });
            tripDataService.tripDetailsListCurrent?.sort((a, b) {
              final aStartDate = DateTime.parse(a.startDate!);
              final bStartDate = DateTime.parse(b.startDate!);
              return bStartDate.compareTo(aStartDate); // Descending order
            });
            tripDataService.tripDetailsListFuture?.sort((a, b) {
              final aStartDate = DateTime.parse(a.startDate!);
              final bStartDate = DateTime.parse(b.startDate!);
              return bStartDate.compareTo(aStartDate); // Descending order
            });
            return tripDataService.isLoading
                ? Stack(
                    children: [
                      Positioned(
                        bottom: 0,
                        child: PageLoadingWidget(
                          pageLoading: AppImages.walking,
                        ),
                      ),
                      Align(
                          alignment: Alignment.center,
                          child: PageLoadingWidget()),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 1.h,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  TitleTextWidget(
                                    title:
                                        "Hi, ${userData.user?.registerDetails?.firstName ?? ""} ${userData.user?.registerDetails?.lastName ?? ""}",
                                    color: AppColors.primaryTextTitleColor,
                                    fontWeight: FontWeight.w500,
                                    size: 14.sp,
                                  ),
                                  TitleTextWidget(
                                    title: greeting(),
                                    color: AppColors.indicator,
                                    fontWeight: FontWeight.w400,
                                    size: 12.sp,
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(width: 2.w),
                            // Weather card
                            Consumer<WeatherService>(
                              builder: (context, weatherService, _) {
                                return WeatherCard(
                                  weather: weatherService.currentWeather,
                                  isLoading: weatherService.isLoading,
                                  error: weatherService.error,
                                  onRefresh: () => weatherService.refresh(),
                                );
                              },
                            ),
                            CircleAvatar(
                              radius: 6.w,
                              child: CachedNetworkImage(
                                imageUrl: userData
                                        .user?.registerDetails?.userImageUrl ??
                                    AppCommonData.default_img_url,
                                imageBuilder: (context, imageProvider) =>
                                    Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: imageProvider,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                placeholder: (context, url) =>
                                    CirclePlaceHolder(
                                  radius: 6.w,
                                ),
                                errorWidget: (context, url, error) =>
                                    CirclePlaceHolder(
                                  radius: 6.w,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 1.5.h,
                      ),
                      Expanded(
                        child: FilterTripListView(
                          userId: _userData?.id ?? "",
                          tabController: tabController,
                          tripDetailsListPast:
                              tripDataService.tripDetailsListPast,
                          tripDetailsListCurrent:
                              tripDataService.tripDetailsListCurrent,
                          tripDetailsListFuture:
                              tripDataService.tripDetailsListFuture,
                          tabs: tabs,
                          onTapTripPast: (item) {
                            bool? isJoined = tripDataService
                                .tripDetailsListPast?[item].tripMembers
                                ?.contains(_userData?.id);
                            _callTripById(
                                tripDataService
                                    .tripDetailsListPast?[item].tripId,
                                tripDataService,
                                isJoined);
                          },
                          onTapTripCurrent: (item) {
                            bool? isJoined = tripDataService
                                .tripDetailsListCurrent?[item].tripMembers
                                ?.contains(_userData?.id);
                            _callTripById(
                                tripDataService
                                    .tripDetailsListCurrent?[item].tripId,
                                tripDataService,
                                isJoined);
                          },
                          onTapTripFuture: (item) {
                            bool? isJoined = tripDataService
                                .tripDetailsListFuture?[item].tripMembers
                                ?.contains(_userData?.id);
                            _callTripById(
                                tripDataService
                                    .tripDetailsListFuture?[item].tripId,
                                tripDataService,
                                isJoined);
                          },
                        ),
                      ),
                    ],
                  );
          },
        ),
      ),
    );
  }

  Future<void> _callTripById(
      String? tripId, TripDataService tripDataService, bool? isJoined) async {
    await tripDataService.fetchTripById(
        tripId: tripId,
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });
    await tripDataService.fetchTripDetailsWithUsers(
        tripId: tripId,
        onSuccess: () {},
        onFail: (error) {
          ToastUtils.showCustomToast(context, error, ToastStatus.ERROR);
        });

    if (isJoined == true && _userData?.userType == UserRoleType.TEACHER.name) {
      NotificationService.instance.subscribeToTopic(tripId ?? "");
    }
    if (mounted) {
      PersistentNavBarNavigator.pushNewScreen(
        context,
        screen: TripDetailView(
          tripId: tripId,
        ),
        withNavBar: false,
        pageTransitionAnimation: PageTransitionAnimation.fade,
      );
    }
  }

  Future<void> _getUserData() async {
    if (mounted) {
      _userData = await _appSharedData.getUserData();
      setState(() {
        tabController.animateTo(1);
      });
    }
  }
}
