import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_color.dart';
import '../../data/models/abastecimento_model.dart';
import '../../data/repositories/abastecimento_repository.dart';
import '../../data/models/veiculo_model.dart';
import '../../data/repositories/veiculo_repository.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final AbastecimentoRepository _abastecimentoRepo = AbastecimentoRepository();
  final VeiculoRepository _veiculoRepo = VeiculoRepository();

  VeiculoModel? _veiculo;
  List<AbastecimentoModel> _abastecimentos = [];
  bool _isLoading = true;

  // Variáveis para os KPIs
  double _totalGasto = 0.0;
  double _consumoMedio = 0.0;
  double _custoMedio = 0.0;

  // Listas processadas para os gráficos
  List<FlSpot> _spotsKmL = [];
  List<FlSpot> _spotsCustoKm = [];
  List<BarChartGroupData> _barsValorTotal = [];

  final NumberFormat _currencyFormat = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  final NumberFormat _decimalFormat = NumberFormat.decimalPattern('pt_BR');

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final veiculo = await _veiculoRepo.getVeiculo();
    if (veiculo != null) {
      final abastecimentos = await _abastecimentoRepo.getAbastecimentosPorVeiculo(veiculo.id!);
      setState(() {
        _veiculo = veiculo;
        _abastecimentos = abastecimentos;
      });
      _processarIndicadores();
    }
    setState(() => _isLoading = false);
  }

  void _processarIndicadores() {
    if (_abastecimentos.isEmpty) return;

    double somaTotalGasto = 0.0;
    double somaKmL = 0.0;
    double somaCustoKm = 0.0;
    int qtdIndicadores = 0;

    _spotsKmL.clear();
    _spotsCustoKm.clear();
    _barsValorTotal.clear();

    for (int i = 0; i < _abastecimentos.length; i++) {
      final atual = _abastecimentos[i];
      somaTotalGasto += atual.valorTotal;

      // Gráfico de barras: Valor de cada abastecimento
      _barsValorTotal.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: atual.valorTotal,
              color: AppColors.blue,
              width: 16,
              borderRadius: BorderRadius.circular(4),
            )
          ],
        ),
      );

      // Cálculos a partir do 2º abastecimento (índice > 0)
      if (i > 0) {
        final anterior = _abastecimentos[i - 1];
        final distancia = atual.quilometragem - anterior.quilometragem;

        if (distancia > 0 && atual.quantidadeLitros > 0) {
          final kmL = distancia / atual.quantidadeLitros;
          final custoKm = atual.valorTotal / distancia;

          somaKmL += kmL;
          somaCustoKm += custoKm;
          qtdIndicadores++;

          // Para os gráficos de linha (o eixo X será o índice do abastecimento)
          _spotsKmL.add(FlSpot(i.toDouble(), kmL));
          _spotsCustoKm.add(FlSpot(i.toDouble(), custoKm));
        }
      }
    }

    _totalGasto = somaTotalGasto;
    if (qtdIndicadores > 0) {
      _consumoMedio = somaKmL / qtdIndicadores;
      _custoMedio = somaCustoKm / qtdIndicadores;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (_veiculo == null || _abastecimentos.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Dashboard')),
        body: const Center(
          child: Text('Cadastre um veículo e registre abastecimentos.', style: TextStyle(color: AppColors.mut)),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('${_veiculo!.marca} ${_veiculo!.modelo} ${_veiculo!.ano}', 
              style: const TextStyle(fontSize: 16, color: AppColors.mut)),
            const SizedBox(height: 16),

            // KPIs (Total, Qtd, KmL, Custo)
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.0,
              children: [
                _buildKpiCard('Total Gasto', _currencyFormat.format(_totalGasto), true),
                _buildKpiCard('Abastecimentos', _abastecimentos.length.toString(), false),
                _buildKpiCard('Consumo Médio', _consumoMedio > 0 ? '${_decimalFormat.format(_consumoMedio)} km/L' : '—', false),
                _buildKpiCard('Custo Médio', _custoMedio > 0 ? '${_currencyFormat.format(_custoMedio)}/km' : '—', false),
              ],
            ),
            const SizedBox(height: 24),

            // Gráfico 1: Valor de cada abastecimento
            _buildChartCard(
              'Valor de cada abastecimento',
              BarChart(
                BarChartData(
                  barGroups: _barsValorTotal,
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                    bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                ),
              ),
            ),
            
            // Gráfico 2: Consumo (km/L)
            if (_spotsKmL.isNotEmpty)
              _buildChartCard(
                'Consumo (km/L)',
                LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: _spotsKmL,
                        isCurved: false,
                        color: AppColors.ok,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                      )
                    ],
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                      bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                  ),
                ),
              ),

            // Gráfico 3: Custo por km (R$/km)
            if (_spotsCustoKm.isNotEmpty)
              _buildChartCard(
                'Custo por km (R\$/km)',
                LineChart(
                  LineChartData(
                    lineBarsData: [
                      LineChartBarData(
                        spots: _spotsCustoKm,
                        isCurved: false,
                        color: AppColors.warm,
                        barWidth: 3,
                        dotData: const FlDotData(show: true),
                      )
                    ],
                    borderData: FlBorderData(show: false),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                      bottomTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                  ),
                ),
              ),
              
            if (_spotsKmL.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 16.0),
                child: Text('Registre pelo menos 2 abastecimentos para ver os gráficos de consumo e custo.', 
                  style: TextStyle(color: AppColors.mut), textAlign: TextAlign.center),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiCard(String titulo, String valor, bool destacado) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: destacado ? AppColors.head : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: destacado ? AppColors.head : AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(titulo, style: TextStyle(
            color: destacado ? Colors.white70 : AppColors.mut, 
            fontSize: 12, 
            fontWeight: FontWeight.bold
          )),
          const SizedBox(height: 4),
          Text(valor, style: TextStyle(
            color: destacado ? Colors.white : AppColors.ink, 
            fontSize: 18, 
            fontWeight: FontWeight.bold
          )),
        ],
      ),
    );
  }

  Widget _buildChartCard(String titulo, Widget grafico) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(height: 200, child: grafico),
        ],
      ),
    );
  }
}