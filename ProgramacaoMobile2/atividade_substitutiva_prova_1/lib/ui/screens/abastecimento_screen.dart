import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';
import '../../data/models/abastecimento_model.dart';
import '../../data/repositories/abastecimento_repository.dart';

class AbastecimentoScreen extends StatefulWidget {
  // A tela precisa saber para qual veículo estamos registrando o abastecimento
  final int veiculoId;

  const AbastecimentoScreen({super.key, required this.veiculoId});

  @override
  State<AbastecimentoScreen> createState() => _AbastecimentoScreenState();
}

class _AbastecimentoScreenState extends State<AbastecimentoScreen> {
  final _formKey = GlobalKey<FormState>();
  final AbastecimentoRepository _abastecimentoRepo = AbastecimentoRepository();

  // Controladores de texto para ler os valores digitados
  final TextEditingController _precoController = TextEditingController();
  final TextEditingController _litrosController = TextEditingController();
  final TextEditingController _kmController = TextEditingController();

  String _tipoCombustivel = 'Gasolina';
  DateTime _dataHoraSelecionada = DateTime.now();
  double _ultimaQuilometragem = 0.0;
  double _valorTotal = 0.0;
  bool _isSaving = false;

  final List<String> _tiposCombustivel = ['Etanol', 'Gasolina', 'Diesel'];

  @override
  void initState() {
    super.initState();
    _carregarUltimaKm();
    
    // Adiciona ouvintes para calcular o total em tempo real
    _precoController.addListener(_calcularTotal);
    _litrosController.addListener(_calcularTotal);
  }

  @override
  void dispose() {
    // Limpeza de memória obrigatória para controladores
    _precoController.dispose();
    _litrosController.dispose();
    _kmController.dispose();
    super.dispose();
  }

  Future<void> _carregarUltimaKm() async {
    final km = await _abastecimentoRepo.getUltimaQuilometragem(widget.veiculoId);
    setState(() {
      _ultimaQuilometragem = km;
    });
  }

  void _calcularTotal() {
    // Tenta converter os textos para double, se falhar, retorna 0.0
    final double preco = double.tryParse(_precoController.text.replaceAll(',', '.')) ?? 0.0;
    final double litros = double.tryParse(_litrosController.text.replaceAll(',', '.')) ?? 0.0;
    
    setState(() {
      _valorTotal = preco * litros;
    });
  }

  Future<void> _salvarAbastecimento() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);

      final double preco = double.parse(_precoController.text.replaceAll(',', '.'));
      final double litros = double.parse(_litrosController.text.replaceAll(',', '.'));
      final double km = double.parse(_kmController.text.replaceAll(',', '.'));

      final novoAbastecimento = AbastecimentoModel(
        veiculoId: widget.veiculoId,
        tipoCombustivel: _tipoCombustivel,
        precoLitro: preco,
        quantidadeLitros: litros,
        quilometragem: km,
        dataHora: _dataHoraSelecionada,
      );

      await _abastecimentoRepo.insert(novoAbastecimento);

      setState(() => _isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Abastecimento registrado!'), backgroundColor: AppColors.ok),
        );
        Navigator.pop(context); // Volta para a tela anterior
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Novo Abastecimento', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Dropdown Tipo Combustível
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Combustível', border: OutlineInputBorder()),
                value: _tipoCombustivel,
                items: _tiposCombustivel.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (value) {
                  if (value != null) setState(() => _tipoCombustivel = value);
                },
              ),
              const SizedBox(height: 16),

              // Linha: Preço e Litros
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _precoController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Preço (R\$)', border: OutlineInputBorder()),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Obrigatório';
                        if (double.tryParse(v.replaceAll(',', '.')) == null) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _litrosController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Litros', border: OutlineInputBorder()),
                      validator: (v) {
                        if (v == null || v.isEmpty) return 'Obrigatório';
                        if (double.tryParse(v.replaceAll(',', '.')) == null) return 'Inválido';
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Quilometragem (Com validação da regra de negócio)
              TextFormField(
                controller: _kmController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Quilometragem Atual', 
                  border: const OutlineInputBorder(),
                  hintText: 'Último KM: ${_ultimaQuilometragem.toStringAsFixed(0)}',
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Obrigatório';
                  final kmAtual = double.tryParse(v.replaceAll(',', '.'));
                  if (kmAtual == null) return 'Inválido';
                  if (kmAtual <= _ultimaQuilometragem) {
                    return 'Deve ser maior que a última KM ($_ultimaQuilometragem)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Exibição do Valor Total em tempo real
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.line),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Valor Total:', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    Text(
                      'R\$ ${_valorTotal.toStringAsFixed(2).replaceAll('.', ',')}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.head),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Botão Salvar
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.acc,
                  foregroundColor: AppColors.ink,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _isSaving ? null : _salvarAbastecimento,
                child: _isSaving 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: AppColors.ink, strokeWidth: 2)) 
                  : const Text('Registrar Abastecimento', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}