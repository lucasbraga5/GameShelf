
import 'package:flutter_test/flutter_test.dart';
import 'package:catalogo_pessoal_jogos_mobile2/main.dart';
import 'package:catalogo_pessoal_jogos_mobile2/models/jogo.dart';
import 'package:catalogo_pessoal_jogos_mobile2/repositories/jogos_repository.dart';

class _FakeJogosRepository implements JogosRepository {
  final List<Jogo> _jogos = [];

  @override
  Future<List<Jogo>> listar() async {
    return List<Jogo>.unmodifiable(_jogos);
  }

  @override
  Future<void> salvar(Jogo jogo) async {
    final index = _jogos.indexWhere(
      (item) => item.id == jogo.id,
    );

    if (index == -1) {
      _jogos.add(jogo);
    } else {
      _jogos[index] = jogo;
    }
  }

  @override
  Future<void> excluir(int id) async {
    _jogos.removeWhere((jogo) => jogo.id == id);
  }
}

void main() {
  testWidgets(
    'exibe estado vazio e permite abrir formulário',
    (tester) async {
      await tester.pumpWidget(
        CatalogoApp(
          repository: _FakeJogosRepository(),
          requireAuth: false,
        ),
      );

      await tester.pumpAndSettle();

      expect(find.text('Seu catálogo está vazio'), findsOneWidget);
      expect(find.text('Adicionar primeiro jogo'), findsOneWidget);

      await tester.tap(find.text('Adicionar primeiro jogo'));
      await tester.pumpAndSettle();

      expect(find.text('Novo jogo'), findsOneWidget);
      expect(find.text('Nome'), findsOneWidget);
      expect(find.text('Gênero'), findsOneWidget);
    },
  );
}
