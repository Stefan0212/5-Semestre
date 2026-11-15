import '../../core/database/db_helper.dart';
import '../models/abastecimento_model.dart';

class AbastecimentoRepository {
  final DbHelper _dbHelper = DbHelper();

  Future<int> insert(AbastecimentoModel abastecimento) async {
    final db = await _dbHelper.database;
    return await db.insert('abastecimento', abastecimento.toMap());
  }

  Future<List<AbastecimentoModel>> getAbastecimentosPorVeiculo(int veiculoId) async {
    final db = await _dbHelper.database;
    
    final result = await db.query(
      'abastecimento',
      where: 'veiculo_id = ?',
      whereArgs: [veiculoId],
      orderBy: 'quilometragem ASC',
    );

    return List.generate(
      result.length, 
      // Cast explícito em cada item da iteração
      (i) => AbastecimentoModel.fromMap(result[i] as Map<String, dynamic>)
    );
  }

  Future<double> getUltimaQuilometragem(int veiculoId) async {
    final db = await _dbHelper.database;
    
    final result = await db.query(
      'abastecimento',
      columns: ['quilometragem'],
      where: 'veiculo_id = ?',
      whereArgs: [veiculoId],
      orderBy: 'quilometragem DESC',
      limit: 1,
    );

    if (result.isNotEmpty) {
      return (result.first['quilometragem'] as num).toDouble();
    }
    return 0.0;
  }
}