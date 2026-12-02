import 'package:flutter/material.dart';

import '../services/api_service.dart';
import '../widgets/auth_layout.dart';

class CadastroScreen extends StatefulWidget {
  const CadastroScreen({super.key, required this.api});

  final ApiService api;

  @override
  State<CadastroScreen> createState() => _CadastroScreenState();
}

class _CadastroScreenState extends State<CadastroScreen> {
  final _formulario = GlobalKey<FormState>();
  final _usuario = TextEditingController();
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmarSenha = TextEditingController();
  bool _carregando = false;

  @override
  void dispose() {
    _usuario.dispose();
    _email.dispose();
    _senha.dispose();
    _confirmarSenha.dispose();
    super.dispose();
  }

  Future<void> _cadastrar() async {
    if (!_formulario.currentState!.validate()) return;
    setState(() => _carregando = true);
    try {
      await widget.api.cadastrar(
        usuario: _usuario.text.trim(),
        email: _email.text.trim(),
        senha: _senha.text,
        confirmarSenha: _confirmarSenha.text,
      );
      if (!mounted) return;
      mostrarMensagem(
        context,
        'Conta criada com sucesso! Entre com seus dados.',
      );
      Navigator.pop(context);
    } on ApiException catch (erro) {
      if (mounted) mostrarMensagem(context, erro.mensagem, erro: true);
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      subtitulo: 'Crie sua conta gratuita.',
      child: Form(
        key: _formulario,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _usuario,
              decoration: const InputDecoration(labelText: 'Usuário'),
              validator: (valor) =>
                  RegExp(r'^[\w.@+-]+$').hasMatch(valor!.trim())
                  ? null
                  : 'Use letras, números e . @ + - _ (sem espaços).',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-mail'),
              validator: (valor) =>
                  RegExp(r'^\S+@\S+\.\S+$').hasMatch(valor!.trim())
                  ? null
                  : 'Informe um e-mail válido.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _senha,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Senha'),
              validator: (valor) => valor!.length >= 8
                  ? null
                  : 'A senha deve ter pelo menos 8 caracteres.',
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _confirmarSenha,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Confirmar senha'),
              validator: (valor) =>
                  valor == _senha.text ? null : 'As senhas não conferem.',
            ),
            const SizedBox(height: 24),
            BotaoEnviar(
              texto: 'Cadastrar',
              carregando: _carregando,
              onPressed: _cadastrar,
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Já tem conta? Entrar'),
            ),
          ],
        ),
      ),
    );
  }
}
