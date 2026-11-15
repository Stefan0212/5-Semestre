import 'package:flutter/material.dart';

enum CategoriaClima {
  sol,
  parcialmenteNublado,
  nublado,
  chuvaLeve,
  chuvaForte,
  tempestade,
  frioNevoeiro,
  indefinido,
}

class InfoCondicaoTempo {
  final String sigla;
  final String descricao;
  final IconData icone;
  final Color corIcone;
  final CategoriaClima categoria;

  const InfoCondicaoTempo({
    required this.sigla,
    required this.descricao,
    required this.icone,
    required this.corIcone,
    required this.categoria,
  });
}

class CondicoesTempo {
  static const Map<String, String> _descricoesCptec = {
    'ec': 'Encoberto com Chuvas Isoladas',
    'ci': 'Chuvas Isoladas',
    'c': 'Chuva',
    'in': 'Instável',
    'pp': 'Poss. de Pancadas de Chuva',
    'cm': 'Chuva pela Manhã',
    'cn': 'Chuva à Noite',
    'pt': 'Pancadas de Chuva à Tarde',
    'pm': 'Pancadas de Chuva pela Manhã',
    'np': 'Nublado e Pancadas de Chuva',
    'pc': 'Pancadas de Chuva',
    'pn': 'Parcialmente Nublado',
    'cv': 'Chuvisco',
    'ch': 'Chuvoso',
    't': 'Tempestade',
    'ps': 'Predomínio de Sol',
    'e': 'Encoberto',
    'n': 'Nublado',
    'cl': 'Céu Claro',
    'nv': 'Nevoeiro',
    'g': 'Geada',
    'ne': 'Neve',
    'nd': 'Não Definido',
    'pnt': 'Pancadas de Chuva à Noite',
    'psc': 'Possibilidade de Chuva',
    'pcm': 'Possibilidade de Chuva pela Manhã',
    'pct': 'Possibilidade de Chuva à Tarde',
    'pcn': 'Possibilidade de Chuva à Noite',
    'npt': 'Nublado com Pancadas à Tarde',
    'npn': 'Nublado com Pancadas à Noite',
    'ncn': 'Nublado com Poss. de Chuva à Noite',
    'nct': 'Nublado com Poss. de Chuva à Tarde',
    'ncm': 'Nubl. c/ Poss. de Chuva pela Manhã',
    'npm': 'Nublado com Pancadas pela Manhã',
    'npp': 'Nublado com Possibilidade de Chuva',
    'vn': 'Variação de Nebulosidade',
    'ct': 'Chuva à Tarde',
    'ppn': 'Poss. de Panc. de Chuva à Noite',
    'ppt': 'Poss. de Panc. de Chuva à Tarde',
    'ppm': 'Poss. de Panc. de Chuva pela Manhã',
  };

  static InfoCondicaoTempo obterInfo(String? siglaBruta) {
    final sigla = (siglaBruta ?? 'nd').trim().toLowerCase();
    final descricao = _descricoesCptec[sigla] ??
        (sigla.isEmpty || sigla == 'nd'
            ? 'Não Definido'
            : 'Condição ($sigla)');

    switch (sigla) {
      case 'cl':
      case 'ps':
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.wb_sunny_rounded,
          corIcone: const Color(0xFFF59E0B),
          categoria: CategoriaClima.sol,
        );
      case 'pn':
      case 'vn':
      case 'in':
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.wb_cloudy_rounded,
          corIcone: const Color(0xFF3B82F6),
          categoria: CategoriaClima.parcialmenteNublado,
        );
      case 'e':
      case 'n':
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.cloud_rounded,
          corIcone: const Color(0xFF64748B),
          categoria: CategoriaClima.nublado,
        );
      case 't':
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.thunderstorm_rounded,
          corIcone: const Color(0xFF6366F1),
          categoria: CategoriaClima.tempestade,
        );
      case 'g':
      case 'ne':
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.ac_unit_rounded,
          corIcone: const Color(0xFF06B6D4),
          categoria: CategoriaClima.frioNevoeiro,
        );
      case 'nv':
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.foggy,
          corIcone: const Color(0xFF94A3B8),
          categoria: CategoriaClima.frioNevoeiro,
        );
      case 'c':
      case 'ch':
      case 'pc':
      case 'np':
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.water_drop_rounded,
          corIcone: const Color(0xFF0862D5),
          categoria: CategoriaClima.chuvaForte,
        );
      case 'ec':
      case 'ci':
      case 'pp':
      case 'cm':
      case 'cn':
      case 'pt':
      case 'pm':
      case 'cv':
      case 'pnt':
      case 'psc':
      case 'pcm':
      case 'pct':
      case 'pcn':
      case 'npt':
      case 'npn':
      case 'ncn':
      case 'nct':
      case 'ncm':
      case 'npm':
      case 'npp':
      case 'ct':
      case 'ppn':
      case 'ppt':
      case 'ppm':
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.grain_rounded,
          corIcone: const Color(0xFF2563EB),
          categoria: CategoriaClima.chuvaLeve,
        );
      default:
        return InfoCondicaoTempo(
          sigla: sigla,
          descricao: descricao,
          icone: Icons.help_outline_rounded,
          corIcone: const Color(0xFF94A3B8),
          categoria: CategoriaClima.indefinido,
        );
    }
  }

  static String obterDescricao(String? sigla) {
    return obterInfo(sigla).descricao;
  }

  static String classificarIuv(double? iuv) {
    if (iuv == null) return 'Indisponível';
    if (iuv < 3) return 'Baixo';
    if (iuv < 6) return 'Moderado';
    if (iuv < 8) return 'Alto';
    if (iuv < 11) return 'Muito Alto';
    return 'Extremo';
  }

  static Color corIuv(double? iuv) {
    if (iuv == null) return const Color(0xFF94A3B8);
    if (iuv < 3) return const Color(0xFF10B981); // Verde
    if (iuv < 6) return const Color(0xFFF59E0B); // Amarelo/Laranja
    if (iuv < 8) return const Color(0xFFF97316); // Laranja forte
    if (iuv < 11) return const Color(0xFFEF4444); // Vermelho
    return const Color(0xFF8B5CF6); // Violeta
  }
}

