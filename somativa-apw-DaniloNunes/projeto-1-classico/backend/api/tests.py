from django.contrib.auth import get_user_model
from django.core.management import call_command
from django.db import IntegrityError, transaction
from rest_framework.test import APITestCase

from .models import Favorito, Filme

User = get_user_model()
SENHA = "Filmes#2026"


def criar_filme(titulo="Filme teste"):
    return Filme.objects.create(
        titulo=titulo, sinopse="Sinopse", genero="Drama", ano_lancamento=2020, duracao="2 horas", nota="4.5"
    )


class CadastroTests(APITestCase):
    dados = {"nome": "Ana", "email": "Ana@Teste.com", "senha": SENHA, "confirmar_senha": SENHA}

    def test_cadastro_grava_senha_com_hash(self):
        resposta = self.client.post("/api/cadastro/", self.dados)
        self.assertEqual(resposta.status_code, 201)
        usuario = User.objects.get(email="ana@teste.com")
        self.assertNotEqual(usuario.password, SENHA)
        self.assertNotIn("senha", resposta.data["usuario"])

    def test_cadastro_mobile_com_nome_de_usuario(self):
        resposta = self.client.post("/api/usuarios/cadastro/", {**self.dados, "usuario": "ana"})
        self.assertEqual(resposta.status_code, 201)
        self.assertTrue(User.objects.filter(username="ana").exists())

    def test_recusa_usuario_repetido(self):
        User.objects.create_user("ana", "outra@teste.com", SENHA)
        resposta = self.client.post("/api/usuarios/cadastro/", {**self.dados, "usuario": "ANA"})
        self.assertEqual(resposta.status_code, 400)
        self.assertIn("usuario", resposta.data)

    def test_recusa_email_repetido(self):
        self.client.post("/api/cadastro/", self.dados)
        resposta = self.client.post("/api/cadastro/", self.dados)
        self.assertEqual(resposta.status_code, 400)
        self.assertIn("email", resposta.data)

    def test_recusa_senhas_diferentes_e_campos_vazios(self):
        resposta = self.client.post("/api/cadastro/", {**self.dados, "confirmar_senha": "outra"})
        self.assertIn("confirmar_senha", resposta.data)
        self.assertEqual(self.client.post("/api/cadastro/", {}).status_code, 400)


class AutenticacaoTests(APITestCase):
    def setUp(self):
        self.usuario = User.objects.create_user("ana", "ana@teste.com", SENHA)

    def test_login_web_por_email_ou_usuario(self):
        for identificador in ("ana", "ana@teste.com"):
            resposta = self.client.post("/api/login/", {"identificador": identificador, "senha": SENHA})
            self.assertEqual(resposta.status_code, 200)
            self.assertIn("access", resposta.data)

    def test_token_por_email_ou_usuario(self):
        for identificador in ("ana", "ana@teste.com"):
            resposta = self.client.post("/api/token/", {"username": identificador, "password": SENHA})
            self.assertEqual(resposta.status_code, 200)
            self.assertIn("access", resposta.data)

    def test_credenciais_invalidas(self):
        self.assertEqual(
            self.client.post("/api/login/", {"identificador": "ana", "senha": "x"}).status_code, 400
        )
        self.assertEqual(
            self.client.post("/api/token/", {"username": "ana", "password": "x"}).status_code, 401
        )

    def test_rotas_protegidas_exigem_token(self):
        for rota in ("/api/filmes/", "/api/favoritos/"):
            self.assertEqual(self.client.get(rota).status_code, 401)

    def test_token_da_acesso_aos_filmes(self):
        criar_filme()
        token = self.client.post("/api/token/", {"username": "ana", "password": SENHA}).data["access"]
        resposta = self.client.get("/api/filmes/", HTTP_AUTHORIZATION=f"Bearer {token}")
        self.assertEqual(resposta.status_code, 200)
        filme = resposta.data[0]
        self.assertEqual((filme["duracao"], str(filme["nota"])), ("2 horas", "4.5"))


class FavoritosTests(APITestCase):
    def setUp(self):
        self.ana = User.objects.create_user("ana", "ana@teste.com", SENHA)
        self.bia = User.objects.create_user("bia", "bia@teste.com", SENHA)
        self.filme = criar_filme()
        self.client.force_authenticate(self.ana)

    def test_adiciona_lista_e_remove(self):
        favorito = self.client.post("/api/favoritos/", {"filme_id": self.filme.id})
        self.assertEqual(favorito.status_code, 201)
        self.assertEqual(len(self.client.get("/api/favoritos/").data), 1)
        self.assertEqual(self.client.get("/api/filmes/").data[0]["favorito_id"], favorito.data["id"])
        self.assertEqual(self.client.delete(f"/api/favoritos/{favorito.data['id']}/").status_code, 204)
        self.assertFalse(Favorito.objects.exists())

    def test_nao_duplica(self):
        self.client.post("/api/favoritos/", {"filme_id": self.filme.id})
        self.assertEqual(self.client.post("/api/favoritos/", {"filme_id": self.filme.id}).status_code, 400)
        with self.assertRaises(IntegrityError), transaction.atomic():
            Favorito.objects.create(usuario=self.ana, filme=self.filme)

    def test_usuario_vem_do_token(self):
        self.client.post("/api/favoritos/", {"filme_id": self.filme.id, "usuario": self.bia.id})
        self.assertEqual(Favorito.objects.get().usuario, self.ana)

    def test_nao_acessa_favorito_de_outro_usuario(self):
        da_bia = Favorito.objects.create(usuario=self.bia, filme=self.filme)
        self.assertEqual(self.client.get("/api/favoritos/").data, [])
        self.assertEqual(self.client.delete(f"/api/favoritos/{da_bia.id}/").status_code, 404)


class ImportacaoTests(APITestCase):
    def test_importa_sem_duplicar(self):
        call_command("importar_filmes", verbosity=0)
        call_command("importar_filmes", verbosity=0)
        self.assertEqual(Filme.objects.count(), 7)

    def test_usa_imagem_externa_quando_nao_ha_arquivo(self):
        call_command("importar_filmes", verbosity=0)
        self.client.force_authenticate(User.objects.create_user("ana", "ana@teste.com", SENHA))
        resposta = self.client.get("/api/filmes/")
        self.assertTrue(all(filme["imagem"].startswith("https://") for filme in resposta.data))


class SuperusuarioTests(APITestCase):
    def test_cria_uma_vez_pelas_variaveis(self):
        from unittest import mock

        variaveis = {"DJANGO_SUPERUSER_USERNAME": "admin", "DJANGO_SUPERUSER_PASSWORD": SENHA}
        with mock.patch.dict("os.environ", variaveis):
            call_command("garantir_superusuario", verbosity=0)
            call_command("garantir_superusuario", verbosity=0)
        usuario = User.objects.get(username="admin")
        self.assertTrue(usuario.is_superuser and usuario.is_staff)
        self.assertTrue(usuario.check_password(SENHA))
