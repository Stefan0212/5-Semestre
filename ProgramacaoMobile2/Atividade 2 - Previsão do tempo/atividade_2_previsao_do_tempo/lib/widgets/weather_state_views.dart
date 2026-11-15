import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

/// Tela 06 — Estado de carregamento durante as requisições HTTP
class LoadingStateView extends StatelessWidget {
  final String titulo;
  final String subtitulo;

  const LoadingStateView({
    super.key,
    this.titulo = 'Atualizando previsão...',
    this.subtitulo = 'Consultando dados meteorológicos no serviço CPTEC/INPE.\nPor favor, aguarde um instante.',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(28),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 76,
                  height: 76,
                  decoration: const BoxDecoration(
                    color: AppColors.softBlue,
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(18),
                  child: const CircularProgressIndicator(
                    strokeWidth: 3.5,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  titulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  subtitulo,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.muted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 20),
                const CptecSourceChip(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tela 07 — Estado vazio para uma pesquisa sem localidades correspondentes
class CityNotFoundView extends StatelessWidget {
  final String termoPesquisado;
  final VoidCallback onVoltar;

  const CityNotFoundView({
    super.key,
    required this.termoPesquisado,
    required this.onVoltar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.warningOrange.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.search_off_rounded,
                        size: 46,
                        color: AppColors.warningOrange,
                      ),
                      Positioned(
                        right: 14,
                        bottom: 14,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.error_rounded,
                            size: 20,
                            color: AppColors.warningOrange,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Nenhuma cidade encontrada',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  termoPesquisado.trim().isNotEmpty
                      ? 'Não encontramos localidades para "$termoPesquisado" no serviço do CPTEC/INPE.\nVerifique a ortografia ou tente pesquisar outro nome de município.'
                      : 'Não encontramos localidades correspondentes à sua pesquisa.\nVerifique a ortografia ou tente outro nome.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.muted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onVoltar,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Voltar'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tela 08 — Estado de erro quando não for possível acessar o serviço
class ConnectionErrorView extends StatelessWidget {
  final String? mensagemDetalhe;
  final VoidCallback onTentarNovamente;
  final VoidCallback? onVoltar;

  const ConnectionErrorView({
    super.key,
    this.mensagemDetalhe,
    required this.onTentarNovamente,
    this.onVoltar,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: AppColors.maxTempRed.withValues(alpha: 0.10),
                    shape: BoxShape.circle,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        size: 44,
                        color: AppColors.maxTempRed,
                      ),
                      Positioned(
                        right: 14,
                        bottom: 14,
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.warning_amber_rounded,
                            size: 20,
                            color: AppColors.maxTempRed,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Erro de conexão',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  mensagemDetalhe ??
                      'Não foi possível comunicar com o serviço do CPTEC/INPE no momento. Verifique sua conexão com a internet e tente novamente.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.muted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onTentarNovamente,
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Tentar novamente'),
                  ),
                ),
                if (onVoltar != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: onVoltar,
                      child: const Text('Voltar'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Tela 09 — Estado para uma localidade sem previsão disponível no momento
class ForecastUnavailableView extends StatelessWidget {
  final String? nomeCidade;
  final String? mensagem;
  final VoidCallback onVoltar;
  final VoidCallback? onTentarNovamente;

  const ForecastUnavailableView({
    super.key,
    this.nomeCidade,
    this.mensagem,
    required this.onVoltar,
    this.onTentarNovamente,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 34),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: const BoxDecoration(
                    color: AppColors.softBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.cloud_off_rounded,
                    size: 44,
                    color: AppColors.primaryBlue,
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Previsão indisponível',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  mensagem ??
                      (nomeCidade != null && nomeCidade!.isNotEmpty
                          ? 'O serviço do CPTEC/INPE não retornou dados de previsão meteorológica para $nomeCidade neste momento.'
                          : 'Não há dados de previsão disponíveis para a localidade selecionada no momento.'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.muted,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 26),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onVoltar,
                    icon: const Icon(Icons.arrow_back_rounded),
                    label: const Text('Voltar'),
                  ),
                ),
                if (onTentarNovamente != null) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onTentarNovamente,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Tentar novamente'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Selo compacto de atribuição de fonte ao CPTEC/INPE
class CptecSourceChip extends StatelessWidget {
  const CptecSourceChip({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.softBlue,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.primaryBlue.withValues(alpha: 0.2),
        ),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.verified_outlined,
            size: 15,
            color: AppColors.darkBlue,
          ),
          SizedBox(width: 6),
          Text(
            'Fonte oficial: CPTEC/INPE',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.darkBlue,
            ),
          ),
        ],
      ),
    );
  }
}

