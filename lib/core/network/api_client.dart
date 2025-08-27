import 'dart:convert';

import 'exceptions.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  final http.Client client;
  ApiClient(this.client);

  Future<Map<String, dynamic>> get(String endpoint) async {
    final response = await client.get(Uri.parse(endpoint));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw ApiException("Failed to fetch data: ${response.statusCode}");
    }
  }
}
