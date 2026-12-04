import 'package:flutter_test/flutter_test.dart';
import 'package:catalogo_pessoal_jogos_mobile2/models/jogo.dart';
import 'package:catalogo_pessoal_jogos_mobile2/services/local_jogos_service.dart';

class _MemoryPreferences implements StringPreferencesStore {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> getString(String key) async => _values[key];

  @override
  Future<void> setString(String key, String value) async {
    _values[key] = value;
  }
}

void main() {
  const jogo = Jogo(
    id: 10,
    nome: 'Minecraft',
    genero: 'Sandbox',
    plataforma: 'PC',
    nota: 9.5,
    descricao: 'Construção e exploração',
  );

  test('persiste e recupera jogos de uma nova instância do serviço', () async {
    final preferences = _MemoryPreferences();
    final primeiroServico = LocalJogosService(preferences: preferences);

    await primeiroServico.salvar(jogo);

    // Simula a criação de um novo serviço após reiniciar o app.
    final novoServico = LocalJogosService(preferences: preferences);
    final recuperados = await novoServico.listar();

    expect(recuperados, hasLength(1));
    expect(recuperados.single.nome, 'Minecraft');
    expect(recuperados.single.nota, 9.5);
  });

  test('atualiza um jogo existente sem duplicar o registro', () async {
    final preferences = _MemoryPreferences();
    final service = LocalJogosService(preferences: preferences);

    await service.salvar(jogo);
    await service.salvar(jogo.copyWith(plataforma: 'Xbox', nota: 10));

    final recuperados = await service.listar();
    expect(recuperados, hasLength(1));
    expect(recuperados.single.plataforma, 'Xbox');
    expect(recuperados.single.nota, 10);
  });

  test('remove um jogo pelo identificador', () async {
    final preferences = _MemoryPreferences();
    final service = LocalJogosService(preferences: preferences);

    await service.salvar(jogo);
    await service.excluir(jogo.id);

    expect(await service.listar(), isEmpty);
  });
}
