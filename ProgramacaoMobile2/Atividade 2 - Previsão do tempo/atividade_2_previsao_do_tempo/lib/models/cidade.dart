class Cidade {
  final int id;
  final String nome;
  final String uf;

  const Cidade({
    required this.id,
    required this.nome,
    required this.uf,
  });

  String get nomeFormatado => uf.isNotEmpty ? '$nome - $uf' : nome;

  Map<String, dynamic> toJson() => {
        'id': id,
        'nome': nome,
        'uf': uf,
      };

  factory Cidade.fromJson(Map<String, dynamic> json) {
    return Cidade(
      id: (json['id'] as num?)?.toInt() ?? 0,
      nome: (json['nome'] as String?) ?? '',
      uf: (json['uf'] as String?) ?? '',
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Cidade &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          nome == other.nome &&
          uf == other.uf;

  @override
  int get hashCode => Object.hash(id, nome, uf);
}

