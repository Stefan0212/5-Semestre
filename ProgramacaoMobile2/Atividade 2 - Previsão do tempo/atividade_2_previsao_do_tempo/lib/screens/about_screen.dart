import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../widgets/weather_illustration.dart';

/// Tela 10 — Sobre / Informações do aplicativo e créditos ao CPTEC/INPE
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sobre o Aplicativo'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                children: [
                  Container(
                    width: 92,
                    height: 92,
                    decoration: const BoxDecoration(
                      color: AppColors.softBlue,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: const WeatherIllustration(
                      sigla: 'pn',
                      size: 62,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Previsão do Tempo',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.softBlue,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Versão 1.0.0 • Flutter',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryBlue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Aplicativo móvel desenvolvido em Flutter para consulta da previsão meteorológica de 4 dias e visualização gráfica de temperatura e radiação ultravioleta em municípios brasileiros.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5,
                      color: AppColors.muted,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.softBlue,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.verified_rounded,
                          color: AppColors.primaryBlue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Fonte Oficial dos Dados',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            Text(
                              'CPTEC / INPE',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Todos os dados meteorológicos, códigos de localidades, previsões de 4 dias e índices de radiação ultravioleta (IUV) apresentados neste aplicativo são fornecidos pelo Centro de Previsão de Tempo e Estudos Climáticos do Instituto Nacional de Pesquisas Espaciais (CPTEC/INPE) no formato XML.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.muted,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Serviços XML consumidos:',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.ink,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '• Busca: servicos.cptec.inpe.br/XML/listaCidades?city=...\n'
                          '• Previsão 4 dias: servicos.cptec.inpe.br/XML/cidade/{id}/previsao.xml',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.muted,
                            fontFamily: 'monospace',
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.layers_rounded,
                        color: AppColors.primaryBlue,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Bibliotecas Utilizadas',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 14),
                  _ItemBiblioteca(
                    nome: 'http',
                    finalidade:
                        'Realização de requisições HTTP para os endpoints do CPTEC/INPE.',
                  ),
                  Divider(height: 20, color: AppColors.border),
                  _ItemBiblioteca(
                    nome: 'xml',
                    finalidade:
                        'Interpretação e extração segura de elementos das respostas em XML puro.',
                  ),
                  Divider(height: 20, color: AppColors.border),
                  _ItemBiblioteca(
                    nome: 'fl_chart',
                    finalidade:
                        'Construção dos gráficos interativos de linhas (temperaturas mínima e máxima) e barras (Índice UV).',
                  ),
                  Divider(height: 20, color: AppColors.border),
                  _ItemBiblioteca(
                    nome: 'shared_preferences',
                    finalidade:
                        'Persistência local da cidade selecionada, histórico recente e cache da última previsão.',
                  ),
                  Divider(height: 20, color: AppColors.border),
                  _ItemBiblioteca(
                    nome: 'intl',
                    finalidade:
                        'Apoio à formatação de datas e textos no padrão brasileiro.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ItemBiblioteca extends StatelessWidget {
  final String nome;
  final String finalidade;

  const _ItemBiblioteca({
    required this.nome,
    required this.finalidade,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: AppColors.softBlue,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            nome,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              color: AppColors.darkBlue,
              fontFamily: 'monospace',
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          finalidade,
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.muted,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

