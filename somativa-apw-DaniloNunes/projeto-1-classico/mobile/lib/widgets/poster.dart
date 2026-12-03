import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../tema.dart';

/// Pôster do filme. O Hero faz a imagem "voar" da lista para os detalhes.
class Poster extends StatelessWidget {
  const Poster({super.key, required this.filme, this.raio = 0});

  final Filme filme;
  final double raio;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'poster-${filme.id}',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(raio),
        child: filme.imagem == null ? _semImagem() : _imagem(),
      ),
    );
  }

  Widget _imagem() {
    return Image.network(
      filme.imagem!,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      semanticLabel: 'Pôster de ${filme.titulo}',
      // Aparece suavemente quando termina de baixar.
      frameBuilder: (_, imagem, quadro, sincrono) {
        if (sincrono) return imagem;
        return AnimatedOpacity(
          opacity: quadro == null ? 0 : 1,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOut,
          child: imagem,
        );
      },
      errorBuilder: (_, _, _) => _semImagem(),
    );
  }

  Widget _semImagem() {
    return ColoredBox(
      color: const Color(0xFFDFE2F0),
      child: Center(
        child: Text(
          filme.titulo.substring(0, 1),
          style: const TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            color: Cores.primaria,
          ),
        ),
      ),
    );
  }
}
