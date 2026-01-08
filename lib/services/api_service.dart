import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  String? _baseUrl;

  // Ideally this would be dynamic, but TOR says "Salin URL Raw tersebut. URL inilah yang akan di-hardcode di Flutter"
  // However, Milestone 3 says "Aplikasi menembak URL Raw Gist". 
  // So we allow user to input the Gist Raw URL or fallback to a default one.
  
  Future<bool> fetchConfig(String gistRawUrl) async {
    try {
      final response = await http.get(Uri.parse(gistRawUrl));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        _baseUrl = data['base_url'];
        // Remove trailing slash if exists
        if (_baseUrl!.endsWith('/')) {
            _baseUrl = _baseUrl!.substring(0, _baseUrl!.length - 1);
        }
        return true;
      }
      return false;
    } catch (e) {
      print("Error fetching config: $e");
      return false;
    }
  }

  Future<Map<String, dynamic>> submitAhpData(Map<String, dynamic> jsonData) async {
    if (_baseUrl == null) throw Exception("Base URL not set. Config fetch failed?");
    
    final url = Uri.parse('$_baseUrl/calculate');
    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(jsonData),
      );
      
      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        throw Exception("Server Error: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network Error: $e");
    }
  }
}
