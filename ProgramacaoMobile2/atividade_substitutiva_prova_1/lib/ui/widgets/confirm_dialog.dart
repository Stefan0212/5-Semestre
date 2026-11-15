import 'package:flutter/material.dart';
import '../../core/constants/app_color.dart';

/// Diálogo de confirmação reutilizável. Retorna true se o usuário confirmar.
///
/// Exemplo (exclusão do veículo):
/// final ok = await showConfirmDialog(
///   context,
///   titulo: 'Excluir veículo?',
///   mensagem: 'Os abastecimentos deste veículo também serão removidos.',
///   textoConfirmar: 'Excluir',
///   destrutivo: true,
/// );
Future<bool> showConfirmDialog(
  BuildContext context, {
  required String titulo,
  required String mensagem,
  String textoConfirmar = 'Confirmar',
  String textoCancelar = 'Cancelar',
  bool destrutivo = false,
}) async {
  final resultado = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
      content: Text(mensagem),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(textoCancelar),
        ),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          style: TextButton.styleFrom(
            foregroundColor: destrutivo ? AppColors.bad : AppColors.head,
          ),
          child: Text(textoConfirmar, style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    ),
  );
  return resultado ?? false;
}