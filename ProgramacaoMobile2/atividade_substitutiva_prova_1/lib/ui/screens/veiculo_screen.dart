import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';
import '../../data/datasources/brasil_api_service.dart';
// Novos imports para a persistência
import '../../data/models/veiculo_model.dart';
import '../../data/repositories/veiculo_repository.dart';

class VeiculoScreen extends StatefulWidget {
  const VeiculoScreen({super.key});

  @override
  State<VeiculoScreen> createState() => _VeiculoScreenState();
}

class _VeiculoScreenState extends State<VeiculoScreen> {
  final _formKey = GlobalKey<FormState>();
  final BrasilApiService _apiService = BrasilApiService();
  final VeiculoRepository _veiculoRepo = VeiculoRepository();

  // Variáveis de estado do formulário
  String? _tipoSelecionado;
  String? _codigoMarcaSelecionada;
  String? _modeloSelecionado;
  String? _anoSelecionado;
  String? _cilindradaSelecionada;
  
  // Listas corrigidas com a tipagem completa
  List<Map<String, dynamic>> _marcas = [];
  List<Map<String, dynamic>> _modelos = [];
  
  bool _isLoadingMarcas = false;
  bool _isLoadingModelos = false;
  bool _isSaving = false;

  final List<String> _tiposVeiculo = ['carros', 'motos', 'caminhoes'];

  // Anos de 2026 até 1990
  final List<String> _anos = List.generate(37, (index) => (2026 - index).toString());

  // Mapa de cilindradas baseado no protótipo HTML
  final Map<String, List<String>> _cilindradasPorTipo = {
    'carros': ['1.0', '1.3', '1.4', '1.6', '1.8', '2.0', '2.8'],
    'motos': ['110 cc', '125 cc', '150 cc', '160 cc', '250 cc', '300 cc', '400 cc', '650 cc'],
    'caminhoes': ['3.0 L', '4.0 L', '6.0 L', '8.0 L', '11.0 L', '13.0 L'],
  };

  Future<void> _carregarMarcas(String tipo) async {
    setState(() {
      _isLoadingMarcas = true;
      _codigoMarcaSelecionada = null;
      _modeloSelecionado = null;
      _cilindradaSelecionada = null;
      _marcas = [];
      _modelos = [];
    });

    try {
      final marcas = await _apiService.getMarcas(tipo);
      setState(() => _marcas = marcas);
    } catch (e) {
      _mostrarErro('Erro ao carregar marcas');
    } finally {
      setState(() => _isLoadingMarcas = false);
    }
  }

  Future<void> _carregarModelos(String codigoMarca) async {
    setState(() {
      _isLoadingModelos = true;
      _modeloSelecionado = null;
      _modelos = [];
    });

    try {
      final modelos = await _apiService.getModelos(_tipoSelecionado!, codigoMarca);
      setState(() => _modelos = modelos);
    } catch (e) {
      _mostrarErro('Erro ao carregar modelos');
    } finally {
      setState(() => _isLoadingModelos = false);
    }
  }

  void _mostrarErro(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensagem), backgroundColor: AppColors.bad),
    );
  }

  Future<void> _salvarVeiculo() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isSaving = true);
      
      // Encontra o nome da marca a partir do código para salvar no banco
      final nomeMarca = _marcas.firstWhere((m) => m['codigo'] == _codigoMarcaSelecionada)['nome'];

      final novoVeiculo = VeiculoModel(
        tipo: _tipoSelecionado!,
        marca: nomeMarca,
        modelo: _modeloSelecionado!,
        ano: _anoSelecionado!,
        cilindrada: _cilindradaSelecionada!,
      );

      await _veiculoRepo.insert(novoVeiculo);
      
      setState(() => _isSaving = false);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veículo salvo com sucesso!'), backgroundColor: AppColors.ok),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Abastece+', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text('Cadastre seu veículo', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(labelText: 'Tipo de Veículo', border: OutlineInputBorder()),
                value: _tipoSelecionado,
                items: _tiposVeiculo.map((t) => DropdownMenuItem(value: t, child: Text(t.toUpperCase()))).toList(),
                validator: (v) => v == null ? 'Obrigatório' : null,
                onChanged: (value) {
                  setState(() => _tipoSelecionado = value);
                  if (value != null) _carregarMarcas(value);
                },
              ),
              const SizedBox(height: 16),

              _isLoadingMarcas
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Marca', border: OutlineInputBorder()),
                      value: _codigoMarcaSelecionada,
                      items: _marcas.map((m) => DropdownMenuItem(
                        value: m['codigo'].toString(), 
                        child: Text(m['nome']),
                      )).toList(),
                      validator: (v) => v == null ? 'Obrigatório' : null,
                      onChanged: _tipoSelecionado == null ? null : (value) {
                        setState(() => _codigoMarcaSelecionada = value);
                        if (value != null) _carregarModelos(value);
                      },
                      hint: const Text('Escolha o tipo primeiro'),
                    ),
              const SizedBox(height: 16),

              _isLoadingModelos
                  ? const Center(child: CircularProgressIndicator())
                  : DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Modelo', border: OutlineInputBorder()),
                      value: _modeloSelecionado,
                      items: _modelos.map((m) => DropdownMenuItem(
                        value: m['nome'].toString(),
                        child: Text(m['nome']),
                      )).toList(),
                      validator: (v) => v == null ? 'Obrigatório' : null,
                      onChanged: _codigoMarcaSelecionada == null ? null : (value) {
                        setState(() => _modeloSelecionado = value);
                      },
                      hint: const Text('Escolha a marca primeiro'),
                    ),
              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Ano', border: OutlineInputBorder()),
                      value: _anoSelecionado,
                      items: _anos.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                      validator: (v) => v == null ? 'Obrigatório' : null,
                      onChanged: (value) => setState(() => _anoSelecionado = value),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      decoration: const InputDecoration(labelText: 'Motor (CC)', border: OutlineInputBorder()),
                      value: _cilindradaSelecionada,
                      items: _tipoSelecionado != null 
                          ? _cilindradasPorTipo[_tipoSelecionado]!.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList()
                          : [],
                      validator: (v) => v == null ? 'Obrigatório' : null,
                      onChanged: _tipoSelecionado == null ? null : (value) {
                        setState(() => _cilindradaSelecionada = value);
                      },
                      hint: const Text('Tipo?'),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.acc,
                  foregroundColor: AppColors.ink,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                onPressed: _isSaving ? null : _salvarVeiculo,
                child: _isSaving 
                  ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: AppColors.ink, strokeWidth: 2)) 
                  : const Text('Salvar Veículo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}