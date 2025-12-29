import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:tourmate/models/user_data.dart';

import '../screens/trip_views/trip_detail_view.dart';
import 'enums.dart';

class AppCommonData {
  static final userRoleList = [
    IconDropDownOption(
      id: UserRoleType.STUDENT.name,
      title: "Student",
      iconData: FontAwesomeIcons.graduationCap,
    ),
    IconDropDownOption(
      id: UserRoleType.PARENT.name,
      title: "Parent",
      iconData: Icons.family_restroom,
    ),
    IconDropDownOption(
      id: UserRoleType.TEACHER.name,
      title: "Teacher",
      iconData: FontAwesomeIcons.personChalkboard,
    ),
  ];

  static String MAP_API_KEY = "AIzaSyBfsZJMWO_vadJ-ZaXwM16MRvBE_7faAgo";
  static String FCM_END_POINT = 'https://fcm.googleapis.com/v1/projects/tourmate-103a0/messages:send';
  static String SEARCH_ENGINE_ID = "b7520bd415904480f";
  static String default_img_url =
      "https://firebasestorage.googleapis.com/v0/b/tourmate-103a0.firebasestorage.app/o/default_img%2Fdefault.png?alt=media&token=29213fe9-d657-41df-bd1b-40e1e87b908d";

  static Map<String, List<String>> termsAndConditions = {
    'Payment': [
      'Full payment is due by 7 days.',
      'Late payments may result in additional fees or cancellation.'
    ],
    'Cancellation Policy': [
      'Cancellations made before 2 days will result in a 50% refund.',
      'Cancellations made after 1 day will not be refunded.'
    ],
    'Behavior': [
      'Participants are expected to behave in a respectful and responsible manner.',
      'Disruptive behavior may result in expulsion from the trip.'
    ],
    'Health and Safety': [
      'Participants are responsible for their own health and safety.',
      'The organizers are not responsible for any accidents or injuries.',
      'Participants must follow all safety guidelines and instructions.'
    ],
    'Emergency Procedures': [
      'In case of an emergency, the organizers will follow the established emergency procedures.',
      'Participants must provide accurate emergency contact information.'
    ],
    'Photography and Video': [
      'The organizers may take photos and videos of the trip.',
      'These photos and videos may be used for promotional purposes.'
    ],
    'Force Majeure': [
      'The organizers are not liable for any delays, cancellations, or changes due to unforeseen circumstances, such as natural disasters or political unrest.'
    ],
    'Indemnification': [
      'Participants agree to indemnify and hold harmless the organizers, their employees, and agents from any claims, damages, or liabilities arising from their participation in the trip.'
    ]
  };

  static String androidChannel ="tourMate_channel";
  static String publishableKey ="pk_test_51QZoQYIrVLKMOnfao5LTDCiFYDR0JBlNqA9P19C3fc5iGPpOD3vOsu3vNDRRkR6CkxEyIeDXjVWgeWvmP9xEvW8900MYQhPsT2";
  static String stripeSecretKey ="sk_test_51QZoQYIrVLKMOnfaOdR8UJp7WuMcz3YYBiJRbWhLNX7RkJTfkHdURRsqduZ5PKphKZb6iHulJjjK6KhnAcY0qCpU00ymK3tdEY";
  // WeatherAPI key (developer provided)
  static String WEATHER_API_KEY = 'b6b450ca84f34886b3580606252512';
  static List<GetTripStatus> tripStatusList = [
    GetTripStatus("1", Colors.green, "Start Trip"),
    GetTripStatus("2", Colors.green, "End Trip"),
  ];
}

class IconDropDownOption {
  final String id;
  final String title;
  final IconData iconData;

  IconDropDownOption({
    required this.id,
    required this.title,
    required this.iconData,
  });
}

class ImageDropDownOption {
  final String? id;
  final String? token;
  final String? title;
  final String? imageUrl;

  ImageDropDownOption({
    required this.id,
    required this.token,
    required this.title,
    required this.imageUrl,
  });
}
