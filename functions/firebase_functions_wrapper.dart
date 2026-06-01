import 'package:http/http.dart' as http;
import 'dart:convert';

class FirebaseFunctionsService {
  static const String functionUrl = 'https://us-central1-your-project.cloudfunctions.net/';
  
  static Future<dynamic> callFunction(String name, {Map<String, dynamic>? data}) async {
    final response = await http.post(
      Uri.parse('$functionUrl$name'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(data ?? {}),
    );
    
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Failed to call function: ${response.statusCode}');
    }
  }
}