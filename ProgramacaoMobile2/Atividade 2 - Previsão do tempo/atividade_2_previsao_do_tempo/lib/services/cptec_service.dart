import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:xml/xml.dart';

import '../models/cidade.dart';
import '../models/previsao_cidade.dart';
import '../models/previsao_dia.dart';

enum TipoErroCptec {
  conexao,
  servicoIndisponivel,
  respostaInvalida,
  previsaoIndisponivel,
}

class CptecException implements Exception {
  final String mensagem;
  final TipoErroCptec tipo;
  final Object? erroOriginal;

  const CptecException(
    this.mensagem, {
    required this.tipo,
    this.erroOriginal,
  });

  @override
  String toString() => mensagem;
}

class CptecService {
  static const String _baseHost = 'servicos.cptec.inpe.br';
  static const Duration _timeout = Duration(seconds: 15);

  final http.Client _client;

  CptecService({http.Client? client}) : _client = client ?? http.Client();

  /// Remove acentos e caracteres especiais mantendo letras, números e espaços,
  /// conforme exigido pela documentação do CPTEC/INPE para o parâmetro `city`.
  static String removerAcentos(String texto) {
    const comAcento = 'ÀÁÂÃÄÅàáâãäåÒÓÔÕÕÖØòóôõöøÈÉÊËèéêëðÇçÐÌÍÎÏìíîïÙÚÛÜùúûüÑñŠšŸÿýŽž';
    const semAcento = 'AAAAAAaaaaaaOOOOOOOooooooEEEEeeeeeCcDIIIIiiiiUUUUuuuuNnSsYyyZz';

    var resultado = texto.trim();
    for (var i = 0; i < comAcento.length; i++) {
      resultado = resultado.replaceAll(comAcento[i], semAcento[i]);
    }
    // Normaliza múltiplos espaços em um único espaço
    resultado = resultado.replaceAll(RegExp(r'\s+'), ' ');
    return resultado;
  }

  /// Decodifica os bytes da resposta tratando ISO-8859-1 (padrão do CPTEC) e UTF-8.
  static String decodificarBytesXml(List<int> bytes) {
    if (bytes.isEmpty) return '';
    final cabecalhoAscii = ascii.decode(
      bytes.take(120).toList(),
      allowInvalid: true,
    ).toLowerCase();

    if (cabecalhoAscii.contains('iso-8859-1') ||
        cabecalhoAscii.contains('latin1')) {
      return latin1.decode(bytes, allowInvalid: true);
    }

    try {
      return utf8.decode(bytes);
    } on FormatException {
      return latin1.decode(bytes, allowInvalid: true);
    }
  }

  /// Consulta localidades no serviço do CPTEC/INPE utilizando o parâmetro `city`.
  Future<List<Cidade>> buscarCidades(String nomeCidade) async {
    final termoNormalizado = removerAcentos(nomeCidade).toLowerCase();
    if (termoNormalizado.isEmpty) {
      return [];
    }

    final uri = Uri(
      scheme: 'https',
      host: _baseHost,
      path: '/XML/listaCidades',
      queryParameters: {'city': termoNormalizado},
    );

    final xmlString = await _executarRequisicao(uri);
    return parseListaCidadesXml(xmlString);
  }

  /// Consulta a previsão do tempo para 4 dias pelo código identificador da cidade.
  Future<PrevisaoCidade> consultarPrevisao4Dias(
    int codigoCidade, {
    String? nomeFallback,
    String? ufFallback,
  }) async {
    final uri = Uri(
      scheme: 'https',
      host: _baseHost,
      path: '/XML/cidade/$codigoCidade/previsao.xml',
    );

    final xmlString = await _executarRequisicao(uri);
    final previsao = parsePrevisaoXml(
      xmlString,
      codigoCidade: codigoCidade,
      nomeFallback: nomeFallback,
      ufFallback: ufFallback,
    );

    if (!previsao.possuiPrevisaoValida) {
      throw const CptecException(
        'Não há dados de previsão disponíveis para esta localidade no momento.',
        tipo: TipoErroCptec.previsaoIndisponivel,
      );
    }

    return previsao;
  }

  Future<String> _executarRequisicao(Uri uri) async {
    http.Response response;
    try {
      response = await _client.get(uri).timeout(_timeout);
    } on TimeoutException catch (e) {
      throw CptecException(
        'O servidor do CPTEC/INPE demorou muito para responder. Verifique sua conexão e tente novamente.',
        tipo: TipoErroCptec.conexao,
        erroOriginal: e,
      );
    } catch (e) {
      if (kIsWeb) {
        throw CptecException(
          'No navegador Web, o Chrome bloqueia a requisição direta ao CPTEC/INPE devido à política de CORS (o servidor do CPTEC não envia cabeçalhos de permissão para navegadores).\n\n'
          'Para testar na Web, execute no terminal:\nflutter run -d chrome --web-browser-flag "--disable-web-security"\n\n'
          'Ou execute diretamente no emulador/dispositivo Android (onde não há restrição de CORS):\nflutter run -d android',
          tipo: TipoErroCptec.conexao,
          erroOriginal: e,
        );
      }
      throw CptecException(
        'Não foi possível conectar ao serviço do CPTEC/INPE. Verifique sua conexão com a internet.',
        tipo: TipoErroCptec.conexao,
        erroOriginal: e,
      );
    }

    if (response.statusCode != 200) {
      throw CptecException(
        'O serviço do CPTEC/INPE está temporariamente indisponível (HTTP ${response.statusCode}).',
        tipo: TipoErroCptec.servicoIndisponivel,
      );
    }

    final conteudo = decodificarBytesXml(response.bodyBytes).trim();
    if (conteudo.isEmpty) {
      throw const CptecException(
        'O servidor retornou uma resposta vazia.',
        tipo: TipoErroCptec.respostaInvalida,
      );
    }

    return conteudo;
  }

