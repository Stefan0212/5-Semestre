class AbastecimentoModel {
  final int? id;
  final int veiculoId;
  final String tipoCombustivel;
  final double precoLitro;
  final double quantidadeLitros;
  final double quilometragem;
  final DateTime dataHora;

  AbastecimentoModel({
    this.id,
    required this.veiculoId,
    required this.tipoCombustivel,
    required this.precoLitro,
    required this.quantidadeLitros,
    required this.quilometragem,
    required this.dataHora,
  });

  double get valorTotal => precoLitro * quantidadeLitros;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'veiculo_id': veiculoId,
      'tipo_combustivel': tipoCombustivel,
      'preco_litro': precoLitro,
      'quantidade_litros': quantidadeLitros,
      'quilometragem': quilometragem,
      'data_hora': dataHora.toIso8601String(),
    };
  }

  factory AbastecimentoModel.fromMap(Map<String, dynamic> map) {
    return AbastecimentoModel(
      id: map['id'] as int?,
      veiculoId: map['veiculo_id'] as int,
      tipoCombustivel: map['tipo_combustivel'] as String,
      precoLitro: (map['preco_litro'] as num).toDouble(),
      quantidadeLitros: (map['quantidade_litros'] as num).toDouble(),
      quilometragem: (map['quilometragem'] as num).toDouble(),
      dataHora: DateTime.parse(map['data_hora'] as String),
    );
  }
}