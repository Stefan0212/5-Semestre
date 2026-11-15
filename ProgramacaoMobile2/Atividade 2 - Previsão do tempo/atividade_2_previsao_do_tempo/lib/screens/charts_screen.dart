import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../controllers/weather_controller.dart';
import '../models/previsao_cidade.dart';
import '../models/previsao_dia.dart';
import '../utils/app_theme.dart';
import '../utils/condicoes_tempo.dart';
import '../widgets/weather_state_views.dart';

/// Tela 05 — Exibição de gráficos de Temperatura (mínima e máxima) e Índice UV
class ChartsScreen extends StatefulWidget {
  final WeatherController controller;
  final VoidCallback onIrParaPesquisa;
  final bool mostrarBotaoVoltar;

  const ChartsScreen({
    super.key,
    required this.controller,
    required this.onIrParaPesquisa,
    this.mostrarBotaoVoltar = false,
  });

  @override
  State<ChartsScreen> createState() => _ChartsScreenState();
}

class _ChartsScreenState extends State<ChartsScreen> {
  int _abaSelecionada = 0; // 0 = Temperatura, 1 = Índice UV

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final previsao = ctrl.previsaoAtual;

        return Scaffold(
          appBar: AppBar(
            leading: widget.mostrarBotaoVoltar
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Voltar',
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : null,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Gráficos'),
                if (previsao != null)
                  Text(
                    previsao.localidadeFormatada,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.88),
                    ),
                  ),
              ],
            ),
            actions: [
              if (previsao != null || ctrl.cidadeSelecionada != null)
                IconButton(
                  onPressed: ctrl.carregandoPrevisao
                      ? null
                      : () => ctrl.atualizarPrevisaoAtual(),
                  tooltip: 'Atualizar dados',
                  icon: const Icon(Icons.refresh_rounded),
                ),
            ],
          ),
          body: _construirCorpo(context, ctrl, previsao),
        );
      },
    );
  }

  Widget _construirCorpo(
    BuildContext context,
    WeatherController ctrl,
    PrevisaoCidade? previsao,
  ) {
    if (ctrl.carregandoPrevisao) {
      return const LoadingStateView(
        titulo: 'Carregando gráficos...',
        subtitulo: 'Obtendo dados de previsão no serviço do CPTEC/INPE.',
      );
    }

    if (previsao == null || !previsao.possuiPrevisaoValida) {
      return ForecastUnavailableView(
        nomeCidade: ctrl.cidadeSelecionada?.nomeFormatado,
        mensagem:
            'Selecione uma cidade e consulte a previsão do tempo para visualizar os gráficos de temperatura e índice UV.',
        onVoltar: widget.mostrarBotaoVoltar
            ? () => Navigator.of(context).pop()
            : widget.onIrParaPesquisa,
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Seletor de abas: Temperatura | Índice UV
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: _BotaoAbaGrafico(
                  titulo: 'Temperatura (°C)',
                  icone: Icons.thermostat_rounded,
                  ativo: _abaSelecionada == 0,
                  onTap: () => setState(() => _abaSelecionada = 0),
                ),
              ),
              Expanded(
                child: _BotaoAbaGrafico(
                  titulo: 'Índice UV',
                  icone: Icons.wb_sunny_rounded,
                  ativo: _abaSelecionada == 1,
                  onTap: () => setState(() => _abaSelecionada = 1),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_abaSelecionada == 0)
          _SecaoGraficoTemperatura(previsao: previsao)
        else
          _SecaoGraficoIuv(previsao: previsao),
        const SizedBox(height: 20),
        const Center(child: CptecSourceChip()),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _BotaoAbaGrafico extends StatelessWidget {
  final String titulo;
  final IconData icone;
  final bool ativo;
  final VoidCallback onTap;

  const _BotaoAbaGrafico({
    required this.titulo,
    required this.icone,
    required this.ativo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ativo ? AppColors.primaryBlue : Colors.transparent,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icone,
                size: 18,
                color: ativo ? Colors.white : AppColors.muted,
              ),
              const SizedBox(width: 6),
              Text(
                titulo,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: ativo ? Colors.white : AppColors.muted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SecaoGraficoTemperatura extends StatelessWidget {
  final PrevisaoCidade previsao;

  const _SecaoGraficoTemperatura({required this.previsao});

  @override
  Widget build(BuildContext context) {
    final dias = previsao.previsoes;
    final spotsMaxima = <FlSpot>[];
    final spotsMinima = <FlSpot>[];
    final valoresValidos = <double>[];

    for (var i = 0; i < dias.length; i++) {
      final d = dias[i];
      if (d.maxima != null) {
        final v = d.maxima!.toDouble();
        spotsMaxima.add(FlSpot(i.toDouble(), v));
        valoresValidos.add(v);
      }
      if (d.minima != null) {
        final v = d.minima!.toDouble();
        spotsMinima.add(FlSpot(i.toDouble(), v));
        valoresValidos.add(v);
      }
    }

    if (valoresValidos.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Não há valores numéricos de temperatura disponíveis para gerar o gráfico.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      );
    }

    final menorValor = valoresValidos.reduce(math.min);
    final maiorValor = valoresValidos.reduce(math.max);
    final minY = ((menorValor - 4) / 2).floor() * 2.0;
    final maxY = ((maiorValor + 4) / 2).ceil() * 2.0;

    final maiorMax = spotsMaxima.isNotEmpty
        ? spotsMaxima.map((s) => s.y.round()).reduce(math.max)
        : null;
    final menorMin = spotsMinima.isNotEmpty
        ? spotsMinima.map((s) => s.y.round()).reduce(math.min)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Variação de Temperatura (4 dias)',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Localidade: ${previsao.localidadeFormatada} • Atualização: ${previsao.atualizacaoFormatada}',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    _LegendaItem(
                      cor: AppColors.maxTempRed,
                      rotulo: 'Temperatura Máxima (°C)',
                    ),
                    SizedBox(width: 18),
                    _LegendaItem(
                      cor: AppColors.minTempBlue,
                      rotulo: 'Temperatura Mínima (°C)',
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 240,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14, top: 8),
                    child: LineChart(
                      LineChartData(
                        minX: 0,
                        maxX: math.max(0, (dias.length - 1).toDouble()),
                        minY: minY,
                        maxY: maxY <= minY ? minY + 10 : maxY,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: true,
                          horizontalInterval: 4,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.border,
                            strokeWidth: 1,
                          ),
                          getDrawingVerticalLine: (_) => FlLine(
                            color: AppColors.border.withValues(alpha: 0.6),
                            strokeWidth: 1,
                            dashArray: [4, 4],
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: const Border(
                            left: BorderSide(color: AppColors.border),
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            axisNameWidget: const Text(
                              '°C',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 38,
                              interval: 4,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  '${value.round()}°',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                );
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 38,
                              interval: 1,
                              getTitlesWidget: (value, meta) {
                                final idx = value.round();
                                if (idx < 0 || idx >= dias.length) {
                                  return const SizedBox.shrink();
                                }
                                final dia = dias[idx];
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    dia.diaSemanaCurto.isNotEmpty
                                        ? '${dia.diaSemanaCurto}\n${dia.dataCurta}'
                                        : dia.dataCurta,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                      height: 1.15,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipColor: (_) => AppColors.ink,
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots.map((spot) {
                                final isMax = spot.barIndex == 0 &&
                                    spotsMaxima.isNotEmpty;
                                final rotulo = isMax ? 'Máx' : 'Mín';
                                return LineTooltipItem(
                                  '$rotulo: ${spot.y.round()}°C',
                                  TextStyle(
                                    color: isMax
                                        ? const Color(0xFFFCA5A5)
                                        : const Color(0xFF93C5FD),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 12.5,
                                  ),
                                );
                              }).toList();
                            },
                          ),
                        ),
                        lineBarsData: [
                          if (spotsMaxima.isNotEmpty)
                            LineChartBarData(
                              spots: spotsMaxima,
                              isCurved: true,
                              curveSmoothness: 0.28,
                              color: AppColors.maxTempRed,
                              barWidth: 3.5,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 5,
                                    color: AppColors.maxTempRed,
                                    strokeWidth: 2,
                                    strokeColor: Colors.white,
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.maxTempRed.withValues(
                                  alpha: 0.10,
                                ),
                              ),
                            ),
                          if (spotsMinima.isNotEmpty)
                            LineChartBarData(
                              spots: spotsMinima,
                              isCurved: true,
                              curveSmoothness: 0.28,
                              color: AppColors.minTempBlue,
                              barWidth: 3.5,
                              isStrokeCapRound: true,
                              dotData: FlDotData(
                                show: true,
                                getDotPainter: (spot, percent, barData, index) {
                                  return FlDotCirclePainter(
                                    radius: 5,
                                    color: AppColors.minTempBlue,
                                    strokeWidth: 2,
                                    strokeColor: Colors.white,
                                  );
                                },
                              ),
                              belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.minTempBlue.withValues(
                                  alpha: 0.08,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _CardMetricaResumo(
                rotulo: 'Maior Máxima',
                valor: maiorMax != null ? '$maiorMax°C' : '--°C',
                icone: Icons.thermostat_rounded,
                cor: AppColors.maxTempRed,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _CardMetricaResumo(
                rotulo: 'Menor Mínima',
                valor: menorMin != null ? '$menorMin°C' : '--°C',
                icone: Icons.ac_unit_rounded,
                cor: AppColors.minTempBlue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _CardMetricaResumo(
                rotulo: 'Amplitude',
                valor: (maiorMax != null && menorMin != null)
                    ? '${maiorMax - menorMin}°C'
                    : '--°C',
                icone: Icons.swap_vert_rounded,
                cor: AppColors.primaryBlue,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        _TabelaResumoDiario(dias: dias),
      ],
    );
  }
}

class _SecaoGraficoIuv extends StatelessWidget {
  final PrevisaoCidade previsao;

  const _SecaoGraficoIuv({required this.previsao});

  @override
  Widget build(BuildContext context) {
    final dias = previsao.previsoes;
    final temAlgumIuv = dias.any((d) => d.iuv != null);

    if (!temAlgumIuv) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            children: [
              Icon(
                Icons.wb_sunny_outlined,
                size: 42,
                color: AppColors.muted,
              ),
              SizedBox(height: 12),
              Text(
                'Índice UV indisponível',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ink,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'O serviço do CPTEC/INPE não informou valores de Índice Ultravioleta para os dias retornados.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted),
              ),
            ],
          ),
        ),
      );
    }

    final maiorIuv = dias
        .map((d) => d.iuv ?? 0.0)
        .reduce(math.max);
    final maxY = math.max(12.0, (maiorIuv + 2).ceilToDouble());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Índice Ultravioleta (IUV Máximo Diário)',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Intensidade máxima prevista ao meio-dia solar conforme CPTEC/INPE',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.muted,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  height: 230,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12, top: 8),
                    child: BarChart(
                      BarChartData(
                        maxY: maxY,
                        minY: 0,
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 2,
                          getDrawingHorizontalLine: (_) => const FlLine(
                            color: AppColors.border,
                            strokeWidth: 1,
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border: const Border(
                            left: BorderSide(color: AppColors.border),
                            bottom: BorderSide(color: AppColors.border),
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: AxisTitles(
                            axisNameWidget: const Text(
                              'IUV',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: AppColors.muted,
                              ),
                            ),
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 34,
                              interval: 2,
                              getTitlesWidget: (value, meta) => Text(
                                value.round().toString(),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 38,
                              getTitlesWidget: (value, meta) {
                                final idx = value.round();
                                if (idx < 0 || idx >= dias.length) {
                                  return const SizedBox.shrink();
                                }
                                final dia = dias[idx];
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    dia.diaSemanaCurto.isNotEmpty
                                        ? '${dia.diaSemanaCurto}\n${dia.dataCurta}'
                                        : dia.dataCurta,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.ink,
                                      height: 1.15,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        barTouchData: BarTouchData(
                          touchTooltipData: BarTouchTooltipData(
                            getTooltipColor: (_) => AppColors.ink,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              final dia = dias[groupIndex];
                              final nivel = CondicoesTempo.classificarIuv(
                                dia.iuv,
                              );
                              return BarTooltipItem(
                                'IUV: ${rod.toY.toStringAsFixed(1)}\n($nivel)',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ),
                        barGroups: List.generate(dias.length, (index) {
                          final valor = dias[index].iuv ?? 0.0;
                          final cor = CondicoesTempo.corIuv(dias[index].iuv);
                          return BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: valor,
                                width: 28,
                                color: cor,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(8),
                                ),
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: maxY,
                                  color: AppColors.softBlue.withValues(
                                    alpha: 0.6,
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Wrap(
                  spacing: 14,
                  runSpacing: 8,
                  children: [
                    _LegendaItem(
                      cor: Color(0xFF10B981),
                      rotulo: 'Baixo (<3)',
                    ),
                    _LegendaItem(
                      cor: Color(0xFFF59E0B),
                      rotulo: 'Moderado (3–5)',
                    ),
                    _LegendaItem(
                      cor: Color(0xFFF97316),
                      rotulo: 'Alto (6–7)',
                    ),
                    _LegendaItem(
                      cor: Color(0xFFEF4444),
                      rotulo: 'Muito Alto (8–10)',
                    ),
                    _LegendaItem(
                      cor: Color(0xFF8B5CF6),
                      rotulo: 'Extremo (11+)',
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        _TabelaResumoDiario(dias: dias),
      ],
    );
  }
}

class _LegendaItem extends StatelessWidget {
  final Color cor;
  final String rotulo;

  const _LegendaItem({
    required this.cor,
    required this.rotulo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          rotulo,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.ink,
          ),
        ),
      ],
    );
  }
}

class _CardMetricaResumo extends StatelessWidget {
  final String rotulo;
  final String valor;
  final IconData icone;
  final Color cor;

  const _CardMetricaResumo({
    required this.rotulo,
    required this.valor,
    required this.icone,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        child: Column(
          children: [
            Icon(icone, color: cor, size: 22),
            const SizedBox(height: 6),
            Text(
              valor,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              rotulo,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TabelaResumoDiario extends StatelessWidget {
  final List<PrevisaoDia> dias;

  const _TabelaResumoDiario({required this.dias});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Valores Diários Detalhados',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 12),
            ...dias.map((d) {
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: Text(
                        d.diaSemanaCurto.isNotEmpty
                            ? '${d.diaSemanaCurto} (${d.dataCurta})'
                            : d.dataFormatada,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.ink,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 4,
                      child: Text(
                        d.descricaoTempo,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.muted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    Text(
                      '${d.minimaTexto} / ${d.maximaTexto}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

