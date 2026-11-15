import 'dart:convert';
import 'package:http/http.dart' as http;

class BrasilApiService {
  static const String baseUrl = 'https://parallelum.com.br/fipe/api/v1';

  Future<List<Map<String, dynamic>>> getMarcas(String tipo) async {
    final response = await http.get(Uri.parse('$baseUrl/$tipo/marcas'));
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body) as List<dynamic>;
      
      return data.map((item) {
        final mapItem = item as Map<String, dynamic>;
        return {
          'codigo': mapItem['codigo'].toString(),
          'nome': mapItem['nome'].toString(),
        };
      }).toList();
    } else {
      throw Exception('Falha ao carregar as marcas. Verifique sua conexão.');
    }
  }

  Future<List<Map<String, dynamic>>> getModelos(
    String tipo,
    String codigoMarca,
  ) async {
    final response = await http.get(Uri.parse('$baseUrl/$tipo/marcas/$codigoMarca/modelos'));
    
    if (response.statusCode == 200) {
      final decodedResponse = json.decode(response.body) as Map<String, dynamic>;
      final modelos = decodedResponse['modelos'] as List<dynamic>;
      
      return modelos.map((item) {
        final mapItem = item as Map<String, dynamic>;
        return {
          'codigo': mapItem['codigo'].toString(),
          'nome': mapItem['nome'].toString(),
        };
      }).toList();
    } else {
      throw Exception('Falha ao carregar os modelos.');
    }
  }
}