  /// Faz o parse seguro do XML de `<cidades>` retornado pelo CPTEC/INPE.
  static List<Cidade> parseListaCidadesXml(String xmlContent) {
    XmlDocument document;
    try {
      document = XmlDocument.parse(xmlContent);
    } catch (e) {
      throw CptecException(
        'A resposta recebida do servidor não é um XML válido.',
        tipo: TipoErroCptec.respostaInvalida,
        erroOriginal: e,
      );
    }

    final root = document.rootElement;
    if (root.name.local.toLowerCase() != 'cidades') {
      throw const CptecException(
        'Formato de resposta inesperado ao consultar cidades.',
        tipo: TipoErroCptec.respostaInvalida,
      );
    }

    final cidades = <Cidade>[];
    for (final elemento in root.findElements('cidade')) {
      final idStr = _obterTextoElemento(elemento, 'id');
      final nome = _obterTextoElemento(elemento, 'nome');
      final uf = _obterTextoElemento(elemento, 'uf');

      final id = int.tryParse(idStr ?? '');
      if (id != null && id > 0 && nome != null && nome.isNotEmpty) {
        cidades.add(
          Cidade(
            id: id,
            nome: nome,
            uf: uf ?? '',
          ),
        );
      }
    }

    return cidades;
  }

  /// Faz o parse seguro do XML de `<cidade>` (previsão de 4 dias) retornado pelo CPTEC/INPE.
  static PrevisaoCidade parsePrevisaoXml(
    String xmlContent, {
    required int codigoCidade,
    String? nomeFallback,
    String? ufFallback,
  }) {
    XmlDocument document;
    try {
      document = XmlDocument.parse(xmlContent);
    } catch (e) {
      throw CptecException(
        'A resposta de previsão recebida do serviço não é um XML válido.',
        tipo: TipoErroCptec.respostaInvalida,
        erroOriginal: e,
      );
    }

    final root = document.rootElement;
    if (root.name.local.toLowerCase() != 'cidade') {
      throw const CptecException(
        'Formato XML inesperado ao consultar previsão do tempo.',
        tipo: TipoErroCptec.respostaInvalida,
      );
    }

    final nomeXml = _obterTextoElemento(root, 'nome');
    final ufXml = _obterTextoElemento(root, 'uf');
    final atualizacaoXml = _obterTextoElemento(root, 'atualizacao') ?? '';

    final nomeFinal = (nomeXml != null &&
            nomeXml.isNotEmpty &&
            nomeXml.toLowerCase() != 'null')
        ? nomeXml
        : (nomeFallback ?? 'Localidade #$codigoCidade');

    final ufFinal =
        (ufXml != null && ufXml.isNotEmpty && ufXml.toLowerCase() != 'null')
            ? ufXml
            : (ufFallback ?? '');

    final listaPrevisoes = <PrevisaoDia>[];
    for (final prevNode in root.findElements('previsao')) {
      final dia = _obterTextoElemento(prevNode, 'dia');
      final tempo = _obterTextoElemento(prevNode, 'tempo');
      final maxima = _obterTextoElemento(prevNode, 'maxima');
      final minima = _obterTextoElemento(prevNode, 'minima');
      final iuv = _obterTextoElemento(prevNode, 'iuv');

      listaPrevisoes.add(
        PrevisaoDia.fromStrings(
          dia: dia,
          tempo: tempo,
          minimaStr: minima,
          maximaStr: maxima,
          iuvStr: iuv,
        ),
      );
    }

    return PrevisaoCidade(
      codigoCidade: codigoCidade,
      nome: nomeFinal,
      uf: ufFinal,
      atualizacaoBruta: atualizacaoXml,
      dataAtualizacao: PrevisaoCidade.fromJson({
        'codigoCidade': codigoCidade,
        'nome': nomeFinal,
        'uf': ufFinal,
        'atualizacaoBruta': atualizacaoXml,
        'previsoes': const [],
      }).dataAtualizacao,
      previsoes: listaPrevisoes,
    );
  }

  static String? _obterTextoElemento(XmlElement pai, String nomeTag) {
    final elementos = pai.findElements(nomeTag);
    if (elementos.isEmpty) return null;
    final texto = elementos.first.innerText.trim();
    return texto.isEmpty ? null : texto;
  }
}

