import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../widgets/auth_layout.dart';
import 'cadastro_screen.dart';
import 'movies_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formulario = GlobalKey<FormState>();
  final _usuario = TextEditingController();
  final _senha = TextEditingController();
  bool _carregando = false;

  @override
  void dispose() {
    _usuario.dispose();
    _senha.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _carregando = true);
    try {
      await widget.api.login(_usuario.text.trim(), _senha.text);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => MoviesScreen(api: widget.api)),
      );
    } on ApiException catch (erro) {
      if (mounted) mostrarMensagem(context, erro.mensagem, erro: true);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      subtitulo: 'Entre para ver o catálogo de filmes.',
      child: Form(
        key: _formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              key: const Key('usuario'),
              controller: _usuario,
              decoration: const InputDecoration(labelText: 'Usuário ou e-mail'),
              validator: (valor) =>
                  valor!.trim().isEmpty ? 'Informe seu usuário.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('senha'),
              controller: _senha,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Senha'),
              onFieldSubmitted: (_) => _entrar(),
              validator: (valor) =>
                  valor!.isEmpty ? 'Informe sua senha.' : null,
            ),
            const SizedBox(height: 24),
            BotaoEnviar(
              texto: 'Entrar',
              carregando: _carregando,
              onPressed: _entrar,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => CadastroScreen(api: widget.api),
                ),
              ),
              child: const Text('Não tem conta? Cadastre-se'),
            ),
          ],
        ),
      ),
    );
  }
}
