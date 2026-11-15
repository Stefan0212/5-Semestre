import 'package:flutter/material.dart';
import '../utils/condicoes_tempo.dart';

class PrevisaoDia {
  final String diaBruto;
  final DateTime? data;
  final String siglaTempo;
  final int? minima;
  final int? maxima;
  final double? iuv;

  const PrevisaoDia({
    required this.diaBruto,
    this.data,
    required this.siglaTempo,
    this.minima,
    this.maxima,
    this.iuv,
  });

  InfoCondicaoTempo get infoCondicao => CondicoesTempo.obterInfo(siglaTempo);

  String get descricaoTempo => infoCondicao.descricao;

  IconData get icone => infoCondicao.icone;

  Color get corIcone => infoCondicao.corIcone;

  int? get temperaturaDestaque {
    if (maxima != null && minima != null) {
      return ((maxima! + minima!) / 2).round();
    }
    return maxima ?? minima;
  }

  String get dataFormatada {
    if (data != null) {
      final d = data!.day.toString().padLeft(2, '0');
      final m = data!.month.toString().padLeft(2, '0');
      final y = data!.year.toString();
      return '$d/$m/$y';
    }
    if (diaBruto.isNotEmpty) return diaBruto;
    return 'Data indisponível';
  }

  String get dataCurta {
    if (data != null) {
      final d = data!.day.toString().padLeft(2, '0');
      final m = data!.month.toString().padLeft(2, '0');
      return '$d/$m';
    }
    return diaBruto;
  }

  String get diaSemanaCurto {
    if (data == null) return '';
    const dias = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
    return dias[(data!.weekday - 1).clamp(0, 6)];
  }

  String get diaSemanaCompleto {
    if (data == null) return dataFormatada;
    const dias = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
      'Domingo',
    ];
    return '${dias[(data!.weekday - 1).clamp(0, 6)]}, $dataCurta';
  }

  String get minimaTexto => minima != null ? '${minima!}°C' : '--°C';
  String get maximaTexto => maxima != null ? '${maxima!}°C' : '--°C';
  String get iuvTexto =>
      iuv != null ? iuv!.toStringAsFixed(1) : 'Indisponível';

  Map<String, dynamic> toJson() => {
        'diaBruto': diaBruto,
        'siglaTempo': siglaTempo,
        'minima': minima,
        'maxima': maxima,
        'iuv': iuv,
      };

  factory PrevisaoDia.fromJson(Map<String, dynamic> json) {
    final diaStr = (json['diaBruto'] as String?) ?? '';
    return PrevisaoDia(
      diaBruto: diaStr,
      data: _parseDataSegura(diaStr),
      siglaTempo: (json['siglaTempo'] as String?) ?? 'nd',
      minima: (json['minima'] as num?)?.toInt(),
      maxima: (json['maxima'] as num?)?.toInt(),
      iuv: (json['iuv'] as num?)?.toDouble(),
    );
  }

  static DateTime? _parseDataSegura(String? valor) {
    if (valor == null || valor.trim().isEmpty) return null;
    final limpo = valor.trim();
    final parsed = DateTime.tryParse(limpo);
    if (parsed != null) return parsed;
    // Tenta formato dd/mm/aaaa ou dd-mm-aaaa
    final partes = limpo.split(RegExp(r'[/\-]'));
    if (partes.length == 3) {
      final p0 = int.tryParse(partes[0]);
      final p1 = int.tryParse(partes[1]);
      final p2 = int.tryParse(partes[2]);
      if (p0 != null && p1 != null && p2 != null) {
        if (p0 > 1900) {
          return DateTime(p0, p1, p2);
        } else if (p2 > 1900) {
          return DateTime(p2, p1, p0);
        }
      }
    }
    return null;
  }

  factory PrevisaoDia.fromStrings({
    String? dia,
    String? tempo,
    String? minimaStr,
    String? maximaStr,
    String? iuvStr,
  }) {
    final diaLimpo = (dia ?? '').trim();
    final tempoLimpo = (tempo ?? 'nd').trim();

    int? parseTemperatura(String? s) {
      if (s == null || s.trim().isEmpty) return null;
      final v = int.tryParse(s.trim()) ?? double.tryParse(s.trim())?.round();
      // No CPTEC, valores indefinidos às vezes vêm vazios ou como números inválidos
      if (v != null && (v < -60 || v > 70)) return null;
      return v;
    }

    double? parseIuv(String? s) {
      if (s == null || s.trim().isEmpty) return null;
      final normalizado = s.trim().replaceAll(',', '.');
      final v = double.tryParse(normalizado);
      if (v != null && v < 0) return null;
      return v;
    }

    return PrevisaoDia(
      diaBruto: diaLimpo,
      data: _parseDataSegura(diaLimpo),
      siglaTempo: tempoLimpo.isEmpty ? 'nd' : tempoLimpo,
      minima: parseTemperatura(minimaStr),
      maxima: parseTemperatura(maximaStr),
      iuv: parseIuv(iuvStr),
    );
  }
}

