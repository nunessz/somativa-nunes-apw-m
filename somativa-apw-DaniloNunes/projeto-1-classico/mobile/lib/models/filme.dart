class Filme {
  const Filme({
    required this.id,
    required this.titulo,
    required this.ano,
    required this.duracao,
    this.sinopse = '',
    this.genero = '',
    this.nota,
    this.imagem,
    this.favoritoId,
  });

  final int id;
  final String titulo;
  final int ano;
  final String duracao;
  final String sinopse;
  final String genero;
  final String? nota;
  final String? imagem;

  /// Id do registro em /api/favoritos/ (null quando não é favorito).
  final int? favoritoId;

  bool get favorito => favoritoId != null;

  factory Filme.fromJson(Map<String, dynamic> json) => Filme(
    id: json['id'] as int,
    titulo: json['titulo'] as String,
    ano: json['ano_lancamento'] as int,
    duracao: json['duracao'] as String? ?? '',
    sinopse: json['sinopse'] as String? ?? '',
    genero: json['genero'] as String? ?? '',
    nota: json['nota']?.toString(),
    imagem: json['imagem'] as String?,
    favoritoId: json['favorito_id'] as int?,
  );

  Filme comFavorito(int? id) => Filme(
    id: this.id,
    titulo: titulo,
    ano: ano,
    duracao: duracao,
    sinopse: sinopse,
    genero: genero,
    nota: nota,
    imagem: imagem,
    favoritoId: id,
  );
}
