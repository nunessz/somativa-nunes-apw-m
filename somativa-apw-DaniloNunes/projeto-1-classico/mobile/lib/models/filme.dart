class Filme {
  const Filme({
    required this.id,
    required this.titulo,
    required this.ano,
    required this.duracao,
    this.nota,
    this.imagem,
  });

  final int id;
  final String titulo;
  final int ano;
  final String duracao;
  final String? nota;
  final String? imagem;

  factory Filme.fromJson(Map<String, dynamic> json) => Filme(
    id: json['id'] as int,
    titulo: json['titulo'] as String,
    ano: json['ano_lancamento'] as int,
    duracao: json['duracao'] as String? ?? '',
    nota: json['nota']?.toString(),
    imagem: json['imagem'] as String?,
  );
}
