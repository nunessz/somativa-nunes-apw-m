from rest_framework import status
from rest_framework.generics import DestroyAPIView, ListAPIView, ListCreateAPIView, RetrieveAPIView
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.views import APIView
from rest_framework_simplejwt.tokens import RefreshToken
from rest_framework_simplejwt.views import TokenObtainPairView

from .models import Favorito, Filme
from .serializers import (
    CadastroSerializer,
    FavoritoSerializer,
    FilmeSerializer,
    LoginSerializer,
    TokenSerializer,
    UsuarioSerializer,
)


class CadastroView(APIView):
    """POST /api/cadastro/ e /api/usuarios/cadastro/ - cria uma conta nova."""

    permission_classes = [AllowAny]
    authentication_classes = []

    def post(self, request):
        serializer = CadastroSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        usuario = serializer.save()
        return Response(
            {
                "mensagem": "Conta criada com sucesso! Faça login para continuar.",
                "usuario": UsuarioSerializer(usuario).data,
            },
            status=status.HTTP_201_CREATED,
        )


class LoginView(APIView):
    """POST /api/login/ - devolve o token JWT do usuário."""

    permission_classes = [AllowAny]
    authentication_classes = []

    def post(self, request):
        serializer = LoginSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        usuario = serializer.validated_data["usuario"]
        token = RefreshToken.for_user(usuario)
        return Response(
            {
                "access": str(token.access_token),
                "refresh": str(token),
                "usuario": UsuarioSerializer(usuario).data,
            }
        )


class TokenView(TokenObtainPairView):
    """POST /api/token/ - autenticação usada pelo app mobile."""

    serializer_class = TokenSerializer


class FavoritosDoUsuarioMixin:
    """Informa a cada filme se ele está (ou não) nos favoritos de quem fez a requisição."""

    def get_serializer_context(self):
        contexto = super().get_serializer_context()
        contexto["favoritos_por_filme"] = dict(
            Favorito.objects.filter(usuario=self.request.user).values_list("filme_id", "id")
        )
        return contexto


class FilmeListView(FavoritosDoUsuarioMixin, ListAPIView):
    """GET /api/filmes/ - catálogo completo."""

    queryset = Filme.objects.all()
    serializer_class = FilmeSerializer


class FilmeDetailView(FavoritosDoUsuarioMixin, RetrieveAPIView):
    """GET /api/filmes/{id}/ - detalhes de um filme."""

    queryset = Filme.objects.all()
    serializer_class = FilmeSerializer


class FavoritoListCreateView(ListCreateAPIView):
    """GET/POST /api/favoritos/ - favoritos do usuário autenticado."""

    serializer_class = FavoritoSerializer

    def get_queryset(self):
        return Favorito.objects.filter(usuario=self.request.user).select_related("filme")


class FavoritoDestroyView(DestroyAPIView):
    """DELETE /api/favoritos/{id}/ - só remove favoritos do próprio usuário."""

    serializer_class = FavoritoSerializer

    def get_queryset(self):
        return Favorito.objects.filter(usuario=self.request.user)
