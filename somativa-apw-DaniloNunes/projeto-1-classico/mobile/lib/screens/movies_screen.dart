import 'package:flutter/material.dart';

import '../models/filme.dart';
import '../services/api_service.dart';
import '../tema.dart';
import '../widgets/auth_layout.dart';
import '../widgets/filme_card.dart';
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
  String? _erro;

  // Os filmes são sempre buscados na API quando a tela é aberta.
  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _carregando = true;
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

  void _sair() {
    widget.api.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => LoginScreen(api: widget.api)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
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
      ),
      body: _conteudo(),
    );
  }

  Widget _conteudo() {
    if (_carregando) return const Center(child: CircularProgressIndicator());
    if (_erro != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off, size: 48, color: Cores.erro),
              const SizedBox(height: 12),
              Text(_erro!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _carregar,
                child: const Text('Tentar de novo'),
              ),
            ],
          ),
        ),
      );
    }
    if (_filmes.isEmpty) {
      return const Center(child: Text('Nenhum filme cadastrado.'));
    }
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: RefreshIndicator(
          onRefresh: _carregar,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: _filmes.length,
            itemBuilder: (_, indice) => FilmeCard(filme: _filmes[indice]),
          ),
        ),
      ),
    );
  }
}
