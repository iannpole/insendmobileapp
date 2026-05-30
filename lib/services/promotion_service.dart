import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/promotion.dart';
import '../core/constants.dart';

class PromotionService {
  Future<List<Promotion>> getPromotions() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/promos'),
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['data'] != null) {
          final List promos = data['data'];
          return promos.map((p) => Promotion.fromJson(p)).toList();
        }
      }
      return _fallbackPromos();
    } catch (e) {
      return _fallbackPromos();
    }
  }

  List<Promotion> _fallbackPromos() {
    return [
      Promotion(
        id: '1',
        code: 'WELCOME50',
        name: 'Diskon Pengguna Baru',
        description: 'Untuk sayuran segar hari ini',
        type: 'percentage',
        value: 50,
        displayValue: '50%',
      ),
      Promotion(
        id: '2',
        code: 'FREESHIP',
        name: 'Gratis Ongkir',
        description: 'Belanja minimal Rp 50.000',
        type: 'free_shipping',
        value: 0,
        displayValue: 'Gratis',
      ),
      Promotion(
        id: '3',
        code: 'WEEKEND10',
        name: 'Weekend Ceria',
        description: 'Diskon 10% untuk buah-buahan',
        type: 'percentage',
        value: 10,
        displayValue: '10%',
      ),
    ];
  }
}
