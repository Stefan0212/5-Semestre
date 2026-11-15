import 'previsao_dia.dart';

class PrevisaoCidade {
  final int codigoCidade;
  final String nome;
  final String uf;
  final String atualizacaoBruta;
  final DateTime? dataAtualizacao;
  final List<PrevisaoDia> previsoes;

  const PrevisaoCidade({
    required this.codigoCidade,
    required this.nome,
    required this.uf,
    required this.atualizacaoBruta,
    this.dataAtualizacao,
    required this.previsoes,
  });

  String get localidadeFormatada => uf.isNotEmpty ? '$nome - $uf' : nome;

  String get atualizacaoFormatada {
    if (dataAtualizacao != null) {
      final d = dataAtualizacao!.day.toString().padLeft(2, '0');
      final m = dataAtualizacao!.month.toString().padLeft(2, '0');
      final y = dataAtualizacao!.year.toString();
      return '$d/$m/$y';
    }
    if (atualizacaoBruta.isNotEmpty &&
        !atualizacaoBruta.startsWith('0000') &&
        atualizacaoBruta.toLowerCase() != 'null') {
      return atualizacaoBruta;
    }
    return 'Não informada';
  }

  bool get possuiPrevisaoValida {
    if (previsoes.isEmpty) return false;
    // Verifica se ao menos um dia tem dados reais (não apenas 'nd' ou temperaturas nulas)
    return previsoes.any(
      (p) =>
          p.minima != null ||
          p.maxima != null ||
          (p.siglaTempo.isNotEmpty && p.siglaTempo != 'nd'),
    );
  }

  Map<String, dynamic> toJson() => {
        'codigoCidade': codigoCidade,
        'nome': nome,
        'uf': uf,
        'atualizacaoBruta': atualizacaoBruta,
        'previsoes': previsoes.map((p) => p.toJson()).toList(),
      };

  factory PrevisaoCidade.fromJson(Map<String, dynamic> json) {
    final atualizacaoStr = (json['atualizacaoBruta'] as String?) ?? '';
    final lista = (json['previsoes'] as List<dynamic>?)
            ?.map((item) => PrevisaoDia.fromJson(item as Map<String, dynamic>))
            .toList() ??
        [];

    return PrevisaoCidade(
      codigoCidade: (json['codigoCidade'] as num?)?.toInt() ?? 0,
      nome: (json['nome'] as String?) ?? '',
      uf: (json['uf'] as String?) ?? '',
      atualizacaoBruta: atualizacaoStr,
      dataAtualizacao: _parseDataAtualizacao(atualizacaoStr),
      previsoes: lista,
    );
  }

  static DateTime? _parseDataAtualizacao(String? valor) {
    if (valor == null || valor.trim().isEmpty) return null;
    final limpo = valor.trim();
    if (limpo.startsWith('0000')) return null;
    final parsed = DateTime.tryParse(limpo);
    if (parsed != null) return parsed;
    final partes = limpo.split(RegExp(r'[/\-]'));
    if (partes.length == 3) {
      final p0 = int.tryParse(partes[0]);
      final p1 = int.tryParse(partes[1]);
      final p2 = int.tryParse(partes[2]);
      if (p0 != null && p1 != null && p2 != null) {
        if (p0 > 1900) return DateTime(p0, p1, p2);
        if (p2 > 1900) return DateTime(p2, p1, p0);
      }
    }
    return null;
  }
}

