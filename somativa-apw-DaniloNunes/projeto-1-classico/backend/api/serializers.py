from django.contrib.auth import get_user_model
from django.contrib.auth.password_validation import validate_password
from django.core.exceptions import ValidationError as DjangoValidationError
from django.db import IntegrityError
from django.db.models import Q
from rest_framework import serializers
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer

from .models import Favorito, Filme

User = get_user_model()


class UsuarioSerializer(serializers.ModelSerializer):
    nome = serializers.CharField(source="first_name", read_only=True)

    class Meta:
        model = User
        fields = ("id", "nome", "email")


class CadastroSerializer(serializers.Serializer):
    # Opcional: o app mobile envia um nome de usuário; na web o login é pelo e-mail.
    usuario = serializers.CharField(
        max_length=150, required=False, validators=[User.username_validator]
    )
    nome = serializers.CharField(max_length=150)
    email = serializers.EmailField(max_length=150)
    senha = serializers.CharField(write_only=True, trim_whitespace=False)
    confirmar_senha = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate_usuario(self, usuario):
        if User.objects.filter(Q(email__iexact=usuario) | Q(username__iexact=usuario)).exists():
            raise serializers.ValidationError("Este nome de usuário já está em uso.")
        return usuario

    def validate_email(self, email):
        email = email.strip().lower()
        if User.objects.filter(Q(email__iexact=email) | Q(username__iexact=email)).exists():
            raise serializers.ValidationError("Já existe uma conta com este e-mail.")
        return email

    def validate(self, attrs):
        if attrs["senha"] != attrs["confirmar_senha"]:
            raise serializers.ValidationError({"confirmar_senha": "As senhas não conferem."})

        usuario_temporario = User(username=attrs.get("usuario", attrs["email"]), email=attrs["email"], first_name=attrs["nome"])
        try:
            validate_password(attrs["senha"], user=usuario_temporario)
        except DjangoValidationError as erro:
            raise serializers.ValidationError({"senha": list(erro.messages)})
        return attrs

    def create(self, validated_data):
        return User.objects.create_user(
            username=validated_data.get("usuario", validated_data["email"]),
            email=validated_data["email"],
            password=validated_data["senha"],
            first_name=validated_data["nome"].strip(),
        )


class TokenSerializer(TokenObtainPairSerializer):
    """Token JWT padrão do Simple JWT, aceitando também o e-mail no campo username."""

    def validate(self, attrs):
        identificador = attrs[self.username_field].strip()
        usuario = User.objects.filter(
            Q(email__iexact=identificador) | Q(username__iexact=identificador)
        ).first()
        if usuario is not None:
            attrs[self.username_field] = usuario.get_username()
        return super().validate(attrs)


class LoginSerializer(serializers.Serializer):
    identificador = serializers.CharField()
    senha = serializers.CharField(write_only=True, trim_whitespace=False)

    def validate(self, attrs):
        identificador = attrs["identificador"].strip()
        usuario = User.objects.filter(
            Q(email__iexact=identificador) | Q(username__iexact=identificador)
        ).first()

        if usuario is None or not usuario.is_active or not usuario.check_password(attrs["senha"]):
            raise serializers.ValidationError("Usuário ou senha inválidos.")

        attrs["usuario"] = usuario
        return attrs


class FilmeSerializer(serializers.ModelSerializer):
    # id do favorito do usuário logado para este filme (ou null).
    favorito_id = serializers.SerializerMethodField()
    imagem = serializers.SerializerMethodField()

    class Meta:
        model = Filme
        fields = ("id", "titulo", "sinopse", "genero", "ano_lancamento", "duracao", "nota", "imagem", "favorito_id")

    def get_favorito_id(self, filme):
        return self.context.get("favoritos_por_filme", {}).get(filme.id)

    def get_imagem(self, filme):
        if not filme.imagem:
            return filme.imagem_url or None
        request = self.context.get("request")
        return request.build_absolute_uri(filme.imagem.url) if request else filme.imagem.url


class FavoritoSerializer(serializers.ModelSerializer):
    filme = FilmeSerializer(read_only=True)
    filme_id = serializers.PrimaryKeyRelatedField(
        queryset=Filme.objects.all(), source="filme", write_only=True
    )

    class Meta:
        model = Favorito
        fields = ("id", "filme", "filme_id", "data_favoritado")
        read_only_fields = ("id", "data_favoritado")

    def validate(self, attrs):
        usuario = self.context["request"].user
        if Favorito.objects.filter(usuario=usuario, filme=attrs["filme"]).exists():
            raise serializers.ValidationError("Este filme já está nos seus favoritos.")
        return attrs

    def create(self, validated_data):
        # O usuário vem SEMPRE do token, nunca do corpo da requisição.
        try:
            return Favorito.objects.create(usuario=self.context["request"].user, **validated_data)
        except IntegrityError:
            raise serializers.ValidationError("Este filme já está nos seus favoritos.")

    def to_representation(self, instance):
        dados = super().to_representation(instance)
        dados["filme"]["favorito_id"] = instance.id
        return dados
