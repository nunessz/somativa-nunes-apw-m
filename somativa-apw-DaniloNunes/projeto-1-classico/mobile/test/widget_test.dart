import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mangeflix/main.dart';
import 'package:mangeflix/services/api_service.dart';

http.Response json(Object dados, int status) => http.Response.bytes(
  utf8.encode(jsonEncode(dados)),
  status,
  headers: {'content-type': 'application/json'},
);

Future<void> abrir(
  WidgetTester tester,
  Future<http.Response> Function(http.Request) servidor,
) => tester.pumpWidget(
  MangeFlixApp(api: ApiService(cliente: MockClient(servidor))),
);

Future<void> entrar(WidgetTester tester) async {
  await tester.enterText(find.byKey(const Key('usuario')), 'ana');
  await tester.enterText(find.byKey(const Key('senha')), 'Filmes#2026');
  await tester.tap(find.text('Entrar'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login leva ao catálogo com os dados do filme', (tester) async {
    await abrir(tester, (req) async {
      if (req.url.path.endsWith('/token/')) return json({'access': 'abc'}, 200);
      expect(req.headers['Authorization'], 'Bearer abc');
      return json([
        {
          'id': 1,
          'titulo': 'Ponyo',
          'ano_lancamento': 2006,
          'duracao': '2.3 horas',
          'nota': '3.0',
          'imagem': null,
        },
      ], 200);
    });
    await entrar(tester);
    for (final texto in ['Ponyo', '2006', '2.3 horas', '3.0']) {
      expect(find.text(texto), findsOneWidget);
    }
    await tester.tap(find.byTooltip('Sair'));
    await tester.pumpAndSettle();
    expect(find.text('Entrar'), findsOneWidget);
  });

  testWidgets('detalhes mostram a sinopse e favoritam o filme', (tester) async {
    final chamadas = <String>[];
    await abrir(tester, (req) async {
      chamadas.add('${req.method} ${req.url.path}');
      if (req.url.path.endsWith('/token/')) return json({'access': 'abc'}, 200);
      if (req.method == 'POST') {
        expect(jsonDecode(req.body), {'filme_id': 7});
        expect(req.headers['Authorization'], 'Bearer abc');
        return json({'id': 99}, 201);
      }
      if (req.method == 'DELETE') return http.Response('', 204);
      return json([
        {
          'id': 7,
          'titulo': 'Matrix',
          'sinopse': 'Um hacker descobre a verdade.',
          'genero': 'Ficção Científica',
          'ano_lancamento': 1999,
          'duracao': '2h 16min',
          'nota': '4.7',
          'imagem': null,
          'favorito_id': null,
        },
      ], 200);
    });
    await entrar(tester);

    await tester.tap(find.text('Matrix'));
    await tester.pumpAndSettle();
    expect(find.text('Um hacker descobre a verdade.'), findsOneWidget);
    expect(find.text('Ficção Científica'), findsOneWidget);

    await tester.tap(find.text('Adicionar aos favoritos'));
    await tester.pumpAndSettle();
    expect(chamadas, contains('POST /api/favoritos/'));
    expect(find.text('Remover dos favoritos'), findsOneWidget);
    expect(find.text('Adicionado aos favoritos.'), findsOneWidget);

    // A lista também mostra o filme como favorito.
    await tester.tap(find.byTooltip('Voltar'));
    await tester.pumpAndSettle();
    expect(find.text('Favoritos (1)'), findsOneWidget);
    await tester.tap(find.text('Favoritos (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Matrix'), findsOneWidget);

    await tester.tap(find.text('Matrix'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remover dos favoritos'));
    await tester.pumpAndSettle();
    expect(chamadas, contains('DELETE /api/favoritos/99/'));
    expect(find.text('Adicionar aos favoritos'), findsOneWidget);
  });

  testWidgets('mostra erro de credenciais inválidas', (tester) async {
    await abrir(tester, (_) async => json({'detail': 'x'}, 401));
    await entrar(tester);
    expect(find.text('Usuário ou senha inválidos.'), findsOneWidget);
  });

  testWidgets('mostra erro de comunicação', (tester) async {
    await abrir(tester, (_) async => throw http.ClientException('offline'));
    await entrar(tester);
    expect(find.textContaining('Não foi possível conectar'), findsOneWidget);
  });

  testWidgets('valida campos vazios sem chamar a API', (tester) async {
    await abrir(tester, (_) async => fail('não deveria chamar a API'));
    await tester.tap(find.text('Entrar'));
    await tester.pump();
    expect(find.text('Informe seu usuário.'), findsOneWidget);
  });

  testWidgets('cadastro envia POST e volta ao login', (tester) async {
    late Map<String, dynamic> enviado;
    await abrir(tester, (req) async {
      expect(req.url.path, endsWith('/usuarios/cadastro/'));
      enviado = jsonDecode(req.body) as Map<String, dynamic>;
      return json({'mensagem': 'ok'}, 201);
    });
    await tester.tap(find.text('Não tem conta? Cadastre-se'));
    await tester.pumpAndSettle();
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(0), 'ana');
    await tester.enterText(campos.at(1), 'ana@teste.com');
    await tester.enterText(campos.at(2), 'Filmes#2026');
    await tester.enterText(campos.at(3), 'Filmes#2026');
    await tester.ensureVisible(find.text('Cadastrar'));
    await tester.tap(find.text('Cadastrar'));
    await tester.pumpAndSettle();
    expect(enviado['usuario'], 'ana');
    expect(find.text('Entrar'), findsOneWidget);
    expect(find.textContaining('Conta criada'), findsOneWidget);
  });
}
