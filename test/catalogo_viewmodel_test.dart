import 'package:flutter_test/flutter_test.dart';
import 'package:catalogo_pessoal_jogos_mobile2/models/jogo.dart';
import 'package:catalogo_pessoal_jogos_mobile2/repositories/jogos_repository.dart';
import 'package:catalogo_pessoal_jogos_mobile2/viewmodels/catalogo_viewmodel.dart';

class FakeJogosRepository implements JogosRepository {
  final List<Jogo> _jogos = [];

  @override
  Future<List<Jogo>> listar() async => List.unmodifiable(_jogos);

  @override
  Future<void> salvar(Jogo jogo) async {
    final index = _jogos.indexWhere((item) => item.id == jogo.id);
    if (index == -1) {
      _jogos.add(jogo);
    } else {
      _jogos[index] = jogo;
    }
  }

  @override
  Future<void> excluir(int id) async {
    _jogos.removeWhere((item) => item.id == id);
  }
}

void main() {
  late FakeJogosRepository repository;
  late CatalogoViewModel viewModel;

  setUp(() {
    repository = FakeJogosRepository();
    viewModel = CatalogoViewModel(repository);
  });

  tearDown(() => viewModel.dispose());

  test('carregar lista vazia define status empty', () async {
    await viewModel.carregar();
    expect(viewModel.status, CatalogoStatus.empty);
    expect(viewModel.jogos, isEmpty);
  });

  test('salvar jogo atualiza a lista e define status success', () async {
    const jogo = Jogo(
      id: 1,
      nome: 'Minecraft',
      genero: 'Sandbox',
      plataforma: 'PC',
      nota: 9,
      descricao: 'Construção e exploração',
    );

    final salvo = await viewModel.salvar(jogo);

    expect(salvo, isTrue);
    expect(viewModel.status, CatalogoStatus.success);
    expect(viewModel.jogos, hasLength(1));
    expect(viewModel.jogos.single.nome, 'Minecraft');
  });

  test('editar jogo substitui o item que possui o mesmo id', () async {
    const original = Jogo(
      id: 1,
      nome: 'Minecraft',
      genero: 'Sandbox',
      plataforma: 'PC',
      nota: 9,
      descricao: 'Original',
    );
    const atualizado = Jogo(
      id: 1,
      nome: 'Minecraft',
      genero: 'Sandbox',
      plataforma: 'Xbox',
      nota: 10,
      descricao: 'Atualizado',
    );

    await viewModel.salvar(original);
    await viewModel.salvar(atualizado);

    expect(viewModel.jogos, hasLength(1));
    expect(viewModel.jogos.single.plataforma, 'Xbox');
    expect(viewModel.jogos.single.nota, 10);
  });
}
