import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:9090/api';

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Map<String, String> _getHeaders({bool includeAuth = true}) {
    final headers = {'Content-Type': 'application/json'};
    return headers;
  }

  static Future<Map<String, dynamic>> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: _getHeaders(includeAuth: false),
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur de connexion: ${response.body}');
    }
  }

  static Future<void> register(String name, String email, String phone, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: _getHeaders(includeAuth: false),
      body: jsonEncode({
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'role': 'client'
      }),
    );

    if (response.statusCode != 201) {
      throw Exception('Erreur d\'inscription: ${response.body}');
    }
  }

  static Future<List<dynamic>> getProducts() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/products'),
      headers: {
        ..._getHeaders(),
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des produits');
    }
  }

  static Future<Map<String, dynamic>> createOrder(Map<String, dynamic> orderData) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: {
        ..._getHeaders(),
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode(orderData),
    );

    if (response.statusCode == 201) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors de la création de la commande');
    }
  }

  static Future<List<dynamic>> getOrders() async {
    final token = await _getToken();
    final response = await http.get(
      Uri.parse('$baseUrl/orders'),
      headers: {
        ..._getHeaders(),
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du chargement des commandes');
    }
  }

  static Future<void> cancelOrder(String orderId) async {
    final token = await _getToken();
    final response = await http.put(
      Uri.parse('$baseUrl/orders/$orderId/cancel'),
      headers: {
        ..._getHeaders(),
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Erreur lors de l\'annulation de la commande');
    }
  }

  static Future<Map<String, dynamic>> processPayment(String orderId, double amount) async {
    final token = await _getToken();
    final response = await http.post(
      Uri.parse('$baseUrl/payments/wave'),
      headers: {
        ..._getHeaders(),
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'orderId': orderId,
        'amount': amount,
        'method': 'wave'
      }),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception('Erreur lors du traitement du paiement');
    }
  }
}