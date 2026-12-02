from django.urls import path

from . import views

urlpatterns = [
    path("cadastro/", views.CadastroView.as_view(), name="cadastro"),
    path("usuarios/cadastro/", views.CadastroView.as_view(), name="usuarios-cadastro"),
    path("token/", views.TokenView.as_view(), name="token"),
    path("login/", views.LoginView.as_view(), name="login"),
    path("filmes/", views.FilmeListView.as_view(), name="filmes-lista"),
    path("filmes/<int:pk>/", views.FilmeDetailView.as_view(), name="filmes-detalhe"),
    path("favoritos/", views.FavoritoListCreateView.as_view(), name="favoritos-lista"),
    path("favoritos/<int:pk>/", views.FavoritoDestroyView.as_view(), name="favoritos-detalhe"),
]
