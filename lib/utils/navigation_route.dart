import 'package:flutter/material.dart';
import 'package:page_transition/page_transition.dart';
import 'package:tourmate/screens/Admin/home_view/admin_home_view.dart';
import 'package:tourmate/screens/Admin/home_view/payments_view.dart';
import 'package:tourmate/screens/Parent/parent_home_view.dart';
import 'package:tourmate/screens/Parent/search_connection_view.dart';
import 'package:tourmate/screens/Student/register_trip_view.dart';
import 'package:tourmate/screens/Teacher/teacher_ragistration_view.dart';
import 'package:tourmate/screens/account_registraion/account_registration_view.dart';
import 'package:tourmate/screens/bottom_nav_bar/account_view.dart';
import 'package:tourmate/screens/bottom_nav_bar/bottom_nav_bar.dart';
import 'package:tourmate/screens/bottom_nav_bar/show_markers_map/show_markers_map.dart';
import 'package:tourmate/screens/bottom_nav_bar/waiting_view.dart';
import 'package:tourmate/screens/group/group_members.dart';
import 'package:tourmate/screens/nav_bar_screens/home_vew.dart';
import 'package:tourmate/screens/pin_post/create_post_view.dart';
import 'package:tourmate/screens/pin_post/main_banner_post.dart';
import 'package:tourmate/screens/pre_login/sign_up_view.dart';

import '../models/Trip/trip_detail_data.dart';
import '../models/response/trip_user_response.dart';
import '../screens/Admin/home_view/add_new_trip_view.dart';
import '../screens/Admin/select_map_location_view.dart';
import '../screens/pin_post/pin_post_view.dart';
import '../screens/pre_login/forgot_password_view.dart';
import '../screens/pre_login/login_view.dart';
import '../screens/pre_login/splash_view.dart';
import '../screens/trip_views/trip_detail_view.dart';

