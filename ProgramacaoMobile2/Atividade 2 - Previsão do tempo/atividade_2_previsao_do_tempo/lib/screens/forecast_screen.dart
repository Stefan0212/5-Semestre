import 'package:flutter/material.dart';

import '../controllers/weather_controller.dart';
import '../models/previsao_cidade.dart';
import '../models/previsao_dia.dart';
import '../services/cptec_service.dart';
import '../utils/app_theme.dart';
import '../utils/condicoes_tempo.dart';
import '../widgets/weather_illustration.dart';
import '../widgets/weather_state_views.dart';

/// Tela 04 — Tela principal de previsão do tempo para os 4 dias retornados
class ForecastScreen extends StatelessWidget {
  final WeatherController controller;
  final VoidCallback onAbrirPesquisa;
  final VoidCallback onAbrirGraficos;
  final VoidCallback onAbrirSobre;
  final bool mostrarBotaoVoltar;

  const ForecastScreen({
    super.key,
    required this.controller,
    required this.onAbrirPesquisa,
    required this.onAbrirGraficos,
    required this.onAbrirSobre,
    this.mostrarBotaoVoltar = false,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final cidade = controller.cidadeSelecionada;
        final previsao = controller.previsaoAtual;
        final tituloAppBar = previsao?.localidadeFormatada ??
            cidade?.nomeFormatado ??
            'Previsão do Tempo';

        return Scaffold(
          appBar: AppBar(
            leading: mostrarBotaoVoltar
                ? IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    tooltip: 'Voltar',
                    onPressed: () => Navigator.of(context).pop(),
                  )
                : null,
            title: Row(
              children: [
                const Icon(Icons.location_on_rounded, size: 20),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tituloAppBar,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                onPressed: controller.carregandoPrevisao
                    ? null
                    : () => controller.atualizarPrevisaoAtual(),
                tooltip: 'Atualizar previsão',
                icon: const Icon(Icons.refresh_rounded),
              ),
              IconButton(
                onPressed: onAbrirPesquisa,
                tooltip: 'Pesquisar outra cidade',
                icon: const Icon(Icons.search_rounded),
              ),
              IconButton(
                onPressed: onAbrirSobre,
                tooltip: 'Sobre o aplicativo',
                icon: const Icon(Icons.info_outline_rounded),
              ),
            ],
          ),
          body: _construirCorpo(context, previsao),
        );
      },
    );
  }

  Widget _construirCorpo(BuildContext context, PrevisaoCidade? previsao) {
    if (controller.carregandoPrevisao) {
      return const LoadingStateView(
        titulo: 'Atualizando previsão...',
        subtitulo:
            'Consultando a previsão para 4 dias no serviço do CPTEC/INPE.\nPor favor, aguarde.',
      );
    }

    final erro = controller.erroPrevisao;
    if (erro != null) {
      if (erro.tipo == TipoErroCptec.previsaoIndisponivel) {
        return ForecastUnavailableView(
          nomeCidade: controller.cidadeSelecionada?.nomeFormatado,
          mensagem: erro.mensagem,
          onVoltar: mostrarBotaoVoltar
              ? () => Navigator.of(context).pop()
              : onAbrirPesquisa,
          onTentarNovamente: () => controller.atualizarPrevisaoAtual(),
        );
      }

      return Column(
        children: [
          Expanded(
            child: ConnectionErrorView(
              mensagemDetalhe: erro.mensagem,
              onTentarNovamente: () => controller.atualizarPrevisaoAtual(),
              onVoltar: mostrarBotaoVoltar
                  ? () => Navigator.of(context).pop()
                  : onAbrirPesquisa,
            ),
          ),
          if (previsao != null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: controller.descartarErroUsandoCache,
                    icon: const Icon(Icons.history_rounded),
                    label: Text(
                      'Visualizar previsão salva localmente (${previsao.localidadeFormatada})',
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
    }

    if (previsao == null) {
      return ForecastUnavailableView(
        mensagem:
            'Nenhuma localidade selecionada. Pesquise uma cidade brasileira para consultar a previsão do tempo para 4 dias.',
        onVoltar: onAbrirPesquisa,
      );
    }

    if (!previsao.possuiPrevisaoValida) {
      return ForecastUnavailableView(
        nomeCidade: previsao.localidadeFormatada,
        onVoltar: mostrarBotaoVoltar
            ? () => Navigator.of(context).pop()
            : onAbrirPesquisa,
        onTentarNovamente: () => controller.atualizarPrevisaoAtual(),
      );
    }

    final diaDestaque = previsao.previsoes.first;

    return RefreshIndicator(
      color: AppColors.primaryBlue,
      onRefresh: () => controller.atualizarPrevisaoAtual(),
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (controller.dadosVindosDoCache)
            _CacheOfflineBanner(
              onAtualizar: () => controller.atualizarPrevisaoAtual(),
            ),
          _DestaquePrincipalCard(
            previsaoCidade: previsao,
            diaDestaque: diaDestaque,
            onAtualizar: () => controller.atualizarPrevisaoAtual(),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Previsão para ${previsao.previsoes.length} ${previsao.previsoes.length == 1 ? "dia" : "dias"}',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              TextButton.icon(
                onPressed: onAbrirGraficos,
                icon: const Icon(Icons.show_chart_rounded, size: 18),
                label: const Text('Ver gráficos'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...previsao.previsoes.asMap().entries.map((entry) {
            final index = entry.key;
            final dia = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _PrevisaoDiaCard(
                dia: dia,
                isPrimeiroDia: index == 0,
              ),
            );
          }),
          const SizedBox(height: 8),
          Card(
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: onAbrirGraficos,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.softBlue,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.insights_rounded,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gráficos de Temperatura e Índice UV',
                            style: TextStyle(
                              fontSize: 15.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Visualize a evolução das mínimas, máximas e radiação UV',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primaryBlue,
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Center(child: CptecSourceChip()),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _CacheOfflineBanner extends StatelessWidget {
  final VoidCallback onAtualizar;

  const _CacheOfflineBanner({required this.onAtualizar});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.softBlue,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.28),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.storage_rounded,
            size: 18,
            color: AppColors.darkBlue,
          ),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Exibindo previsão persistida no dispositivo. Toque em atualizar para sincronizar com o CPTEC/INPE.',
              style: TextStyle(
                fontSize: 12.5,
                color: AppColors.darkBlue,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onAtualizar,
            child: const Text('Atualizar'),
          ),
        ],
      ),
    );
  }
}

class _DestaquePrincipalCard extends StatelessWidget {
  final PrevisaoCidade previsaoCidade;
  final PrevisaoDia diaDestaque;
  final VoidCallback onAtualizar;

  const _DestaquePrincipalCard({
    required this.previsaoCidade,
    required this.diaDestaque,
    required this.onAtualizar,
  });

  @override
  Widget build(BuildContext context) {
    final tempPrincipal = diaDestaque.maxima ?? diaDestaque.temperaturaDestaque;
    final corUv = CondicoesTempo.corIuv(diaDestaque.iuv);
    final classeUv = CondicoesTempo.classificarIuv(diaDestaque.iuv);

    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF0757BD),
            Color(0xFF0862D5),
            Color(0xFF1688ED),
          ],
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryBlue.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.calendar_today_rounded,
                      color: Colors.white,
                      size: 13,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Previsão: ${diaDestaque.diaSemanaCompleto}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              InkWell(
                onTap: onAtualizar,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 14,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'Atualizar',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              WeatherIllustration(
                sigla: diaDestaque.siglaTempo,
                size: 86,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tempPrincipal != null ? '$tempPrincipal°C' : '--°C',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      diaDestaque.descricaoTempo,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sigla CPTEC: ${diaDestaque.siglaTempo.toUpperCase()}',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.78),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _IndicadorDestaqueItem(
                    icone: Icons.arrow_downward_rounded,
                    rotulo: 'Mínima',
                    valor: diaDestaque.minimaTexto,
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: Colors.white.withValues(alpha: 0.24),
                ),
                Expanded(
                  child: _IndicadorDestaqueItem(
                    icone: Icons.arrow_upward_rounded,
                    rotulo: 'Máxima',
                    valor: diaDestaque.maximaTexto,
                  ),
                ),
                Container(
                  width: 1,
                  height: 32,
                  color: Colors.white.withValues(alpha: 0.24),
                ),
                Expanded(
                  child: _IndicadorDestaqueItem(
                    icone: Icons.wb_sunny_outlined,
                    rotulo: 'Índice UV',
                    valor: diaDestaque.iuv != null
                        ? '${diaDestaque.iuvTexto} ($classeUv)'
                        : 'Indisp.',
                    corBadge: diaDestaque.iuv != null ? corUv : null,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.update_rounded,
                    size: 15,
                    color: Colors.white.withValues(alpha: 0.85),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    'Atualização CPTEC/INPE: ${previsaoCidade.atualizacaoFormatada}',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.90),
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text(
                'ID #${previsaoCidade.codigoCidade}',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IndicadorDestaqueItem extends StatelessWidget {
  final IconData icone;
  final String rotulo;
  final String valor;
  final Color? corBadge;

  const _IndicadorDestaqueItem({
    required this.icone,
    required this.rotulo,
    required this.valor,
    this.corBadge,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icone,
                size: 14,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 4),
              Text(
                rotulo,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            valor,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _PrevisaoDiaCard extends StatelessWidget {
  final PrevisaoDia dia;
  final bool isPrimeiroDia;

  const _PrevisaoDiaCard({
    required this.dia,
    required this.isPrimeiroDia,
  });

  @override
  Widget build(BuildContext context) {
    final corUv = CondicoesTempo.corIuv(dia.iuv);
    final nivelUv = CondicoesTempo.classificarIuv(dia.iuv);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: isPrimeiroDia
              ? AppColors.primaryBlue.withValues(alpha: 0.45)
              : AppColors.border,
          width: isPrimeiroDia ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                WeatherIllustration(
                  sigla: dia.siglaTempo,
                  size: 52,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              dia.diaSemanaCurto.isNotEmpty
                                  ? '${dia.diaSemanaCurto} • ${dia.dataFormatada}'
                                  : dia.dataFormatada,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          if (isPrimeiroDia) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.softBlue,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: const Text(
                                '1º Dia',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.primaryBlue,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dia.descricaoTempo,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_upward_rounded,
                          size: 15,
                          color: AppColors.maxTempRed,
                        ),
                        Text(
                          dia.maximaTexto,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.arrow_downward_rounded,
                          size: 15,
                          color: AppColors.minTempBlue,
                        ),
                        Text(
                          dia.minimaTexto,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 12),
            const Divider(height: 1, color: AppColors.border),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.wb_sunny_rounded,
                      size: 16,
                      color: corUv,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dia.iuv != null
                          ? 'Índice UV: ${dia.iuvTexto} ($nivelUv)'
                          : 'Índice UV: Não disponível',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Condição: ${dia.siglaTempo.toUpperCase()}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.muted,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

