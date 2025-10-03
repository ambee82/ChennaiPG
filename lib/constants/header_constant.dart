import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HeaderConstant {
  static Future<Map<String, String>> headers() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    print('User Token');
    print(prefs.getString('user_token'));
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer ${prefs.getString('user_token')}'
    };
  }

  static String formatDate(DateTime? date) {
    if (date == null) return '';
    return DateFormat("d MMM yyyy").format(date);
  }
}
