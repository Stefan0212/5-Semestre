import 'package:flutter/material.dart';

import '../controllers/weather_controller.dart';
import '../models/cidade.dart';
import '../utils/app_theme.dart';
import '../widgets/weather_state_views.dart';

/// Tela 03 — Seleção da cidade a partir dos resultados retornados pelo CPTEC/INPE
class SearchResultsScreen extends StatefulWidget {
  final WeatherController controller;
  final ValueChanged<Cidade> onCidadeConfirmada;

  const SearchResultsScreen({
    super.key,
    required this.controller,
    required this.onCidadeConfirmada,
  });

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  Cidade? _itemMarcado;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_sincronizarSelecao);
    _sincronizarSelecao();
  }

  @override
  void dispose() {
    widget.controller.removeListener(_sincronizarSelecao);
    super.dispose();
  }

  void _sincronizarSelecao() {
    if (!mounted) return;
    final resultados = widget.controller.resultadosBusca;
    setState(() {
      if (resultados.isEmpty) {
        _itemMarcado = null;
      } else if (_itemMarcado == null || !resultados.contains(_itemMarcado)) {
        _itemMarcado = resultados.first;
      }
    });
  }

  void _confirmarEscolha() {
    final cidade = _itemMarcado;
    if (cidade == null) return;
    widget.onCidadeConfirmada(cidade);
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = widget.controller;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultados da Busca'),
      ),
      body: Builder(
        builder: (context) {
          if (ctrl.carregandoBusca) {
            return LoadingStateView(
              titulo: 'Buscando localidades...',
              subtitulo:
                  'Consultando "${ctrl.ultimoTermoBusca}" no serviço do CPTEC/INPE.',
            );
          }

          if (ctrl.erroBusca != null) {
            return ConnectionErrorView(
              mensagemDetalhe: ctrl.erroBusca!.mensagem,
              onTentarNovamente: () =>
                  ctrl.pesquisarCidades(ctrl.ultimoTermoBusca),
              onVoltar: () => Navigator.of(context).pop(),
            );
          }

          final cidades = ctrl.resultadosBusca;
          if (cidades.isEmpty) {
            return CityNotFoundView(
              termoPesquisado: ctrl.ultimoTermoBusca,
              onVoltar: () => Navigator.of(context).pop(),
            );
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    bottom: BorderSide(color: AppColors.border),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.manage_search_rounded,
                      color: AppColors.primaryBlue,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: RichText(
                        text: TextSpan(
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: AppColors.muted,
                          ),
                          children: [
                            const TextSpan(text: 'Termo pesquisado: '),
                            TextSpan(
                              text: '"${ctrl.ultimoTermoBusca}"',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.ink,
                              ),
                            ),
                            TextSpan(
                              text:
                                  ' • ${cidades.length} ${cidades.length == 1 ? "localidade encontrada" : "localidades encontradas"}',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cidades.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final cidade = cidades[index];
                    final selecionado = _itemMarcado?.id == cidade.id;

                    return Material(
                      color: selecionado
                          ? AppColors.softBlue
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          setState(() {
                            _itemMarcado = cidade;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: selecionado
                                  ? AppColors.primaryBlue
                                  : AppColors.border,
                              width: selecionado ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: selecionado
                                      ? AppColors.primaryBlue
                                      : AppColors.softBlue,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  Icons.location_on_rounded,
                                  color: selecionado
                                      ? Colors.white
                                      : AppColors.primaryBlue,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      cidade.nome,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.ink,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: selecionado
                                                ? Colors.white
                                                : AppColors.softBlue,
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'UF: ${cidade.uf.isNotEmpty ? cidade.uf : "--"}',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.darkBlue,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          'Código CPTEC: ${cidade.id}',
                                          style: const TextStyle(
                                            fontSize: 12.5,
                                            color: AppColors.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                selecionado
                                    ? Icons.check_circle_rounded
                                    : Icons.radio_button_unchecked_rounded,
                                color: selecionado
                                    ? AppColors.primaryBlue
                                    : AppColors.muted.withValues(alpha: 0.5),
                                size: 26,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(
                    top: BorderSide(color: AppColors.border),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed:
                              _itemMarcado != null ? _confirmarEscolha : null,
                          icon: const Icon(Icons.check_rounded),
                          label: Text(
                            _itemMarcado != null
                                ? 'Selecionar ${_itemMarcado!.nomeFormatado}'
                                : 'Selecionar',
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      const CptecSourceChip(),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

