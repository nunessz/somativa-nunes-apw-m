import json
from pathlib import Path

from django.core.management.base import BaseCommand

from api.models import Filme

# Cópia de https://raw.githubusercontent.com/danielvieira95/DESM-2/master/filmes.json
ARQUIVO = Path(__file__).resolve().parent.parent.parent / "dados" / "filmes.json"

# O JSON não traz gênero nem sinopse, que o catálogo web exige.
DETALHES = {
    "A Viagem de Chihiro": ("Animação", "Uma menina entra em um mundo de espíritos e precisa salvar os pais."),
    "Ponyo": ("Animação", "Uma peixinha encantada faz amizade com um menino e deseja virar humana."),
    "Homem de ferro 3": ("Ação", "Tony Stark enfrenta um novo inimigo e precisa se reinventar sem a armadura."),
    "Vingadores": ("Ação", "Heróis muito diferentes se unem para impedir uma invasão à Terra."),
    "Velozes e Furiosos 10": ("Ação", "Dom Toretto protege a família de um inimigo em busca de vingança."),
    "A Forja": ("Drama", "Um jovem sem rumo encontra um mentor que muda o seu caminho."),
}
DETALHES_PADRAO = ("Outros", "Sinopse ainda não cadastrada.")


class Command(BaseCommand):
    help = "Importa para o banco os filmes do arquivo JSON de referência da atividade."

    def handle(self, *args, **opcoes):
        filmes = json.loads(ARQUIVO.read_text(encoding="utf-8"))
        for dados in filmes:
            genero, sinopse = DETALHES.get(dados["nome"], DETALHES_PADRAO)
            Filme.objects.update_or_create(
                titulo=dados["nome"],
                defaults={
                    "genero": genero,
                    "sinopse": sinopse,
                    "ano_lancamento": int(dados["ano de lançamento"]),
                    "duracao": dados["duração"],
                    "nota": dados["nota"],
                    "imagem_url": dados["imagem"],
                },
            )
        self.stdout.write(self.style.SUCCESS(f"{len(filmes)} filmes importados do JSON."))
