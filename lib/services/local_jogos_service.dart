
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/jogo.dart';

/// Contrato para permitir testes sem acessar canais nativos.
abstract interface class StringPreferencesStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
}

/// Adaptador para o armazenamento do SharedPreferences.
class SharedPreferencesStringStore implements StringPreferencesStore {
  SharedPreferencesStringStore({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> getString(String key) {
    return _preferences.getString(key);
  }

  @override
  Future<void> setString(String key, String value) {
    return _preferences.setString(key, value);
  }
}

/// Armazena os jogos localmente em formato JSON.
class LocalJogosService {
  LocalJogosService({StringPreferencesStore? preferences})
      : _preferences = preferences ?? SharedPreferencesStringStore();

  static const String _chaveJogos = 'catalogo_pessoal_jogos';

  final StringPreferencesStore _preferences;

  /// Recupera todos os jogos salvos.
  Future<List<Jogo>> listar() async {
    final dados = await _preferences.getString(_chaveJogos);

    if (dados == null || dados.isEmpty) {
      return <Jogo>[];
    }

    final decoded = jsonDecode(dados);

    if (decoded is! List) {
      throw const FormatException(
        'O catálogo salvo não possui uma lista válida.',
      );
    }

    final jogos = decoded.map<Jogo>((item) {
      if (item is! Map) {
        throw const FormatException(
          'Foi encontrado um jogo salvo inválido.',
        );
      }

      final mapa = Map<String, dynamic>.from(item);

      return Jogo(
        id: (mapa['id'] as num).toInt(),
        nome: mapa['nome'] as String,
        genero: mapa['genero'] as String,
        plataforma: mapa['plataforma'] as String,
        nota: (mapa['nota'] as num).toDouble(),
        descricao: mapa['descricao'] as String,
        imagemUrl: mapa['imagemUrl'] as String?,
      );
    }).toList(growable: false);

    return List<Jogo>.unmodifiable(jogos);
  }

  /// Salva um jogo novo ou atualiza um existente.
  Future<void> salvar(Jogo jogo) async {
    final jogos = (await listar()).toList();

    final index = jogos.indexWhere(
      (item) => item.id == jogo.id,
    );

    if (index == -1) {
      jogos.add(jogo);
    } else {
      jogos[index] = jogo;
    }

    await _salvarLista(jogos);
  }

  /// Exclui um jogo pelo ID.
  Future<void> excluir(int id) async {
    final jogos = (await listar()).toList();

    jogos.removeWhere(
      (jogo) => jogo.id == id,
    );

    await _salvarLista(jogos);
  }

  /// Grava a lista completa no armazenamento local.
  Future<void> _salvarLista(List<Jogo> jogos) async {
    final dados = jogos.map((jogo) {
      return <String, Object?>{
        'id': jogo.id,
        'nome': jogo.nome,
        'genero': jogo.genero,
        'plataforma': jogo.plataforma,
        'nota': jogo.nota,
        'descricao': jogo.descricao,
        'imagemUrl': jogo.imagemUrl,
      };
    }).toList();

    await _preferences.setString(
      _chaveJogos,
      jsonEncode(dados),
    );
  }
}
