import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/jogo.dart';

/// Contrato pequeno para permitir testes sem acessar canais nativos.
abstract interface class StringPreferencesStore {
  Future<String?> getString(String key);
  Future<void> setString(String key, String value);
}

/// Adaptador para o armazenamento nativo do shared_preferences.
class SharedPreferencesStringStore implements StringPreferencesStore {
  SharedPreferencesStringStore({SharedPreferencesAsync? preferences})
      : _preferences = preferences ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> getString(String key) => _preferences.getString(key);

  @override
  Future<void> setString(String key, String value) =>
      _preferences.setString(key, value);
}

/// Armazena a coleção localmente em JSON usando SharedPreferencesAsync.
/// Para catálogos pequenos, essa solução mantém os dados entre execuções.
/// Para volumes maiores ou dados críticos, prefira um banco de dados local.
class LocalJogosService {
  LocalJogosService({StringPreferencesStore? preferences})
      : _preferences = preferences ?? SharedPreferencesStringStore();

  static const String _chaveJogos = 'catalogo_pessoal_jogos';

  final StringPreferencesStore _preferences;

  Future<List<Jogo>> listar() async {
    final dados = await _preferences.getString(_chaveJogos);
    if (dados == null || dados.isEmpty) return <Jogo>[];

    final decoded = jsonDecode(dados);
    if (decoded is! List) {
      throw const FormatException('O catálogo salvo não possui uma lista válida.');
    }

    final jogos = decoded.map<Jogo>((item) {
      if (item is! Map) {
        throw const FormatException('Foi encontrado um jogo salvo inválido.');
      }
      final mapa = Map<String, dynamic>.from(item);
      return Jogo(
        id: (mapa['id'] as num).toInt(),
        nome: mapa['nome'] as String,
        genero: mapa['genero'] as String,
        plataforma: mapa['plataforma'] as String,
        nota: (mapa['nota'] as num).toDouble(),
        descricao: mapa['descricao'] as String,
      );
    }).toList(growable: false);

    return List<Jogo>.unmodifiable(jogos);
  }

  Future<void> salvar(Jogo jogo) async {
    final jogos = (await listar()).toList();
    final index = jogos.indexWhere((item) => item.id == jogo.id);

    if (index == -1) {
      jogos.add(jogo);
    } else {
      jogos[index] = jogo;
    }

    await _salvarLista(jogos);
  }

  Future<void> excluir(int id) async {
    final jogos = (await listar()).toList();
    jogos.removeWhere((jogo) => jogo.id == id);
    await _salvarLista(jogos);
  }

  Future<void> _salvarLista(List<Jogo> jogos) async {
    final dados = jogos.map((jogo) => <String, Object>{
      'id': jogo.id,
      'nome': jogo.nome,
      'genero': jogo.genero,
      'plataforma': jogo.plataforma,
      'nota': jogo.nota,
      'descricao': jogo.descricao,
    }).toList();

    await _preferences.setString(_chaveJogos, jsonEncode(dados));
  }
}
