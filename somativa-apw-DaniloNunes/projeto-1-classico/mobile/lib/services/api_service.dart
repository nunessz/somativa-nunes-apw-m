import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/filme.dart';

/// Erro com mensagem pronta para ser exibida ao usuário.
class ApiException implements Exception {
  const ApiException(this.mensagem, {this.sessaoExpirada = false});

  final String mensagem;
  final bool sessaoExpirada;
}

class ApiService {
  ApiService({http.Client? cliente}) : _cliente = cliente ?? http.Client();

  // Em produção: flutter build apk --dart-define=API_URL=https://<dominio>/api
  static const _urlDefinida = String.fromEnvironment('API_URL');

  // 10.0.2.2 é o endereço do computador visto pelo emulador Android.
  static const baseUrl = _urlDefinida != ''
      ? _urlDefinida
      : (kIsWeb ? 'http://127.0.0.1:8000/api' : 'http://10.0.2.2:8000/api');

  final http.Client _cliente;
  String? _token;

  Future<void> login(String usuario, String senha) async {
    final resposta = await _post('/token/', {
      'username': usuario,
      'password': senha,
    });
    if (resposta.statusCode == 401) {
      throw const ApiException('Usuário ou senha inválidos.');
    }
    _token = (_lerJson(resposta) as Map<String, dynamic>)['access'] as String;
  }

  Future<void> cadastrar({
    required String usuario,
    required String email,
    required String senha,
    required String confirmarSenha,
  }) async {
    final resposta = await _post('/usuarios/cadastro/', {
      'usuario': usuario,
      'nome': usuario,
      'email': email,
      'senha': senha,
      'confirmar_senha': confirmarSenha,
    });
    _lerJson(resposta);
  }

  Future<List<Filme>> listarFilmes() async {
    final resposta = await _autenticado(
      () => _cliente.get(Uri.parse('$baseUrl/filmes/'), headers: _cabecalhos),
    );
    final dados = _lerJson(resposta) as List<dynamic>;
    return dados
        .map((item) => Filme.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  /// POST /api/favoritos/ - devolve o id do favorito criado.
  Future<int> favoritar(int filmeId) async {
    final resposta = await _autenticado(
      () => _cliente.post(
        Uri.parse('$baseUrl/favoritos/'),
        headers: _cabecalhos,
        body: jsonEncode({'filme_id': filmeId}),
      ),
    );
    return (_lerJson(resposta) as Map<String, dynamic>)['id'] as int;
  }

  /// DELETE /api/favoritos/{id}/
  Future<void> desfavoritar(int favoritoId) async {
    final resposta = await _autenticado(
      () => _cliente.delete(
        Uri.parse('$baseUrl/favoritos/$favoritoId/'),
        headers: _cabecalhos,
      ),
    );
    // 404: o favorito já tinha sido removido (por exemplo, pelo site).
    if (resposta.statusCode != 204 && resposta.statusCode != 404) {
      _lerJson(resposta);
    }
  }

  void logout() => _token = null;

  Map<String, String> get _cabecalhos => {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer $_token',
  };

  Future<http.Response> _autenticado(
    Future<http.Response> Function() requisicao,
  ) async {
    final resposta = await _enviar(requisicao);
    if (resposta.statusCode == 401) {
      throw const ApiException(
        'Sua sessão expirou. Entre novamente.',
        sessaoExpirada: true,
      );
    }
    return resposta;
  }

  Future<http.Response> _post(String rota, Map<String, String> corpo) {
    return _enviar(
      () => _cliente.post(
        Uri.parse('$baseUrl$rota'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(corpo),
      ),
    );
  }

  Future<http.Response> _enviar(
    Future<http.Response> Function() requisicao,
  ) async {
    try {
      final resposta = await requisicao().timeout(const Duration(seconds: 15));
      debugPrint(
        '[API] ${resposta.request?.method} ${resposta.request?.url.path} -> ${resposta.statusCode}',
      );
      return resposta;
    } catch (erro) {
      debugPrint('[API] falha de comunicação: $erro');
      throw const ApiException(
        'Não foi possível conectar ao servidor. Tente novamente.',
      );
    }
  }

  /// Devolve o JSON da resposta ou lança a mensagem de erro enviada pela API.
  dynamic _lerJson(http.Response resposta) {
    dynamic dados;
    try {
      dados = jsonDecode(utf8.decode(resposta.bodyBytes));
    } on FormatException {
      throw const ApiException('O servidor enviou uma resposta inesperada.');
    }
    if (resposta.statusCode < 400) return dados;

    if (dados is Map && dados.isNotEmpty) {
      final primeiro = dados.values.first;
      throw ApiException(
        primeiro is List ? primeiro.first.toString() : primeiro.toString(),
      );
    }
    throw const ApiException('Algo deu errado. Tente novamente.');
  }
}
