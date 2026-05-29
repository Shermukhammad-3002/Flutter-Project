import 'dart:convert';
import 'package:http/http.dart' as http;

class ExchangeService {
  static const String baseUrl =
      "https://api.exchangerate-api.com/v4/latest/USD";

  static Future<Map<String, double>> fetchRates() async {
    final response = await http.get(Uri.parse(baseUrl));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final rates = data['rates'] as Map<String, dynamic>;

      return rates.map((key, value) =>
          MapEntry(key, (value as num).toDouble()));
    } else {
      throw Exception("Failed to load exchange rates");
    }
  }
}