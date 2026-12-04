import '../models/jogo.dart';
import '../services/local_jogos_service.dart';

/// Contrato que desacopla a ViewModel da tecnologia de armazenamento.
abstract class JogosRepository {
  Future<List<Jogo>> listar();
  Future<void> salvar(Jogo jogo);
  Future<void> excluir(int id);
}

/// Implementação atual usando o serviço local em memória.
/// Uma implementação Firestore poderá seguir o mesmo contrato depois.
class JogosRepositoryLocal implements JogosRepository {
  JogosRepositoryLocal(this._service);

  final LocalJogosService _service;

  @override
  Future<List<Jogo>> listar() => _service.listar();

  @override
  Future<void> salvar(Jogo jogo) => _service.salvar(jogo);

  @override
  Future<void> excluir(int id) => _service.excluir(id);
}
