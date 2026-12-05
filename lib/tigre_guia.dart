import 'dart:math' show Random;

import 'package:flutter/material.dart';

import 'tema.dart';

/// Frases del tigre guía. Puedes cambiarlas a tu gusto.
class MensajesTigre {
  static final _azar = Random();

  static const aciertos = [
    '¡Buen trabajo!',
    '¡Eso es! Vas muy bien',
    '¡Exacto! Sigue así',
    '¡Correcto! Lo estás entendiendo',
    '¡Rugido de victoria!',
  ];

  static const fallos = [
    '¡Casi! Lee la explicación y seguimos',
    'No pasa nada, así se aprende',
    'Buen intento. Ahora ya lo sabes',
    'Los errores también enseñan',
  ];

  static const perfecto = [
    '¡Lección completada sin fallar! Eres un crack',
    '¡Perfecto! Estoy orgulloso de ti',
    '¡Lo lograste! Vamos por la siguiente',
  ];

  static const parcial = [
    '¡Ya casi! Repite la lección y la completas',
    'Vas bien. Un intento más y lo logras',
    'Repasa la explicación y vuelve a intentarlo',
  ];

  static String uno(List<String> frases) =>
      frases[_azar.nextInt(frases.length)];
}

/// El tigre con un globo de diálogo.
class TigreGuia extends StatelessWidget {
  const TigreGuia({
    super.key,
    required this.mensaje,
    this.tamano = 64,
    this.color,
  });

  final String mensaje;
  final double tamano;
  final Color? color; // color del borde del globo

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      key: ValueKey(mensaje),
      tween: Tween(begin: 0.85, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.elasticOut,
      builder: (context, escala, hijo) => Transform.scale(
        scale: escala,
        alignment: Alignment.centerLeft,
        child: hijo,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(tamano * 0.25),
            child: Image.asset(
              'assets/logo_tigre.png',
              width: tamano,
              height: tamano,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: Marca.superficie,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: color ?? Marca.celeste),
              ),
              child: Text(
                mensaje,
                style: const TextStyle(fontSize: 15, height: 1.3),
              ),
            ),
          ),
        ],
      ),
    );
  }
}