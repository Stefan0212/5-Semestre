import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:atividade_2_previsao_do_tempo/controllers/weather_controller.dart';
import 'package:atividade_2_previsao_do_tempo/main.dart';
import 'package:atividade_2_previsao_do_tempo/services/cptec_service.dart';
import 'package:atividade_2_previsao_do_tempo/utils/condicoes_tempo.dart';

class _FakeHttpClient extends http.BaseClient {
  final Future<http.Response> Function(http.BaseRequest request) handler;

  _FakeHttpClient(this.handler);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await handler(request);
    return http.StreamedResponse(
      Stream.value(response.bodyBytes),
      response.statusCode,
      headers: response.headers,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CptecService & XML Parser', () {
    test('Remove acentos corretamente para o parâmetro city', () {
      expect(CptecService.removerAcentos('São Paulo'), 'Sao Paulo');
      expect(
        CptecService.removerAcentos('  Florianópolis   SC '),
        'Florianopolis SC',
      );
      expect(CptecService.removerAcentos('Maceió'), 'Maceio');
    });

    test('Decodifica XML em ISO-8859-1 preservando acentuação', () {
      const xmlIso =
          "<?xml version='1.0' encoding='ISO-8859-1'?><cidades><cidade><nome>São Paulo</nome><uf>SP</uf><id>244</id></cidade></cidades>";
      final bytes = latin1.encode(xmlIso);
      final decodificado = CptecService.decodificarBytesXml(bytes);
      final cidades = CptecService.parseListaCidadesXml(decodificado);

      expect(cidades.length, 1);
      expect(cidades.first.id, 244);
      expect(cidades.first.nome, 'São Paulo');
      expect(cidades.first.uf, 'SP');
    });

    test('Interpreta previsão de 4 dias e trata campos ausentes sem falhar', () {
      const xmlPrevisao = '''
<cidade>
  <nome>São Paulo</nome>
  <uf>SP</uf>
  <atualizacao>2026-11-15</atualizacao>
  <previsao>
    <dia>2026-11-16</dia>
    <tempo>pn</tempo>
    <maxima>28</maxima>
    <minima>18</minima>
    <iuv>8.0</iuv>
  </previsao>
  <previsao>
    <dia>2026-11-17</dia>
    <tempo>c</tempo>
    <maxima>23</maxima>
    <minima>16</minima>
  </previsao>
</cidade>
''';

      final previsao = CptecService.parsePrevisaoXml(
        xmlPrevisao,
        codigoCidade: 244,
      );

      expect(previsao.nome, 'São Paulo');
      expect(previsao.uf, 'SP');
      expect(previsao.atualizacaoFormatada, '15/11/2026');
      expect(previsao.previsoes.length, 2);
      expect(previsao.previsoes[0].descricaoTempo, 'Parcialmente Nublado');
      expect(previsao.previsoes[0].maxima, 28);
      expect(previsao.previsoes[0].minima, 18);
      expect(previsao.previsoes[0].iuv, 8.0);
      // Segundo dia sem tag <iuv> não deve quebrar
      expect(previsao.previsoes[1].descricaoTempo, 'Chuva');
      expect(previsao.previsoes[1].iuv, isNull);
    });

    test('Converte as siglas oficiais do CPTEC/INPE', () {
      expect(CondicoesTempo.obterDescricao('ec'), 'Encoberto com Chuvas Isoladas');
      expect(CondicoesTempo.obterDescricao('ps'), 'Predomínio de Sol');
      expect(CondicoesTempo.obterDescricao('cl'), 'Céu Claro');
      expect(CondicoesTempo.obterDescricao('t'), 'Tempestade');
      expect(CondicoesTempo.obterDescricao('nd'), 'Não Definido');
    });
  });

  testWidgets('Fluxo principal: pesquisa, seleção e exibição de previsão',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    final fakeClient = _FakeHttpClient((request) async {
      if (request.url.path.contains('listaCidades')) {
        const xml = '''
<cidades>
  <cidade>
    <nome>São Paulo</nome>
    <uf>SP</uf>
    <id>244</id>
  </cidade>
</cidades>''';
        return http.Response.bytes(latin1.encode(xml), 200);
      }

      const xmlPrevisao = '''
<cidade>
  <nome>São Paulo</nome>
  <uf>SP</uf>
  <atualizacao>2026-11-15</atualizacao>
  <previsao>
    <dia>2026-11-16</dia>
    <tempo>ps</tempo>
    <maxima>29</maxima>
    <minima>19</minima>
    <iuv>9.0</iuv>
  </previsao>
  <previsao>
    <dia>2026-11-17</dia>
    <tempo>pn</tempo>
    <maxima>27</maxima>
    <minima>18</minima>
    <iuv>7.0</iuv>
  </previsao>
  <previsao>
    <dia>2026-11-18</dia>
    <tempo>c</tempo>
    <maxima>22</maxima>
    <minima>16</minima>
    <iuv>5.0</iuv>
  </previsao>
  <previsao>
    <dia>2026-11-19</dia>
    <tempo>cl</tempo>
    <maxima>26</maxima>
    <minima>15</minima>
    <iuv>8.0</iuv>
  </previsao>
</cidade>''';
      return http.Response.bytes(latin1.encode(xmlPrevisao), 200);
    });

    final controller = WeatherController(
      cptecService: CptecService(client: fakeClient),
    );

    await tester.pumpWidget(
      PrevisaoTempoApp(
        controller: controller,
        exibirSplashInicial: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Pesquisar Cidade'), findsOneWidget);
    expect(find.textContaining('CPTEC/INPE'), findsWidgets);

    await tester.enterText(find.byType(TextField), 'São Paulo');
    await tester.tap(find.text('Buscar no CPTEC/INPE'));
    await tester.pumpAndSettle();

    // Tela de resultados
    expect(find.text('Resultados da Busca'), findsOneWidget);
    expect(find.text('UF: SP'), findsOneWidget);

    await tester.tap(find.textContaining('Selecionar São Paulo'));
    await tester.pumpAndSettle();

    // Tela de previsão para 4 dias
    expect(find.text('Previsão para 4 dias'), findsOneWidget);
    expect(find.text('Predomínio de Sol'), findsWidgets);
    expect(find.textContaining('Atualização CPTEC/INPE: 15/11/2026'), findsOneWidget);
  });
}
