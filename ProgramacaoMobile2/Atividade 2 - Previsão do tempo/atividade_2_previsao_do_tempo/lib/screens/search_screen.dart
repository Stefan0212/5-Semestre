import 'package:flutter/material.dart';

import '../controllers/weather_controller.dart';
import '../models/cidade.dart';
import '../utils/app_theme.dart';
import '../widgets/weather_illustration.dart';
import '../widgets/weather_state_views.dart';

/// Tela 02 — Pesquisa de cidades brasileiras no serviço CPTEC/INPE
class SearchScreen extends StatefulWidget {
  final WeatherController controller;
  final ValueChanged<String> onExecutarPesquisa;
  final ValueChanged<Cidade> onSelecionarCidadeSalva;
  final VoidCallback onVerPrevisaoAtual;
  final VoidCallback onAbrirSobre;

  const SearchScreen({
    super.key,
    required this.controller,
    required this.onExecutarPesquisa,
    required this.onSelecionarCidadeSalva,
    required this.onVerPrevisaoAtual,
    required this.onAbrirSobre,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchTextController = TextEditingController();
  String? _mensagemValidacao;

  @override
  void dispose() {
    _searchTextController.dispose();
    super.dispose();
  }

  void _submeterBusca([String? termoOpcional]) {
    final texto = (termoOpcional ?? _searchTextController.text).trim();
    if (texto.isEmpty) {
      setState(() {
        _mensagemValidacao = 'Informe o nome de uma cidade para pesquisar.';
      });
      return;
    }
    setState(() {
      _mensagemValidacao = null;
    });
    if (termoOpcional != null) {
      _searchTextController.text = termoOpcional;
    }
    FocusScope.of(context).unfocus();
    widget.onExecutarPesquisa(texto);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        final previsaoSalva = ctrl.previsaoAtual;
        final historico = ctrl.historicoCidades;

        return Scaffold(
          appBar: AppBar(
            title: const Row(
              children: [
                Icon(Icons.wb_sunny_outlined, size: 22),
                SizedBox(width: 8),
                Text('Previsão do Tempo'),
              ],
            ),
            actions: [
              IconButton(
                onPressed: widget.onAbrirSobre,
                tooltip: 'Sobre / Fonte CPTEC/INPE',
                icon: const Icon(Icons.info_outline_rounded),
              ),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Card de busca principal
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0757BD),
                      Color(0xFF1688ED),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryBlue.withValues(alpha: 0.2),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Pesquisar Cidade',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Consulte localidades brasileiras na base oficial do CPTEC/INPE',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.90),
                        fontSize: 13.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _searchTextController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => _submeterBusca(),
                      onChanged: (_) {
                        if (_mensagemValidacao != null) {
                          setState(() => _mensagemValidacao = null);
                        }
                      },
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Ex.: São Paulo, Curitiba, Manaus...',
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          color: AppColors.primaryBlue,
                        ),
                        suffixIcon: _searchTextController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(
                                  Icons.clear_rounded,
                                  color: AppColors.muted,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _searchTextController.clear();
                                    _mensagemValidacao = null;
                                  });
                                },
                              )
                            : null,
                      ),
                    ),
                    if (_mensagemValidacao != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.info_outline_rounded,
                              size: 16,
                              color: AppColors.maxTempRed,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                _mensagemValidacao!,
                                style: const TextStyle(
                                  color: AppColors.maxTempRed,
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.darkBlue,
                        ),
                        onPressed: () => _submeterBusca(),
                        icon: const Icon(Icons.search_rounded),
                        label: const Text('Buscar no CPTEC/INPE'),
                      ),
                    ),
                  ],
                ),
              ),

              // Resumo da última cidade consultada (persistência local)
              if (previsaoSalva != null &&
                  previsaoSalva.previsoes.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text(
                  'Última Localidade Consultada',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: widget.onVerPrevisaoAtual,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          WeatherIllustration(
                            sigla: previsaoSalva.previsoes.first.siglaTempo,
                            size: 50,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  previsaoSalva.localidadeFormatada,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${previsaoSalva.previsoes.first.descricaoTempo} • '
                                  'Mín ${previsaoSalva.previsoes.first.minimaTexto} / '
                                  'Máx ${previsaoSalva.previsoes.first.maximaTexto}',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.muted,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 16,
                            color: AppColors.primaryBlue,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],

              // Cidades recentes persistidas localmente
              if (historico.isNotEmpty) ...[
                const SizedBox(height: 22),
                const Row(
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 19,
                      color: AppColors.primaryBlue,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Cidades Recentes (Salvas no Dispositivo)',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...historico.map((cidade) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Card(
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppColors.softBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.place_rounded,
                            color: AppColors.primaryBlue,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          cidade.nomeFormatado,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        subtitle: Text(
                          'Código CPTEC: ${cidade.id}',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.muted,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 18,
                            color: AppColors.muted,
                          ),
                          tooltip: 'Remover do histórico',
                          onPressed: () =>
                              ctrl.removerCidadeDoHistorico(cidade.id),
                        ),
                        onTap: () => widget.onSelecionarCidadeSalva(cidade),
                      ),
                    ),
                  );
                }),
              ],

              // Sugestões de Cidades Populares
              const SizedBox(height: 22),
              const Row(
                children: [
                  Icon(
                    Icons.explore_outlined,
                    size: 19,
                    color: AppColors.primaryBlue,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Cidades Populares (Sugestões de Busca)',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'Toque em uma sugestão para pesquisar a localidade no serviço do CPTEC/INPE:',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColors.muted,
                ),
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: WeatherController.sugestoesPopulares.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 3.1,
                ),
                itemBuilder: (context, index) {
                  final nomeSugestao =
                      WeatherController.sugestoesPopulares[index];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _submeterBusca(nomeSugestao),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              size: 18,
                              color: AppColors.primaryBlue,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                nomeSugestao,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              const Center(child: CptecSourceChip()),
              const SizedBox(height: 12),
            ],
          ),
        );
      },
    );
  }
}

