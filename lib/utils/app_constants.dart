import '../models/Trip/trip_detail_data.dart';
import '../models/all_student_data.dart';
import 'app_images.dart';
import 'common_data.dart';

const String PNG_IMAGE_PATH = 'images/pngs/';
const String SVG_IMAGE_PATH = 'images/svgs/';
const String ANIMATION_PATH = 'images/lottie/';

const String SVG_TYPE = '.svg';
const String PNG_TYPE = '.png';
const String PDF_TYPE = '.pdf';
const String JPG_TYPE = '.jpg';
const String JSON_TYPE = '.json';

class AppConstants {
  static String authType = "";
  static String appVersion = "";
  static String poppins = "Poppins";
  static String publicSans = "PublicSans";
  static const int APP_SESSION_TIMEOUT = 60 * 60;
  static bool IS_USER_LOGGED = false;
  static final String fontFamily = 'Lato';
  static final String appName = 'Tour Mate';
  static String mobileDeviceOsVersion = "default";
  static double screenWidth = 0.0;
  static double screenHeigth = 0.0;

  static IconDropDownOption? userRoleDroDownValue;
  static int? selectedUserRoleIndex;
  static List<PlaceDetails> selectedPlacesList = [];
  static PlaceDetails? startLocation;

}
