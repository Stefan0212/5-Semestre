import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';
import '../../data/repositories/veiculo_repository.dart';
import 'abastecimento_screen.dart';
import 'dashboard_screen.dart';
import 'veiculo_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  static const int _abaDashboard = 1;

  final VeiculoRepository _veiculoRepo = VeiculoRepository();

  int _currentIndex = 0;
  int? _veiculoId;

  // Muda a cada vez que o dashboard precisa recarregar os dados.
  // Como ele faz parte da `key` do DashboardScreen, o Flutter recria a tela
  // (e o initState busca tudo de novo no banco).
  int _dashboardVersion = 0;

  @override
  void initState() {
    super.initState();
    _verificarVeiculo();
  }

  // Verifica se há um veículo cadastrado para habilitar o botão "Abastecer".
  Future<void> _verificarVeiculo() async {
    final veiculo = await _veiculoRepo.getVeiculo();
    if (!mounted) return;
    setState(() => _veiculoId = veiculo?.id);
  }

  Future<void> _abrirNovoAbastecimento() async {
    final veiculoId = _veiculoId;
    if (veiculoId == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AbastecimentoScreen(veiculoId: veiculoId),
      ),
    );

    // Ao voltar: atualiza o estado do veículo e força o dashboard a recarregar.
    if (!mounted) return;
    await _verificarVeiculo();
    if (!mounted) return;
    setState(() => _dashboardVersion++);
  }

  void _onTapAba(int index) {
    setState(() {
      _currentIndex = index;
      // Ao abrir o dashboard, recarrega para refletir o que mudou na outra aba
      // (veículo cadastrado, por exemplo).
      if (index == _abaDashboard) _dashboardVersion++;
    });
    _verificarVeiculo();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          const VeiculoScreen(),
          DashboardScreen(key: ValueKey(_dashboardVersion)),
        ],
      ),
      floatingActionButton: _veiculoId != null
          ? FloatingActionButton.extended(
              onPressed: _abrirNovoAbastecimento,
              backgroundColor: AppColors.head,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.local_gas_station),
              label: const Text('Abastecer', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onTapAba,
        backgroundColor: AppColors.card,
        selectedItemColor: AppColors.head,
        unselectedItemColor: AppColors.mut,
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.directions_car),
            label: 'Veículo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Dashboard',
          ),
        ],
      ),
    );
  }
}