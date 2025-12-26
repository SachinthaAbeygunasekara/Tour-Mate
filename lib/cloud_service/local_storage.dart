import 'dart:convert';
import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/all_student_data.dart';

const String _PUSH_TOKEN = 'push_token';
const String _CHILD_ID = 'child_id';
const String _USER_DATA = 'user_data';

class LocalDataSource {
  Future<bool?> hasPushToken() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.containsKey(_PUSH_TOKEN);
  }

  Future<void> setPushToken(String token) async {
    log('[App Store] Storing push token => $token');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_PUSH_TOKEN, token);
  }

  Future<String?> getPushToken() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.getString(_PUSH_TOKEN);
  }

  Future<void> clearPushToken() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.remove(_PUSH_TOKEN);
  }

  Future<bool?> hasChildId() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.containsKey(_CHILD_ID);
  }

  Future<void> setChildId(String token) async {
    log('[App Store] Storing Child Id  => $token');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_CHILD_ID, token);
  }

  Future<String?> getChildId() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.getString(_CHILD_ID);
  }

  Future<bool?> hasUserData() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.containsKey(_USER_DATA);
  }

  Future<void> setUserData(AllStudentData userData) async {
    log('[App Store] Storing userData => $userData');
    final prefs = await SharedPreferences.getInstance();
    final userDataJson = jsonEncode(userData.toJsonAppShared());
    await prefs.setString(_USER_DATA, userDataJson);
  }

  Future<AllStudentData?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userDataJson = prefs.getString(_USER_DATA);
    if (userDataJson != null) {
      try {
        final data = AllStudentData.fromJsonAppShared(jsonDecode(userDataJson));
        return data;
      } catch (e) {
        print('Error decoding student data: $e');
        return null;
      }
    } else {
      return null;
    }
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    prefs.clear();
  }
}
