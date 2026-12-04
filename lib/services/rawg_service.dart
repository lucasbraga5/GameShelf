import 'dart:convert';

import 'package:http/http.dart' as http;

import 'rawg_config.dart';

class RawgJogo {
  final String nome;
  final String genero;
  final String plataforma;
  final String? imagemUrl;
  final String descricao;

  const RawgJogo({
    required this.nome,
    required this.genero,
    required this.plataforma,
    this.imagemUrl,
    required this.descricao,
  });

  factory RawgJogo.fromJson(Map<String, dynamic> json) {
    final generos = (json['genres'] as List? ?? [])
        .map((item) => item['name'].toString())
        .join(', ');

    final plataformas = (json['platforms'] as List? ?? [])
        .map((item) => item['platform']?['name'])
        .where((nome) => nome != null)
        .join(', ');

    return RawgJogo(
      nome: json['name']?.toString() ?? '',
      genero: generos.isEmpty ? 'Não informado' : generos,
      plataforma: plataformas.isEmpty ? 'Não informada' : plataformas,
      imagemUrl: json['background_image']?.toString(),
      descricao: 'Jogo encontrado na base de dados RAWG.',
    );
  }
}

class RawgService {
  Future<List<RawgJogo>> pesquisar(String nome) async {
    if (nome.trim().isEmpty) return [];

    final uri = Uri.https(
      'api.rawg.io',
      '/api/games',
      {
        'key': RawgConfig.apiKey,
        'search': nome.trim(),
        'page_size': '10',
      },
    );

    final resposta = await http.get(uri).timeout(
      const Duration(seconds: 15),
    );

    if (resposta.statusCode != 200) {
      throw Exception(
        'Erro ao consultar RAWG: ${resposta.statusCode}',
      );
    }

    final dados = jsonDecode(resposta.body);
    final resultados = dados['results'] as List? ?? [];

    return resultados
        .map((item) => RawgJogo.fromJson(
              item as Map<String, dynamic>,
            ))
        .toList();
  }
}
