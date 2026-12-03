import os

from django.contrib.auth import get_user_model
from django.core.management.base import BaseCommand


class Command(BaseCommand):
    help = "Cria o superusuário a partir das variáveis DJANGO_SUPERUSER_* (se ainda não existir)."

    def handle(self, *args, **opcoes):
        usuario = os.environ.get("DJANGO_SUPERUSER_USERNAME")
        senha = os.environ.get("DJANGO_SUPERUSER_PASSWORD")
        if not usuario or not senha:
            self.stdout.write("Variáveis DJANGO_SUPERUSER_* não definidas: nada a fazer.")
            return

        User = get_user_model()
        if User.objects.filter(username=usuario).exists():
            self.stdout.write(f"Superusuário '{usuario}' já existe.")
            return

        User.objects.create_superuser(
            username=usuario,
            email=os.environ.get("DJANGO_SUPERUSER_EMAIL", ""),
            password=senha,
        )
        self.stdout.write(self.style.SUCCESS(f"Superusuário '{usuario}' criado."))
