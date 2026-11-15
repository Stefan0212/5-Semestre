import 'package:flutter/material.dart';

import 'controllers/weather_controller.dart';
import 'models/cidade.dart';
import 'screens/about_screen.dart';
import 'screens/charts_screen.dart';
import 'screens/forecast_screen.dart';
import 'screens/search_results_screen.dart';
import 'screens/search_screen.dart';
import 'screens/splash_screen.dart';
import 'utils/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PrevisaoTempoApp());
}

class PrevisaoTempoApp extends StatefulWidget {
  final WeatherController? controller;
  final bool exibirSplashInicial;

  const PrevisaoTempoApp({
    super.key,
    this.controller,
    this.exibirSplashInicial = true,
  });

  @override
  State<PrevisaoTempoApp> createState() => _PrevisaoTempoAppState();
}

class _PrevisaoTempoAppState extends State<PrevisaoTempoApp> {
  late final WeatherController _controller;
  late bool _mostrandoSplash;

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? WeatherController();
    _mostrandoSplash = widget.exibirSplashInicial;
    _controller.inicializar();
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Previsão do Tempo - CPTEC/INPE',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: _mostrandoSplash
          ? SplashScreen(
              onFinished: () {
                if (mounted) {
                  setState(() {
                    _mostrandoSplash = false;
                  });
                }
              },
            )
          : MainNavigationShell(controller: _controller),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  final WeatherController controller;

  const MainNavigationShell({
    super.key,
    required this.controller,
  });

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _abaAtual = 0;

  void _executarPesquisaEAbrirResultados(String termo) {
    widget.controller.pesquisarCidades(termo);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SearchResultsScreen(
          controller: widget.controller,
          onCidadeConfirmada: (Cidade cidadeEscolhida) {
            Navigator.of(routeContext).pop();
            _selecionarCidadeEIrParaPrevisao(cidadeEscolhida);
          },
        ),
      ),
    );
  }

  void _selecionarCidadeEIrParaPrevisao(Cidade cidade) {
    setState(() {
      _abaAtual = 1;
    });
    widget.controller.selecionarCidadeEConsultar(cidade);
  }

  void _abrirSobre() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const AboutScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final telas = <Widget>[
      SearchScreen(
        controller: widget.controller,
        onExecutarPesquisa: _executarPesquisaEAbrirResultados,
        onSelecionarCidadeSalva: _selecionarCidadeEIrParaPrevisao,
        onVerPrevisaoAtual: () => setState(() => _abaAtual = 1),
        onAbrirSobre: _abrirSobre,
      ),
      ForecastScreen(
        controller: widget.controller,
        onAbrirPesquisa: () => setState(() => _abaAtual = 0),
        onAbrirGraficos: () => setState(() => _abaAtual = 2),
        onAbrirSobre: _abrirSobre,
      ),
      ChartsScreen(
        controller: widget.controller,
        onIrParaPesquisa: () => setState(() => _abaAtual = 0),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _abaAtual,
        children: telas,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.border, width: 1),
          ),
        ),
        child: NavigationBar(
          backgroundColor: Colors.white,
          indicatorColor: AppColors.softBlue,
          selectedIndex: _abaAtual,
          onDestinationSelected: (novoIndice) {
            setState(() {
              _abaAtual = novoIndice;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.search_rounded, color: AppColors.muted),
              selectedIcon: Icon(
                Icons.search_rounded,
                color: AppColors.primaryBlue,
              ),
              label: 'Pesquisa',
            ),
            NavigationDestination(
              icon: Icon(Icons.cloud_outlined, color: AppColors.muted),
              selectedIcon: Icon(
                Icons.cloud_rounded,
                color: AppColors.primaryBlue,
              ),
              label: 'Previsão',
            ),
            NavigationDestination(
              icon: Icon(Icons.show_chart_rounded, color: AppColors.muted),
              selectedIcon: Icon(
                Icons.show_chart_rounded,
                color: AppColors.primaryBlue,
              ),
              label: 'Gráficos',
            ),
          ],
        ),
      ),
    );
  }
}
