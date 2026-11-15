import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';

/// Cartão de indicador (KPI) do dashboard.
/// Use [destacado] para o cartão principal (fundo azul-escuro).
class KpiCard extends StatelessWidget {
  final String titulo;
  final String valor;
  final bool destacado;

  const KpiCard({
    super.key,
    required this.titulo,
    required this.valor,
    this.destacado = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: destacado ? AppColors.head : AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: destacado ? AppColors.head : AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            titulo,
            style: TextStyle(
              color: destacado ? Colors.white70 : AppColors.mut,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          // FittedBox evita overflow quando o valor é longo (ex.: R$ 1.234,56)
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              valor,
              style: TextStyle(
                color: destacado ? Colors.white : AppColors.ink,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}