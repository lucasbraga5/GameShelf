import 'package:flutter/foundation.dart';

import '../models/jogo.dart';
import '../repositories/jogos_repository.dart';

enum CatalogoStatus { initial, loading, success, empty, error }

/// ViewModel: mantém o estado da tela e coordena operações do catálogo.
/// Não conhece widgets nem detalhes de navegação.
class CatalogoViewModel extends ChangeNotifier {
  CatalogoViewModel(this._repository);

  final JogosRepository _repository;
  List<Jogo> _jogos = [];
  CatalogoStatus _status = CatalogoStatus.initial;
  String? _errorMessage;
  bool _isSaving = false;

  List<Jogo> get jogos => List.unmodifiable(_jogos);
  CatalogoStatus get status => _status;
  String? get errorMessage => _errorMessage;
  bool get isSaving => _isSaving;

  Future<void> carregar() async {
    _status = CatalogoStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _jogos = await _repository.listar();
      _status = _jogos.isEmpty
          ? CatalogoStatus.empty
          : CatalogoStatus.success;
    } catch (_) {
      _status = CatalogoStatus.error;
      _errorMessage = 'Não foi possível carregar os jogos. Tente novamente.';
    }
    notifyListeners();
  }

  Future<bool> salvar(Jogo jogo) async {
    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _repository.salvar(jogo);
      _jogos = await _repository.listar();
      _status = _jogos.isEmpty
          ? CatalogoStatus.empty
          : CatalogoStatus.success;
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isSaving = false;
      _errorMessage = 'Não foi possível salvar o jogo. Tente novamente.';
      notifyListeners();
      return false;
    }
  }

  Future<bool> excluir(int id) async {
    try {
      await _repository.excluir(id);
      _jogos = await _repository.listar();
      _status = _jogos.isEmpty
          ? CatalogoStatus.empty
          : CatalogoStatus.success;
      _errorMessage = null;
      notifyListeners();
      return true;
    } catch (_) {
      _errorMessage = 'Não foi possível excluir o jogo.';
      notifyListeners();
      return false;
    }
  }
}
