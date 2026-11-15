class VeiculoModel {
  final int? id;
  final String tipo;
  final String marca;
  final String modelo;
  final String ano;
  final String cilindrada;

  VeiculoModel({
    this.id,
    required this.tipo,
    required this.marca,
    required this.modelo,
    required this.ano,
    required this.cilindrada,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'tipo': tipo,
      'marca': marca,
      'modelo': modelo,
      'ano': ano,
      'cilindrada': cilindrada,
    };
  }

  factory VeiculoModel.fromMap(Map<String, dynamic> map) {
    return VeiculoModel(
      id: map['id'] as int?,
      tipo: map['tipo'] as String,
      marca: map['marca'] as String,
      modelo: map['modelo'] as String,
      ano: map['ano'] as String,
      cilindrada: map['cilindrada'] as String,
    );
  }
}