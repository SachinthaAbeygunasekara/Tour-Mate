import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';
import 'package:tourmate/screens/Admin/home_view/admin_home_view.dart';

import '../../services/Trip/trip_data_service.dart';
import '../../utils/app_colors.dart';
import '../../widgets/common/base_view.dart';
import '../nav_bar_screens/home_vew.dart';
import 'account_view.dart';

class BottomNavBarView extends BaseView {
  const BottomNavBarView({Key? key}) : super(key: key);

  @override
  _BottomNavBarState createState() => _BottomNavBarState();
}

class _BottomNavBarState extends BaseViewState<BottomNavBarView> {
  @override
  void initState() {
    super.initState();
    if (mounted) {
      Future.delayed(const Duration(milliseconds: 10)).then(
        (value) => _fetch(),
      );
    }
  }

  List<Widget> _buildScreens() {
    return [
      const HomeView(),
      AccountView(),
    ];
  }

  List<PersistentBottomNavBarItem> _navBarsItems() {
    return [
      PersistentBottomNavBarItem(
        icon: const Icon(CupertinoIcons.house_fill),
        inactiveIcon: Icon(
          CupertinoIcons.house,
          size: 16.sp,
        ),
        title: "Home",
        iconSize: 18.sp,
        activeColorPrimary: AppColors.secondaryPrimaryColor,
        inactiveColorPrimary: AppColors.indicator,
      ),
      PersistentBottomNavBarItem(
        icon: const Icon(CupertinoIcons.person_solid),
        inactiveIcon: Icon(
          CupertinoIcons.person,
          size: 16.sp,
        ),
        title: "Account",
        iconSize: 18.sp,
        activeColorPrimary: AppColors.secondaryPrimaryColor,
        inactiveColorPrimary: AppColors.indicator,
      ),
    ];
  }

  @override
  Widget buildView(BuildContext context) {
    PersistentTabController controller =
        PersistentTabController(initialIndex: 0);

    final colorScheme = Theme.of(context).colorScheme;
    return PersistentTabView(
      context,
      controller: controller,
      screens: _buildScreens(),
      items: _navBarsItems(),
      confineToSafeArea: true,
      backgroundColor: colorScheme.primary,
      handleAndroidBackButtonPress: false,
      resizeToAvoidBottomInset: true,
      stateManagement: true,
      hideNavigationBarWhenKeyboardAppears: true,
      decoration: NavBarDecoration(
        colorBehindNavBar: colorScheme.secondary,
      ),
      animationSettings: const NavBarAnimationSettings(
          navBarItemAnimation: ItemAnimationSettings(
              curve: Curves.ease, duration: Duration(milliseconds: 200)),
          screenTransitionAnimation: ScreenTransitionAnimationSettings(
              animateTabTransition: true,
              curve: Curves.ease,
              duration: Duration(milliseconds: 200))),
      navBarStyle: NavBarStyle.style12,
    );
  }

  Future<void> _fetch() async {
    await Provider.of<TripDataService>(context, listen: false).fetchTripList(
        onFail: (e) {
      print(e);
    }, onSuccess: () {
      print("success");
    });
  }
}
