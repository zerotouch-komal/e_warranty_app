import 'dart:convert';
import 'package:e_warranty/constants/config.dart';
import 'package:e_warranty/models/dashboard_model.dart';
import 'package:e_warranty/utils/shared_preferences.dart';
import 'package:http/http.dart' as http;

class DashboardService {
  Future<DashboardStats> fetchDashboardStats() async {
    final token = SharedPreferenceHelper.instance.getString('auth_token');

    if (token == null || token.isEmpty) {
      throw Exception('No auth token found in SharedPreferences');
    }

    final url = Uri.parse('${baseUrl}api/dashboard/stats');
    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: json.encode({}),
    );

    if (response.statusCode == 200) {
      try {
        final jsonBody = json.decode(response.body);
        return DashboardStats.fromJson(jsonBody);
      } catch (e) {
        throw Exception('Failed to parse dashboard stats');
      }
    } else {
      throw Exception('Failed to load dashboard stats: ${response.statusCode}');
    }
  }
}
