import '../../core/database/db_helper.dart';
import '../models/veiculo_model.dart';

class VeiculoRepository {
  final DbHelper _dbHelper = DbHelper();

  Future<int> insert(VeiculoModel veiculo) async {
    final db = await _dbHelper.database;
    await deleteAll();
    return await db.insert('veiculo', veiculo.toMap());
  }

  Future<VeiculoModel?> getVeiculo() async {
    final db = await _dbHelper.database;
    // Omitimos o tipo genérico. O Dart infere List>
    final result = await db.query('veiculo', limit: 1);
    
    if (result.isNotEmpty) {
      // Cast explícito para o formato que o Model espera
      return VeiculoModel.fromMap(result.first as Map<String, dynamic>);
    }
    return null;
  }

  Future<void> deleteAll() async {
    final db = await _dbHelper.database;
    await db.delete('veiculo');
  }
}