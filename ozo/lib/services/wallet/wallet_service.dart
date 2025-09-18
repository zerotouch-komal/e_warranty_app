import 'dart:convert';
import 'package:e_warranty/constants/config.dart';
import 'package:e_warranty/models/wallet_allocation_model.dart';
import 'package:e_warranty/models/wallet_history_model.dart';
import 'package:e_warranty/utils/shared_preferences.dart';
import 'package:http/http.dart' as http;

class WalletHistoryService {
  Future<WalletHistoryResponse> fetchWalletHistory({
    int page = 1,
    String transactionType = 'ALL',
  }) async {
    final token = SharedPreferenceHelper.instance.getString('auth_token');
    final userId = SharedPreferenceHelper.instance.getString('userId');

    if (token == null || token.isEmpty) {
      throw Exception('No auth token found in SharedPreferences');
    }

    if (userId == null || userId.isEmpty) {
      throw Exception('No userId found in SharedPreferences');
    }

    final url = Uri.parse('${baseUrl}api/wallet/history');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        'userId': userId,
        'page': page,
        'transactionType': transactionType,
      }),
    );

    if (response.statusCode == 200) {
      try {
        final jsonBody = json.decode(response.body);
        return WalletHistoryResponse.fromJson(jsonBody);
      } catch (e) {
        throw Exception('Failed to parse wallet history data');
      }
    } else {
      throw Exception('Failed to load wallet history: ${response.statusCode}');
    }
  }
}

class WalletAllocationService {
  static Future<WalletAllocationResponse?> allocateWallet({
    required String toUserId,
    required int walletAmount,
    bool preview = false,
  }) async {
    final token = SharedPreferenceHelper.instance.getString('auth_token');
    if (token == null) {
      return null;
    }
    
    final url = Uri.parse('${baseUrl}api/wallet/allocate');
    
    final requestBody = {
      'toUserId': toUserId,
      'amount': walletAmount,
      'preview': preview,
    };
    
    try {
      final response = await http.post(
        url,
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(requestBody),
      );
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = response.body;
        if (responseBody.isEmpty) {
          return null;
        }
        
        final data = jsonDecode(responseBody);
        if (data == null) {
          return null;
        }
        
        return WalletAllocationResponse.fromJson(data as Map<String, dynamic>);
      } else {
        try {
          final errorData = jsonDecode(response.body);
          return WalletAllocationResponse(
            success: false,
            message: errorData['message'] ?? 'Server error: ${response.statusCode}',
          );
        } catch (e) {
          return WalletAllocationResponse(
            success: false,
            message: 'Server error: ${response.statusCode}',
          );
        }
      }
    } catch (e) {
      return WalletAllocationResponse(
        success: false,
        message: 'Network error: ${e.toString()}',
      );
    }
  }
}
