import 'dart:convert';
import 'dart:developer';
import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;
import 'package:tourmate/utils/common_data.dart';

class PushNotificationService {
  static Future<String> getAccessToken() async {
    final serviceAccountJson = {
      "type": "service_account",
      "project_id": "tourmate-103a0",
      "private_key_id": "e0ca9f291602e8e5877cfba135b00b2345e1dcba",
      "private_key":
          "-----BEGIN PRIVATE KEY-----\nMIIEvQIBADANBgkqhkiG9w0BAQEFAASCBKcwggSjAgEAAoIBAQDONtaf5QzAvK8m\nJ4Pf3QVy0+dqnYcKhXae/YAhCdCNlmYe7DUXZZBV6vteF7UDDp/2eV1q3nXiQfFY\nuwUuFQXVMUb14hlYAS5zUW6wp32CIGpGdo9lap44M+aN54/Uq8OKNPVb/xO7fsiK\nOvV8AVrPgibS8hsyuvttknlPYn4HOoY/b79078UN6Um3WmMh7A+qjoXoNNvbaqTE\nJYLzZM7Esip7P9Fau5zAOPv+ygtuQYSQtlt8d/WZ9QEh0ESF8l9iFjw7DxmyHpDc\ndvS0Tmi5HzU1GtMZaW53k/aSpf/czu6yi0hm1xLofktm000Q1VDQ3b6aQfnT7fZS\nb85D5GrfAgMBAAECggEAUXXmSNmxtP2Ubw0TEj78ZQUCmOJLs0NPvbTEhcibwyLT\niomi23A6mUYvMFdLIT8Iv9PnrEze4pdMINIYVMDnQfWqY32Cp3ooAFP91vkDIoFt\nmhJByT1Z7TfLbuk3rzp/DzymZEYaZGnMDJcH3ImoduqiLZiIV/z3T6yaEVsGEBI/\n2rnQyucPpaiGoerWLZHYPAMVQrc2yTM8kgOc/QkruNLQbuMPJtUtl3WCo3jsvwVn\nLSyHyma/zIqx6aDAMk2JEuwJvyu+r+UcYzx7/TbTc7uap7KOE/USZi5jdyclkRK/\nxTe1i4js+LqzjI8h1Q4UCy6iz7V4IjRG4Q+EDjRncQKBgQDrfToBlfu50N8lzB8+\nvqur4qoKUC5/td58FA963rDlCXdJRNQaKlA6iCW2STzph8kobMC61oRwKn7l8MUk\nqRo/6F7eCd10w+R6Zb8MdqSO1VcKZ850xPJ7qHh6IG0zjBTmkRbjb8YkwHMrxy2i\ns+x7vGrfDZvS0+j0yWstmbGohwKBgQDgLNv4TdfJkpKCCDB9zeCpkwk5q4ovzZmh\nEP2CJXjNgAhtPqck8PPg5wyJkDeWApJJB8pYs340IV42H9I9CGe31z/PmY0IsqlP\nMJxx6ORu4dfduBh3dgtHxvsxtuP6e2HKHHTP4riaNSOOEHJpAkOB+ba3qARrc1p6\n8Ph5QKe46QKBgCwV1H8pgeemd7AOx6aqcV8LXwPxQNM9y/n0k3VQLVOjcwZvcTm4\nxC5BALZgfZvGhN0hhu8za7XH7tvDOFUFp1lheikdNa0/Yw2a8Ko3p9TpkZLsHhV0\nLWUDBBLw8SCeT+deMCfB7BlDQgxnDF8SSepcOrGpTYupikoRTxRJWp4PAoGBAJMB\nt+qYGZcNMFhnSG1nchmh253e+QqqGEIAY05Shmq0uFHzkSZvgG6O9bDMSzdrTkTn\n//C1HGDRNPfnXDY76dAsLqNT/aGjj9XneeBVKl/waF/0ls7YMUOLoDSUy+H5wUIJ\n8SxWcFpn2H4UGQL1whFdEU5UtzlDdyVCGp9hH9vpAoGAKZIxwq/OPU5oXUTew28o\nYbNyTRMyUWJL7fyQ4bRHbOc+Sj8jRDjoYrTq/2RkmNU7fLQ1ztO6zvwfLr4Uy2rk\nPZPmfJpKZEjH1cPWiciMR3PVDaUAR7p+/pypGdR3Fbd6fNcoubYcvOGsiqveI14K\nNzt3CO31jdaKadoMe5vftZA=\n-----END PRIVATE KEY-----\n",
      "client_email": "tourmate-push@tourmate-103a0.iam.gserviceaccount.com",
      "client_id": "114394134783652453801",
      "auth_uri": "https://accounts.google.com/o/oauth2/auth",
      "token_uri": "https://oauth2.googleapis.com/token",
      "auth_provider_x509_cert_url":
          "https://www.googleapis.com/oauth2/v1/certs",
      "client_x509_cert_url":
          "https://www.googleapis.com/robot/v1/metadata/x509/tourmate-push%40tourmate-103a0.iam.gserviceaccount.com",
      "universe_domain": "googleapis.com"
    };

    List<String> scopes = [
      "https://www.googleapis.com/auth/userinfo.email",
      "https://www.googleapis.com/auth/firebase.database",
      "https://www.googleapis.com/auth/firebase.messaging"
    ];

    final client = await clientViaServiceAccount(
        ServiceAccountCredentials.fromJson(serviceAccountJson), scopes);
    final accessServerKey = client.credentials.accessToken.data;
    return accessServerKey;
  }

  static pushNotificationToToken(
      {String? userToken, String? title, String? body}) async {
    final String serverKey = await getAccessToken();
    log("serverKey TOKEN : $serverKey");
    String endPointFirebaseMessaging = AppCommonData.FCM_END_POINT;

    final Map<String, dynamic> message = {
      "message": {
        "token": userToken,
        "notification": {"title": title, "body": body}
      },
    };

    final url = Uri.parse(endPointFirebaseMessaging);

    final response = await http.post(url,
        headers: {"Authorization": "Bearer ${serverKey}"},
        body: jsonEncode(message));

    if (response.statusCode == 200) {
      log("Notification send");
    } else {
      log("Notification failed");
    }
  }

  static pushNotificationToTopic(
      {String? topic, String? title, String? body}) async {
    final String serverKey = await getAccessToken();
    log("serverKey TOKEN : $serverKey");
    String endPointFirebaseMessaging = AppCommonData.FCM_END_POINT;

    final Map<String, dynamic> message = {
      "message": {
        "topic": topic,
        "notification": {"title": title, "body": body}
      },
    };

    final url = Uri.parse(endPointFirebaseMessaging);

    final response = await http.post(url,
        headers: {"Authorization": "Bearer ${serverKey}"},
        body: jsonEncode(message));

    if (response.statusCode == 200) {
      log("Topic Notification send");
    } else {
      log("Topic Notification failed");
    }
  }
}
