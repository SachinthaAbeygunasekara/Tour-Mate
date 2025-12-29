import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'package:provider/provider.dart';
import 'package:tourmate/services/Admin/dashboard_services.dart';
import 'package:tourmate/services/Post/post_service.dart';
import 'package:tourmate/services/Teacher/teachers_services.dart';
import 'package:tourmate/services/Trip/trip_data_service.dart';
import 'package:tourmate/services/get_student_data_service.dart';
import 'package:tourmate/services/user_auth_service.dart';
import 'package:tourmate/utils/common_data.dart';
import 'cloud_service/notification_service.dart';
import 'services/user_register_service.dart';
import 'utils/app_colors.dart';
import 'utils/app_constants.dart';
import 'utils/navigation_route.dart';
import 'package:tourmate/services/weather/weather_service.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  _stripeInit();
  try {
    await NotificationService.instance.initialize();
  } catch (e) {
    log('Firebase : ${e.toString()}');
  }
  SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent));
  SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);

  runApp(const TourMateApp());
}

Future<void> _stripeInit() async {
  Stripe.publishableKey = AppCommonData.publishableKey;
  await Stripe.instance.applySettings();
}

class TourMateApp extends StatefulWidget {
  const TourMateApp({super.key});

  @override
  State<TourMateApp> createState() => _TourMateAppState();
}

class _TourMateAppState extends State<TourMateApp> {
  ThemeMode currentThemeMode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
  }

  ThemeData lightTheme = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF161C24),
      primary: const Color(0xFF161C24),
      brightness: Brightness.light,
      shadow: Colors.black,
      secondary: const Color(0xFFFFFFFF),
    ),
    textTheme: GoogleFonts.poppinsTextTheme(),
    scaffoldBackgroundColor: AppColors.scaffoldBackground,
    useMaterial3: true,
  );

  @override
  Widget build(BuildContext context) {
    return Sizer(builder: (BuildContext context, p1, p2) {
      return MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => UserAuth(),
          ),
          ChangeNotifierProvider(
            create: (_) => UserRegisterService(),
          ),
          ChangeNotifierProvider(
            create: (_) => GetStudentDataService(),
          ),
          ChangeNotifierProvider(
            create: (_) => TeachersService(),
          ),
          ChangeNotifierProvider(
            create: (_) => TripDataService(),
          ),
          ChangeNotifierProvider(
            create: (_) => WeatherService(),
          ),
          ChangeNotifierProvider(
            create: (_) => PostService(),
          ),
          ChangeNotifierProvider(
            create: (_) => DashboardService(),
          ),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          title: AppConstants.appName,
          onGenerateRoute: Routes.generateRoute,
          theme: lightTheme,
          initialRoute: Routes.SPLASH_VIEW,
          themeMode: currentThemeMode,
        ),
      );
    });
  }
}
