import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../tema.dart';

class FilmeCard extends StatelessWidget {
  const FilmeCard({super.key, required this.filme});

  final Filme filme;

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          SizedBox(width: 96, height: 140, child: _poster()),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    filme.titulo,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 14,
                    runSpacing: 6,
                    children: [
                      if (filme.duracao.isNotEmpty)
                        _info(Icons.schedule, filme.duracao),
                      _info(Icons.calendar_today, '${filme.ano}'),
                      if (filme.nota != null)
                        _info(Icons.star, filme.nota!, cor: Cores.favorito),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _poster() {
    final semImagem = ColoredBox(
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
    if (filme.imagem == null) return semImagem;
    return Image.network(
      filme.imagem!,
      fit: BoxFit.cover,
      semanticLabel: 'Pôster de ${filme.titulo}',
      errorBuilder: (_, _, _) => semImagem,
    );
  }

  Widget _info(IconData icone, String texto, {Color cor = Cores.textoSuave}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icone, size: 16, color: cor),
        const SizedBox(width: 4),
        Text(texto, style: const TextStyle(color: Cores.textoSuave)),
      ],
    );
  }
}
