import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import '../tema.dart';
import '../widgets/auth_layout.dart';
import '../widgets/filme_card.dart';
import '../widgets/poster.dart';

/// Detalhes do filme, com o botão de adicionar/remover dos favoritos.
class FilmeDetalheScreen extends StatefulWidget {
  const FilmeDetalheScreen({
    super.key,
    required this.api,
    required this.filme,
    required this.aoAlterar,
    required this.aoExpirarSessao,
  });

  final ApiService api;
  final Filme filme;

  /// Avisa a lista que o filme mudou (favoritado ou não).
  final ValueChanged<Filme> aoAlterar;
  final VoidCallback aoExpirarSessao;

  /// Transição suave: a tela sobe um pouco enquanto aparece.
  static Route<void> rota(FilmeDetalheScreen tela) {
    return PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 400),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (_, _, _) => tela,
      transitionsBuilder: (_, animacao, _, filho) {
        final curva = CurvedAnimation(
          parent: animacao,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curva,
          child: SlideTransition(
            position: Tween(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curva),
            child: filho,
          ),
        );
      },
    );
  }

  @override
  State<FilmeDetalheScreen> createState() => _FilmeDetalheScreenState();
}

class _FilmeDetalheScreenState extends State<FilmeDetalheScreen> {
  late Filme _filme = widget.filme;
  bool _salvando = false;

  Future<void> _alternarFavorito() async {
    setState(() => _salvando = true);
    try {
      final Filme atualizado;
      if (_filme.favorito) {
        await widget.api.desfavoritar(_filme.favoritoId!);
        atualizado = _filme.comFavorito(null);
      } else {
        atualizado = _filme.comFavorito(await widget.api.favoritar(_filme.id));
      }
      if (!mounted) return;
      setState(() => _filme = atualizado);
      widget.aoAlterar(atualizado);
      mostrarMensagem(
        context,
        atualizado.favorito
            ? 'Adicionado aos favoritos.'
            : 'Removido dos favoritos.',
      );
    } on ApiException catch (erro) {
      if (!mounted) return;
      mostrarMensagem(context, erro.mensagem, erro: true);
      if (erro.sessaoExpirada) widget.aoExpirarSessao();
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final altura = MediaQuery.sizeOf(context).height;
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverAppBar(
            expandedHeight: (altura * 0.55).clamp(300, 520),
            pinned: true,
            stretch: true,
            backgroundColor: Cores.primaria,
            foregroundColor: Colors.white,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: IconButton.filled(
                tooltip: 'Voltar',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black38,
                  foregroundColor: Colors.white,
                ),
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              stretchModes: const [StretchMode.zoomBackground],
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Poster(filme: _filme),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.5, 1],
                        colors: [Colors.transparent, Color(0xCC000000)],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(child: _conteudo()),
        ],
      ),
      bottomNavigationBar: _botaoFavorito(),
    );
  }

  Widget _conteudo() {
    return _Surgir(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _filme.titulo,
              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 16,
              runSpacing: 10,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (_filme.genero.isNotEmpty)
                  EtiquetaGenero(genero: _filme.genero),
                if (_filme.duracao.isNotEmpty)
                  Info(Icons.schedule, _filme.duracao),
                Info(Icons.calendar_today, '${_filme.ano}'),
                if (_filme.nota != null)
                  Info(Icons.star, _filme.nota!, cor: Cores.favorito),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Sinopse',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              _filme.sinopse.isEmpty
                  ? 'Este filme ainda não tem sinopse.'
                  : _filme.sinopse,
              style: const TextStyle(
                fontSize: 15,
                height: 1.55,
                color: Color(0xFF3F4555),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _botaoFavorito() {
    final favorito = _filme.favorito;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: FilledButton.icon(
        key: const Key('botao-favorito'),
        style: FilledButton.styleFrom(
          backgroundColor: favorito ? const Color(0xFFFFF7E6) : Cores.primaria,
          foregroundColor: favorito ? const Color(0xFF92400E) : Colors.white,
          side: favorito ? const BorderSide(color: Cores.favorito) : null,
        ),
        onPressed: _salvando ? null : _alternarFavorito,
        icon: AnimatedSwitcher(
          duration: const Duration(milliseconds: 250),
          transitionBuilder: (filho, animacao) =>
              ScaleTransition(scale: animacao, child: filho),
          child: _salvando
              ? const SizedBox(
                  key: ValueKey('carregando'),
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  favorito ? Icons.favorite : Icons.favorite_border,
                  key: ValueKey(favorito),
                ),
        ),
        label: Text(
          favorito ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
        ),
      ),
    );
  }
}

/// Faz o conteúdo aparecer deslizando de baixo para cima.
class _Surgir extends StatelessWidget {
  const _Surgir({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
      builder: (_, valor, filho) => Opacity(
        opacity: valor,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - valor)),
          child: filho,
        ),
      ),
      child: child,
    );
  }
}
