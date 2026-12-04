
class Jogo {
  final int id;
  final String nome;
  final String genero;
  final String plataforma;
  final double nota;
  final String descricao;
  final String? imagemUrl;

  const Jogo({
    required this.id,
    required this.nome,
    required this.genero,
    required this.plataforma,
    required this.nota,
    required this.descricao,
    this.imagemUrl,
  });

  Jogo copyWith({
    int? id,
    String? nome,
    String? genero,
    String? plataforma,
    double? nota,
    String? descricao,
    String? imagemUrl,
  }) {
    return Jogo(
      id: id ?? this.id,
      nome: nome ?? this.nome,
      genero: genero ?? this.genero,
      plataforma: plataforma ?? this.plataforma,
      nota: nota ?? this.nota,
      descricao: descricao ?? this.descricao,
      imagemUrl: imagemUrl ?? this.imagemUrl,
    );
  }
}
