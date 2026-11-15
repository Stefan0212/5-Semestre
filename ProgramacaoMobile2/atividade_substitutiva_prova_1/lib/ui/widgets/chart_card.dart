import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';

/// Cartão que envolve um gráfico, com título e legenda opcional.
class ChartCard extends StatelessWidget {
  final String titulo;
  final Widget grafico;
  final String? legenda;
  final double altura;

  const ChartCard({
    super.key,
    required this.titulo,
    required this.grafico,
    this.legenda,
    this.altura = 220,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          SizedBox(height: altura, child: grafico),
          if (legenda != null) ...[
            const SizedBox(height: 10),
            Text(legenda!, style: const TextStyle(fontSize: 12, color: AppColors.mut)),
          ],
        ],
      ),
    );
  }
}