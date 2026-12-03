import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import '../tema.dart';
import '../widgets/auth_layout.dart';
import '../widgets/filme_card.dart';
import 'filme_detalhe_screen.dart';
import 'login_screen.dart';

class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen> {
  List<Filme> _filmes = [];
  bool _carregando = true;
  bool _soFavoritos = false;
  String? _erro;

  List<Filme> get _visiveis =>
      _soFavoritos ? _filmes.where((f) => f.favorito).toList() : _filmes;

  // Os filmes são sempre buscados na API quando a tela é aberta.
  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar({bool mostrarCarregando = true}) async {
    setState(() {
      _carregando = mostrarCarregando;
      _erro = null;
    });
    try {
      final filmes = await widget.api.listarFilmes();
      if (mounted) setState(() => _filmes = filmes);
    } on ApiException catch (erro) {
      if (!mounted) return;
      if (erro.sessaoExpirada) {
        mostrarMensagem(context, erro.mensagem, erro: true);
        _sair();
        return;
      }
      setState(() => _erro = erro.mensagem);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _atualizar(Filme filme) {
    setState(() {
      _filmes = [for (final f in _filmes) f.id == filme.id ? filme : f];
    });
  }

  void _abrir(Filme filme) {
    Navigator.push(
      context,
      FilmeDetalheScreen.rota(
        FilmeDetalheScreen(
          api: widget.api,
          filme: filme,
          aoAlterar: _atualizar,
          aoExpirarSessao: _sair,
        ),
      ),
    );
  }

  void _sair() {
    widget.api.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute<void>(builder: (_) => LoginScreen(api: widget.api)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalFavoritos = _filmes.where((f) => f.favorito).length;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'MangeFlix',
          style: TextStyle(color: Cores.primaria, fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: _sair,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                const ButtonSegment(
                  value: false,
                  icon: Icon(Icons.movie_outlined),
                  label: Text('Todos'),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.favorite_border),
                  label: Text('Favoritos ($totalFavoritos)'),
                ),
              ],
              selected: {_soFavoritos},
              onSelectionChanged: (valor) =>
                  setState(() => _soFavoritos = valor.first),
            ),
          ),
        ),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: KeyedSubtree(
          key: ValueKey('$_carregando-$_erro-$_soFavoritos'),
          child: _conteudo(),
        ),
      ),
    );
  }

  Widget _conteudo() {
    if (_carregando) return const _ListaCarregando();
    if (_erro != null) {
      return _Aviso(
        icone: Icons.cloud_off,
        cor: Cores.erro,
        texto: _erro!,
        acao: OutlinedButton(
          onPressed: _carregar,
          child: const Text('Tentar de novo'),
        ),
      );
    }
    final filmes = _visiveis;
    if (filmes.isEmpty) {
      return _Aviso(
        icone: _soFavoritos ? Icons.favorite_border : Icons.movie_outlined,
        cor: Cores.textoSuave,
        texto: _soFavoritos
            ? 'Você ainda não tem favoritos.\nToque em um filme para adicionar.'
            : 'Nenhum filme cadastrado.',
      );
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: RefreshIndicator(
          onRefresh: () => _carregar(mostrarCarregando: false),
          child: ListView.builder(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.all(12),
            itemCount: filmes.length,
            itemBuilder: (_, indice) => _Entrada(
              indice: indice,
              child: FilmeCard(
                key: ValueKey(filmes[indice].id),
                filme: filmes[indice],
                aoTocar: () => _abrir(filmes[indice]),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Os cards entram um após o outro, deslizando de baixo.
class _Entrada extends StatelessWidget {
  const _Entrada({required this.indice, required this.child});

  final int indice;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final atraso = (indice.clamp(0, 6) * 70).toDouble();
    const duracao = 350.0;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: (atraso + duracao).round()),
      builder: (_, valor, filho) {
        final t = Curves.easeOutCubic.transform(
          ((valor * (atraso + duracao) - atraso) / duracao).clamp(0, 1),
        );
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 30 * (1 - t)),
            child: filho,
          ),
        );
      },
      child: child,
    );
  }
}

/// Cards "fantasma" que pulsam enquanto a API responde.
class _ListaCarregando extends StatefulWidget {
  const _ListaCarregando();

  @override
  State<_ListaCarregando> createState() => _ListaCarregandoState();
}

class _ListaCarregandoState extends State<_ListaCarregando>
    with SingleTickerProviderStateMixin {
  late final _pulso = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulso.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Carregando filmes',
      child: Column(
        children: [
          const LinearProgressIndicator(minHeight: 3),
          Expanded(
            child: FadeTransition(
              opacity: Tween(begin: 0.45, end: 1.0).animate(_pulso),
              child: ListView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                itemCount: 5,
                itemBuilder: (_, _) => const _CardFantasma(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CardFantasma extends StatelessWidget {
  const _CardFantasma();

  @override
  Widget build(BuildContext context) {
    Widget barra(double largura) => Container(
      width: largura,
      height: 14,
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFE4E6EF),
        borderRadius: BorderRadius.circular(6),
      ),
    );
    return Container(
      height: 156,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 92,
            decoration: BoxDecoration(
              color: const Color(0xFFE4E6EF),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [barra(150), barra(80), barra(180)],
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  const _Aviso({
    required this.icone,
    required this.cor,
    required this.texto,
    this.acao,
  });

  final IconData icone;
  final Color cor;
  final String texto;
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 48, color: cor),
            const SizedBox(height: 12),
            Text(texto, textAlign: TextAlign.center),
            if (acao != null) ...[const SizedBox(height: 12), acao!],
          ],
        ),
      ),
    );
  }
}
