import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/jogo.dart';
import 'jogos_repository.dart';

/// Repositório responsável por armazenar os jogos no Cloud Firestore.
///
/// Cada usuário possui sua própria coleção:
/// usuarios/{uid}/jogos/{id}
class JogosRepositoryFirestore implements JogosRepository {
  JogosRepositoryFirestore({
    required String uid,
    FirebaseFirestore? firestore,
  })  : assert(uid != ''),
        _jogos = (firestore ?? FirebaseFirestore.instance)
            .collection('usuarios')
            .doc(uid)
            .collection('jogos');

  final CollectionReference<Map<String, dynamic>> _jogos;

  /// Converte os dados do Firestore para o modelo Jogo.
  Jogo _converterParaJogo(
    QueryDocumentSnapshot<Map<String, dynamic>> documento,
  ) {
    final dados = documento.data();

    return Jogo(
      id: int.tryParse(documento.id) ?? (dados['id'] as num?)?.toInt() ?? 0,
      nome: dados['nome'] as String? ?? '',
      genero: dados['genero'] as String? ?? '',
      plataforma: dados['plataforma'] as String? ?? '',
      nota: (dados['nota'] as num?)?.toDouble() ?? 0.0,
      descricao: dados['descricao'] as String? ?? '',
      imagemUrl: dados['imagemUrl'] as String?,
    );
  }

  /// Lista todos os jogos do usuário autenticado.
  @override
  Future<List<Jogo>> listar() async {
    final resultado = await _jogos.get();

    final jogos = resultado.docs.map(_converterParaJogo).toList();

    jogos.sort(
      (a, b) => a.nome.toLowerCase().compareTo(
            b.nome.toLowerCase(),
          ),
    );

    return List.unmodifiable(jogos);
  }

  /// Salva um novo jogo ou atualiza um jogo existente.
  @override
  Future<void> salvar(Jogo jogo) async {
    final dados = <String, dynamic>{
      'id': jogo.id,
      'nome': jogo.nome,
      'genero': jogo.genero,
      'plataforma': jogo.plataforma,
      'nota': jogo.nota,
      'descricao': jogo.descricao,
      'imagemUrl': jogo.imagemUrl,
      'atualizadoEm': FieldValue.serverTimestamp(),
    };

    await _jogos.doc(jogo.id.toString()).set(
          dados,
          SetOptions(merge: true),
        );
  }

  /// Exclui um jogo pelo seu identificador.
  @override
  Future<void> excluir(int id) async {
    await _jogos.doc(id.toString()).delete();
  }
}
