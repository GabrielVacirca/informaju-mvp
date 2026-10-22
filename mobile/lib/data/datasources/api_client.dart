import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/service_model.dart';

class ApiClient {
  // 10.0.2.2 para emulador Android local ou localhost para Desktop/Web
  final String baseUrl;

  ApiClient({this.baseUrl = 'http://10.0.2.2:8080/api/v1'});

  Future<bool> checkHealth() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/health')).timeout(
        const Duration(seconds: 3),
      );
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  Future<List<ServicoItem>> getServicos() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/servicos'));
      if (response.statusCode == 200) {
        final Map<String, dynamic> body = jsonDecode(response.body);
        final List<dynamic> items = body['data']?['items'] ?? [];
        return items.map((item) => ServicoItem.fromJson(item)).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }
}
