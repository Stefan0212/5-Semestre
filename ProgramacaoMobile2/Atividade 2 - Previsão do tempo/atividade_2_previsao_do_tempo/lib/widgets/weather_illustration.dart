import 'package:flutter/material.dart';
import '../utils/condicoes_tempo.dart';

class WeatherIllustration extends StatelessWidget {
  final String sigla;
  final double size;

  const WeatherIllustration({
    super.key,
    required this.sigla,
    this.size = 56,
  });

  @override
  Widget build(BuildContext context) {
    final info = CondicoesTempo.obterInfo(sigla);

    switch (info.categoria) {
      case CategoriaClima.sol:
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: size * 0.72,
                height: size * 0.72,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.35),
                      blurRadius: size * 0.22,
                      spreadRadius: size * 0.04,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.wb_sunny_rounded,
                size: size * 0.88,
                color: const Color(0xFFF59E0B),
              ),
            ],
          ),
        );

      case CategoriaClima.parcialmenteNublado:
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: size * 0.04,
                left: size * 0.06,
                child: Icon(
                  Icons.wb_sunny_rounded,
                  size: size * 0.62,
                  color: const Color(0xFFF59E0B),
                ),
              ),
              Positioned(
                bottom: size * 0.04,
                right: size * 0.04,
                child: Icon(
                  Icons.cloud_rounded,
                  size: size * 0.72,
                  color: const Color(0xFF60A5FA),
                ),
              ),
            ],
          ),
        );

      case CategoriaClima.nublado:
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            children: [
              Positioned(
                top: size * 0.08,
                right: size * 0.06,
                child: Icon(
                  Icons.cloud_rounded,
                  size: size * 0.62,
                  color: const Color(0xFF94A3B8),
                ),
              ),
              Positioned(
                bottom: size * 0.06,
                left: size * 0.06,
                child: Icon(
                  Icons.cloud_rounded,
                  size: size * 0.75,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        );

      case CategoriaClima.chuvaLeve:
      case CategoriaClima.chuvaForte:
        final isForte = info.categoria == CategoriaClima.chuvaForte;
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (!isForte)
                Positioned(
                  top: size * 0.04,
                  left: size * 0.08,
                  child: Icon(
                    Icons.wb_sunny_rounded,
                    size: size * 0.48,
                    color: const Color(0xFFFBBF24),
                  ),
                ),
              Positioned(
                top: size * 0.06,
                child: Icon(
                  Icons.cloud_rounded,
                  size: size * 0.72,
                  color: isForte
                      ? const Color(0xFF475569)
                      : const Color(0xFF60A5FA),
                ),
              ),
              Positioned(
                bottom: size * 0.02,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.water_drop_rounded,
                      size: size * 0.24,
                      color: const Color(0xFF2563EB),
                    ),
                    SizedBox(width: size * 0.04),
                    Icon(
                      Icons.water_drop_rounded,
                      size: size * 0.28,
                      color: const Color(0xFF0862D5),
                    ),
                    if (isForte) ...[
                      SizedBox(width: size * 0.04),
                      Icon(
                        Icons.water_drop_rounded,
                        size: size * 0.24,
                        color: const Color(0xFF2563EB),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );

      case CategoriaClima.tempestade:
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: size * 0.04,
                child: Icon(
                  Icons.cloud_rounded,
                  size: size * 0.74,
                  color: const Color(0xFF334155),
                ),
              ),
              Positioned(
                bottom: 0,
                child: Icon(
                  Icons.bolt_rounded,
                  size: size * 0.50,
                  color: const Color(0xFFF59E0B),
                ),
              ),
            ],
          ),
        );

      case CategoriaClima.frioNevoeiro:
        return SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Icon(
              info.icone,
              size: size * 0.80,
              color: info.corIcone,
            ),
          ),
        );

      case CategoriaClima.indefinido:
        return SizedBox(
          width: size,
          height: size,
          child: Center(
            child: Icon(
              Icons.cloud_queue_rounded,
              size: size * 0.78,
              color: const Color(0xFF94A3B8),
            ),
          ),
        );
    }
  }
}