class Routes {
  static const String SPLASH_VIEW = "SPLASH_VIEW";
  static const String LOGIN_VIEW = "LOGIN_VIEW";
  static const String HOME_VIEW = "HOME_VIEW";
  static const String FORGOT_PASSWORD = "FORGOT_PASSWORD";
  static const String SIGN_UP = "SIGN_UP";
  static const String MAIN_BANNER_PIN_POST = "MAIN_BANNER_PIN_POST";
  static const String ALL_GROUP_MEMBERS_VIEW = "ALL_GROUP_MEMBERS_VIEW";
  static const String BOTTOM_NAV_VIEW = "BOTTOM_NAV_VIEW";
  static const String PIN_POST = "PIN_POST";
  static const String ACCOUNT_REGISTRATION_VIEW = "ACCOUNT_REGISTRATION_VIEW";
  static const String TEACHER_REGISTRATION_VIEW = "TEACHER_REGISTRATION_VIEW";
  static const String WAITING_VIEW = "WAITING_VIEW";
  static const String SELECT_LOCATION_MAP_VIEW = "SELECT_LOCATION_MAP_VIEW";
  static const String SHOW_MARKERS_MAP_VIEW = "SHOW_MARKERS_MAP_VIEW";
  static const String CREATE_POST_VIEW = "CREATE_POST_VIEW";
  static const String REGISTER_NEW_TRIPS = "REGISTER_NEW_TRIPS";
  static const String ADMIN_ADD_NEW_TRIP = "ADMIN_ADD_NEW_TRIP";
  static const String TRIP_DETAIL_VIEW = "TRIP_DETAIL_VIEW";
  static const String ALL_PAYMENTS_VIEW = "ALL_PAYMENTS_VIEW";
  static const String PARENT_HOME_VIEW = "PARENT_HOME_VIEW";
  static const String SEARCH_CONNECTION_VIEW = "SEARCH_CONNECTION_VIEW";
  static const String ACCOUNT_VIEW = "ACCOUNT_VIEW";
  static const String ADMIN_HOME_VIEW = "ADMIN_HOME_VIEW";

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.ADMIN_HOME_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: const AdminHomeView(),
          settings: const RouteSettings(name: Routes.ADMIN_HOME_VIEW),
        );
      case Routes.ACCOUNT_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: AccountView(
            showAppBar: settings.arguments as bool?,
          ),
          settings: const RouteSettings(name: Routes.ACCOUNT_VIEW),
        );
      case Routes.SEARCH_CONNECTION_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: SearchConnectionView(),
          settings: const RouteSettings(name: Routes.SEARCH_CONNECTION_VIEW),
        );
      case Routes.PARENT_HOME_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: ParentHomeView(),
          settings: const RouteSettings(name: Routes.PARENT_HOME_VIEW),
        );
      case Routes.ALL_PAYMENTS_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: AllPaymentsView(
            filterPayments: settings.arguments as String?,
          ),
          settings: const RouteSettings(name: Routes.ALL_PAYMENTS_VIEW),
        );
      case Routes.HOME_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: const HomeView(),
          settings: const RouteSettings(name: Routes.HOME_VIEW),
        );
      case Routes.TRIP_DETAIL_VIEW:
        return MaterialPageRoute(
          builder: (_) => TripDetailView(
            tripId: settings.arguments as String?,
          ),
          settings: const RouteSettings(name: Routes.TRIP_DETAIL_VIEW),
        );
      case Routes.ADMIN_ADD_NEW_TRIP:
        return MaterialPageRoute(
          builder: (_) => AddNewTripView(
            tripEditBean: settings.arguments as TripEditBean?,
          ),
          settings: const RouteSettings(name: Routes.ADMIN_ADD_NEW_TRIP),
        );
      case Routes.REGISTER_NEW_TRIPS:
        return MaterialPageRoute(
          builder: (_) => RegisterTripView(
            tripDetails: settings.arguments as TripDetails?,
          ),
          settings: const RouteSettings(name: Routes.REGISTER_NEW_TRIPS),
        );
      case Routes.CREATE_POST_VIEW:
        return MaterialPageRoute(
          builder: (_) => CreatePostView(
            tripId: settings.arguments as String?,
          ),
          settings: const RouteSettings(name: Routes.CREATE_POST_VIEW),
        );
      case Routes.SHOW_MARKERS_MAP_VIEW:
        return MaterialPageRoute(
          builder: (_) => ShowMarkersMapView(
            isShareLiveLocation: settings.arguments as bool?,
          ),
          settings: const RouteSettings(name: Routes.SHOW_MARKERS_MAP_VIEW),
        );
      case Routes.SPLASH_VIEW:
        return MaterialPageRoute(
          builder: (_) => const SplashView(),
          settings: const RouteSettings(name: Routes.SPLASH_VIEW),
        );
      case Routes.LOGIN_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: const LogInView(),
          settings: const RouteSettings(name: Routes.LOGIN_VIEW),
        );
      case Routes.FORGOT_PASSWORD:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: const ForgotPasswordView(),
          settings: const RouteSettings(name: Routes.FORGOT_PASSWORD),
        );
      case Routes.SIGN_UP:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: SignUpView(),
          settings: const RouteSettings(name: Routes.SIGN_UP),
        );
      case Routes.MAIN_BANNER_PIN_POST:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: const MainBannerPostView(),
          settings: const RouteSettings(name: Routes.SIGN_UP),
        );
      case Routes.ALL_GROUP_MEMBERS_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: AllGroupMembersView(
            tripDetailsWithUser: settings.arguments as EnrichedTripDetails?,
          ),
          settings: const RouteSettings(name: Routes.ALL_GROUP_MEMBERS_VIEW),
        );
      case Routes.BOTTOM_NAV_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: const BottomNavBarView(),
          settings: const RouteSettings(name: Routes.BOTTOM_NAV_VIEW),
        );
      case Routes.PIN_POST:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: PinPostView(
            tripDetails: settings.arguments as TripDetails?,
          ),
          settings: const RouteSettings(name: Routes.PIN_POST),
        );
      case Routes.ACCOUNT_REGISTRATION_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: AccountRegistrationView(
            uid: settings.arguments as String?,
          ),
          settings: const RouteSettings(name: Routes.ACCOUNT_REGISTRATION_VIEW),
        );
      case Routes.TEACHER_REGISTRATION_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: TeacherRegistrationView(
            uid: settings.arguments as String?,
          ),
          settings: const RouteSettings(name: Routes.TEACHER_REGISTRATION_VIEW),
        );
      case Routes.WAITING_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: WaitingView(
            userBean: settings.arguments as UserBean,
          ),
          settings: const RouteSettings(name: Routes.ACCOUNT_REGISTRATION_VIEW),
        );
      case Routes.SELECT_LOCATION_MAP_VIEW:
        return PageTransition(
          type: PageTransitionType.fade,
          duration: const Duration(milliseconds: 400),
          child: const SelectMapLocationView(),
          settings: const RouteSettings(name: Routes.SELECT_LOCATION_MAP_VIEW),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => const Scaffold(
            body: Center(
              child: Text("Invalid Route"),
            ),
          ),
        );
    }
  }
}
