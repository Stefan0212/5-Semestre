import 'package:flutter/foundation.dart';

import '../models/cidade.dart';
import '../models/previsao_cidade.dart';
import '../services/cptec_service.dart';
import '../services/storage_service.dart';

class WeatherController extends ChangeNotifier {
  final CptecService _cptecService;
  final StorageService _storageService;

  WeatherController({
    CptecService? cptecService,
    StorageService? storageService,
  })  : _cptecService = cptecService ?? CptecService(),
        _storageService = storageService ?? StorageService();

  Cidade? _cidadeSelecionada;
  PrevisaoCidade? _previsaoAtual;
  List<Cidade> _historicoCidades = [];

  String _ultimoTermoBusca = '';
  List<Cidade> _resultadosBusca = [];
  bool _carregandoBusca = false;
  CptecException? _erroBusca;

  bool _carregandoPrevisao = false;
  CptecException? _erroPrevisao;
  bool _dadosVindosDoCache = false;
  bool _inicializado = false;

  Cidade? get cidadeSelecionada => _cidadeSelecionada;
  PrevisaoCidade? get previsaoAtual => _previsaoAtual;
  List<Cidade> get historicoCidades => List.unmodifiable(_historicoCidades);

  String get ultimoTermoBusca => _ultimoTermoBusca;
  List<Cidade> get resultadosBusca => List.unmodifiable(_resultadosBusca);
  bool get carregandoBusca => _carregandoBusca;
  CptecException? get erroBusca => _erroBusca;

  bool get carregandoPrevisao => _carregandoPrevisao;
  CptecException? get erroPrevisao => _erroPrevisao;
  bool get dadosVindosDoCache => _dadosVindosDoCache;
  bool get inicializado => _inicializado;

  static const List<String> sugestoesPopulares = [
    'São Paulo',
    'Rio de Janeiro',
    'Brasília',
    'Belo Horizonte',
    'Curitiba',
    'Salvador',
    'Porto Alegre',
    'Recife',
    'Fortaleza',
    'Manaus',
  ];

  /// Carrega os dados persistidos localmente ao iniciar o aplicativo.
  Future<void> inicializar() async {
    if (_inicializado) return;
    try {
      _cidadeSelecionada = await _storageService.carregarCidadeSelecionada();
      _previsaoAtual = await _storageService.carregarUltimaPrevisao();
      _historicoCidades = await _storageService.carregarHistoricoCidades();
      if (_previsaoAtual != null) {
        _dadosVindosDoCache = true;
      }
    } catch (_) {
      // Falha silenciosa caso o armazenamento local não esteja disponível
    } finally {
      _inicializado = true;
      notifyListeners();
    }
  }

  /// Pesquisa localidades no serviço do CPTEC/INPE usando o parâmetro `city`.
  Future<void> pesquisarCidades(String termo) async {
    final limpo = termo.trim();
    _ultimoTermoBusca = limpo;
    _carregandoBusca = true;
    _erroBusca = null;
    _resultadosBusca = [];
    notifyListeners();

    try {
      final cidades = await _cptecService.buscarCidades(limpo);
      _resultadosBusca = cidades;
    } on CptecException catch (e) {
      _erroBusca = e;
    } catch (e) {
      _erroBusca = CptecException(
        'Ocorreu um erro inesperado ao buscar localidades.',
        tipo: TipoErroCptec.conexao,
        erroOriginal: e,
      );
    } finally {
      _carregandoBusca = false;
      notifyListeners();
    }
  }

  /// Seleciona uma cidade (com ID retornado pelo CPTEC/INPE), persiste localmente
  /// e consulta a previsão para 4 dias.
  Future<void> selecionarCidadeEConsultar(Cidade cidade) async {
    _cidadeSelecionada = cidade;
    _erroPrevisao = null;
    _carregandoPrevisao = true;
    notifyListeners();

    try {
      await _storageService.salvarCidadeSelecionada(cidade);
      _historicoCidades = await _storageService.carregarHistoricoCidades();
    } catch (_) {}

    await _buscarPrevisaoDaCidade(cidade);
  }

  /// Atualiza a previsão da cidade atualmente selecionada.
  Future<void> atualizarPrevisaoAtual() async {
    final cidade = _cidadeSelecionada ??
        (_previsaoAtual != null
            ? Cidade(
                id: _previsaoAtual!.codigoCidade,
                nome: _previsaoAtual!.nome,
                uf: _previsaoAtual!.uf,
              )
            : null);

    if (cidade == null) return;

    _cidadeSelecionada = cidade;
    _erroPrevisao = null;
    _carregandoPrevisao = true;
    notifyListeners();

    await _buscarPrevisaoDaCidade(cidade);
  }

  Future<void> _buscarPrevisaoDaCidade(Cidade cidade) async {
    try {
      final previsao = await _cptecService.consultarPrevisao4Dias(
        cidade.id,
        nomeFallback: cidade.nome,
        ufFallback: cidade.uf,
      );

      _previsaoAtual = previsao;
      _dadosVindosDoCache = false;
      _erroPrevisao = null;

      try {
        await _storageService.salvarPrevisao(previsao);
      } catch (_) {}
    } on CptecException catch (e) {
      _erroPrevisao = e;
      // Verifica se existe cache local para esta mesma cidade
      final cacheCidade =
          await _storageService.carregarPrevisaoPorCidade(cidade.id);
      if (cacheCidade != null) {
        _previsaoAtual = cacheCidade;
        _dadosVindosDoCache = true;
      } else if (_previsaoAtual?.codigoCidade != cidade.id) {
        _previsaoAtual = null;
      }
    } catch (e) {
      _erroPrevisao = CptecException(
        'Não foi possível obter a previsão do tempo.',
        tipo: TipoErroCptec.conexao,
        erroOriginal: e,
      );
    } finally {
      _carregandoPrevisao = false;
      notifyListeners();
    }
  }

  /// Permite visualizar os dados salvos em cache quando a conexão falha, se disponíveis.
  void descartarErroUsandoCache() {
    if (_previsaoAtual != null) {
      _erroPrevisao = null;
      _dadosVindosDoCache = true;
      notifyListeners();
    }
  }

  Future<void> removerCidadeDoHistorico(int codigoCidade) async {
    await _storageService.removerDoHistorico(codigoCidade);
    _historicoCidades = await _storageService.carregarHistoricoCidades();
    notifyListeners();
  }
}

