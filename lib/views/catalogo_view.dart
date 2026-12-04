import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/jogo.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import '../widgets/jogo_card.dart';
import 'detalhe_view.dart';
import 'formulario_view.dart';

class CatalogoView extends StatefulWidget {
  const CatalogoView({super.key, required this.viewModel});

  final CatalogoViewModel viewModel;

  @override
  State<CatalogoView> createState() => _CatalogoViewState();
}

class _CatalogoViewState extends State<CatalogoView> {
  static const _mint = Color(0xFF63E6C5);

  @override
  void initState() {
    super.initState();
    widget.viewModel.carregar();
  }

  Future<bool> _abrirFormulario({Jogo? jogo}) async {
    final resultado = await Navigator.push<Jogo>(
      context,
      MaterialPageRoute(builder: (_) => FormularioView(jogo: jogo)),
    );

    if (resultado == null) return false;

    final salvo = await widget.viewModel.salvar(resultado);

    if (!mounted) return false;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          salvo
              ? (jogo == null
                  ? 'Jogo adicionado à sua coleção.'
                  : 'Jogo atualizado.')
              : (widget.viewModel.errorMessage ?? 'Não foi possível salvar.'),
        ),
      ),
    );

    return salvo;
  }

  Future<void> _confirmarExclusao(Jogo jogo) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF242033),
        title: const Text('Excluir jogo?'),
        content: Text(
          'Deseja realmente excluir "${jogo.nome}" da sua coleção?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            icon: const Icon(Icons.delete_outline),
            label: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar != true || !mounted) return;

    final excluido = await widget.viewModel.excluir(jogo.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          excluido
              ? '"${jogo.nome}" foi excluído.'
              : (widget.viewModel.errorMessage ??
                  'Não foi possível excluir o jogo.'),
        ),
      ),
    );
  }

  Future<void> _abrirDetalhes(Jogo jogo) async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (detailContext) => DetalheView(
          jogo: jogo,
          onEdit: () async {
            final salvo = await _abrirFormulario(jogo: jogo);

            if (salvo && detailContext.mounted) {
              Navigator.of(detailContext).pop();
            }
          },
        ),
      ),
    );

    await widget.viewModel.carregar();
  }

  Future<void> _sairDaConta() async {
    await FirebaseAuth.instance.signOut();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final vm = widget.viewModel;

        final podeAdicionar = vm.status != CatalogoStatus.loading &&
            vm.status != CatalogoStatus.initial &&
            vm.status != CatalogoStatus.error &&
            !vm.isSaving;

        return Scaffold(
          backgroundColor: const Color(0xFF0D0B14),

          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 520 ||
                    constraints.maxWidth > constraints.maxHeight;

                final horizontal = wide ? 30.0 : 20.0;

                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    18,
                    horizontal,
                    12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              color: const Color(0xFF9B72F2),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.sports_esports_rounded,
                              color: Colors.white,
                              size: 23,
                            ),
                          ),
                          const SizedBox(width: 12),
                          const Text(
                            'Lista de Jogos',
                            style: TextStyle(
                              color: Color(0xFFF3EFFA),
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                              fontSize: 14,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 13,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B1726),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: const Color(0xFF332A45),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.circle,
                                  color: _mint,
                                  size: 7,
                                ),
                                SizedBox(width: 7),
                                Text(
                                  'MINHA COLEÇÃO',
                                  style: TextStyle(
                                    color: Color(0xFFC9C1D5),
                                    fontSize: 9,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 22),
                      const Text(
                        'Meus Jogos.',
                        style: TextStyle(
                          color: Color(0xFFF5F1FB),
                          fontSize: 29,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Todos os seus jogos em um só lugar.',
                        style: TextStyle(
                          color: Color(0xFF9D96AA),
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(19),
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF332044),
                              Color(0xFF211B30),
                            ],
                          ),
                          border: Border.all(
                            color: const Color(0xFF49305E),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFF251C37),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.grid_view_rounded,
                                color: _mint,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BIBLIOTECA PESSOAL',
                                    style: TextStyle(
                                      color: _mint,
                                      fontSize: 9,
                                      letterSpacing: 1.3,
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    'Sua coleção, suas regras',
                                    style: TextStyle(
                                      color: Color(0xFFF1EAF8),
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${vm.jogos.length}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Text(
                              'JOGOS',
                              style: TextStyle(
                                color: Color(0xFFC2B7CF),
                                fontSize: 9,
                                letterSpacing: 1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'MINHA BIBLIOTECA',
                        style: TextStyle(
                          color: _mint,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: _buildConteudo(vm, wide),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          // Botões fixos na parte inferior.
          bottomNavigationBar: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _sairDaConta,
                    icon: const Icon(Icons.logout_rounded),
                    label: const Text('Sair da conta'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color(0xFF49305E),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: podeAdicionar
                        ? () {
                            _abrirFormulario();
                          }
                        : null,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('Adicionar jogo'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFF9B72F2),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 17,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildConteudo(CatalogoViewModel vm, bool wide) {
    switch (vm.status) {
      case CatalogoStatus.initial:
      case CatalogoStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: _mint),
        );

      case CatalogoStatus.error:
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Color(0xFFE89AAB),
                size: 42,
              ),
              const SizedBox(height: 12),
              Text(
                vm.errorMessage ?? 'Ocorreu um erro.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: vm.carregar,
                icon: const Icon(Icons.refresh),
                label: const Text('Tentar novamente'),
              ),
            ],
          ),
        );

      case CatalogoStatus.empty:
        return _EstadoVazio(
          onAdd: () {
            _abrirFormulario();
          },
        );

      case CatalogoStatus.success:
        return GridView.builder(
          padding: const EdgeInsets.only(bottom: 12, top: 2),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: wide ? 2 : 1,
            crossAxisSpacing: 14,
            mainAxisSpacing: 12,
            mainAxisExtent: 150,
          ),
          itemCount: vm.jogos.length,
          itemBuilder: (context, index) {
            final jogo = vm.jogos[index];

            return JogoCard(
              jogo: jogo,
              onTap: () => _abrirDetalhes(jogo),
              onDelete: () => _confirmarExclusao(jogo),
            );
          },
        );
    }
  }
}

class _EstadoVazio extends StatelessWidget {
  const _EstadoVazio({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ListView(
        shrinkWrap: true,
        primary: false,
        padding: const EdgeInsets.symmetric(vertical: 4),
        children: [
          const Icon(
            Icons.videogame_asset_outlined,
            size: 48,
            color: Color(0xFF9B72F2),
          ),
          const SizedBox(height: 8),
          const Text(
            'Seu catálogo está vazio',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: Color(0xFFF5F1FB),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Adicione seu primeiro jogo para começar a organizar sua coleção.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFFAAA3B7),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar primeiro jogo'),
            ),
          ),
        ],
      ),
    );
  }
}
