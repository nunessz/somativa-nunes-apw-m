import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../tema.dart';
import 'poster.dart';

class FilmeCard extends StatefulWidget {
  const FilmeCard({super.key, required this.filme, this.aoTocar});

  final Filme filme;
  final VoidCallback? aoTocar;

  @override
  State<FilmeCard> createState() => _FilmeCardState();
}

class _FilmeCardState extends State<FilmeCard> {
  bool _pressionado = false;

  @override
  Widget build(BuildContext context) {
    final filme = widget.filme;
    // Encolhe um pouco enquanto o dedo está no card.
    return AnimatedScale(
      scale: _pressionado ? 0.97 : 1,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: filme.favorito ? Cores.favorito : Colors.transparent,
            width: 1.5,
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x14000000),
              blurRadius: 12,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: widget.aoTocar,
            onHighlightChanged: (valor) => setState(() => _pressionado = valor),
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
                    height: 136,
                    child: Poster(filme: filme, raio: 10),
                  ),
                  const SizedBox(width: 14),
                  Expanded(child: _informacoes(filme)),
                  const Icon(Icons.chevron_right, color: Cores.textoSuave),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _informacoes(Filme filme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                filme.titulo,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              transitionBuilder: (filho, animacao) =>
                  ScaleTransition(scale: animacao, child: filho),
              child: filme.favorito
                  ? const Icon(
                      Icons.favorite,
                      key: ValueKey(true),
                      color: Cores.favorito,
                      size: 20,
                      semanticLabel: 'Favorito',
                    )
                  : const SizedBox(key: ValueKey(false)),
            ),
          ],
        ),
        if (filme.genero.isNotEmpty) ...[
          const SizedBox(height: 6),
          EtiquetaGenero(genero: filme.genero),
        ],
        const SizedBox(height: 10),
        Wrap(
          spacing: 14,
          runSpacing: 6,
          children: [
            if (filme.duracao.isNotEmpty) Info(Icons.schedule, filme.duracao),
            Info(Icons.calendar_today, '${filme.ano}'),
            if (filme.nota != null)
              Info(Icons.star, filme.nota!, cor: Cores.favorito),
          ],
        ),
      ],
    );
  }
}

class EtiquetaGenero extends StatelessWidget {
  const EtiquetaGenero({super.key, required this.genero});

  final String genero;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFFEEF0FF),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        genero,
        style: const TextStyle(
          color: Cores.primaria,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class Info extends StatelessWidget {
  const Info(this.icone, this.texto, {super.key, this.cor = Cores.textoSuave});

  final IconData icone;
  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) {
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
