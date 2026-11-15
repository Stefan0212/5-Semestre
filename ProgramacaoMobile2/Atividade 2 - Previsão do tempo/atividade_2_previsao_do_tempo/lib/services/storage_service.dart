import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/cidade.dart';
import '../models/previsao_cidade.dart';

class StorageService {
  static const String _keyCidadeSelecionada = 'cptec_cidade_selecionada_v1';
  static const String _keyUltimaPrevisao = 'cptec_ultima_previsao_v1';
  static const String _keyHistoricoCidades = 'cptec_historico_cidades_v1';
  static const String _prefixCachePrevisao = 'cptec_cache_previsao_cidade_';

  Future<void> salvarCidadeSelecionada(Cidade cidade) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyCidadeSelecionada, jsonEncode(cidade.toJson()));
    await _adicionarAoHistorico(prefs, cidade);
  }

  Future<Cidade?> carregarCidadeSelecionada() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyCidadeSelecionada);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final cidade = Cidade.fromJson(map);
      return cidade.id > 0 ? cidade : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> salvarPrevisao(PrevisaoCidade previsao) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(previsao.toJson());
    await prefs.setString(_keyUltimaPrevisao, encoded);
    await prefs.setString(
      '$_prefixCachePrevisao${previsao.codigoCidade}',
      encoded,
    );
  }

  Future<PrevisaoCidade?> carregarUltimaPrevisao() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUltimaPrevisao);
    return _decodificarPrevisao(raw);
  }

  Future<PrevisaoCidade?> carregarPrevisaoPorCidade(int codigoCidade) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('$_prefixCachePrevisao$codigoCidade');
    return _decodificarPrevisao(raw);
  }

  Future<List<Cidade>> carregarHistoricoCidades() async {
    final prefs = await SharedPreferences.getInstance();
    final listaRaw = prefs.getStringList(_keyHistoricoCidades) ?? [];
    final resultado = <Cidade>[];
    for (final item in listaRaw) {
      try {
        final map = jsonDecode(item) as Map<String, dynamic>;
        final cidade = Cidade.fromJson(map);
        if (cidade.id > 0 && cidade.nome.isNotEmpty) {
          resultado.add(cidade);
        }
      } catch (_) {}
    }
    return resultado;
  }

  Future<void> removerDoHistorico(int codigoCidade) async {
    final prefs = await SharedPreferences.getInstance();
    final atual = await carregarHistoricoCidades();
    atual.removeWhere((c) => c.id == codigoCidade);
    await prefs.setStringList(
      _keyHistoricoCidades,
      atual.map((c) => jsonEncode(c.toJson())).toList(),
    );
  }

  Future<void> _adicionarAoHistorico(
    SharedPreferences prefs,
    Cidade cidade,
  ) async {
    final atual = await carregarHistoricoCidades();
    atual.removeWhere((c) => c.id == cidade.id);
    atual.insert(0, cidade);
    final limitado = atual.take(8).toList();
    await prefs.setStringList(
      _keyHistoricoCidades,
      limitado.map((c) => jsonEncode(c.toJson())).toList(),
    );
  }

  PrevisaoCidade? _decodificarPrevisao(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return PrevisaoCidade.fromJson(map);
    } catch (_) {
      return null;
    }
  }
}

