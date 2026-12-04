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
  static const _background = Color(0xFF0D0B14);
  static const _purple = Color(0xFF9B72F2);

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
              : (widget.viewModel.errorMessage ??
                  'Não foi possível salvar.'),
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

    if (mounted) {
      await widget.viewModel.carregar();
    }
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
          backgroundColor: _background,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                // Layout compacto para telas com pouca altura.
                final compact = constraints.maxHeight < 520;

                final wide = constraints.maxWidth >= 520 ||
                    constraints.maxWidth > constraints.maxHeight;

                final horizontal = wide ? 30.0 : 20.0;
                final headerIconSize = compact ? 36.0 : 42.0;
                final titleSize = compact ? 25.0 : 29.0;

                return Padding(
                  padding: EdgeInsets.fromLTRB(
                    horizontal,
                    compact ? 8 : 18,
                    horizontal,
                    compact ? 6 : 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Cabeçalho
                      Row(
                        children: [
                          Container(
                            width: headerIconSize,
                            height: headerIconSize,
                            decoration: BoxDecoration(
                              color: _purple,
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Icon(
                              Icons.sports_esports_rounded,
                              color: Colors.white,
                              size: compact ? 20 : 23,
                            ),
                          ),
                          SizedBox(width: compact ? 9 : 12),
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
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 10 : 13,
                              vertical: compact ? 6 : 9,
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

                      SizedBox(height: compact ? 8 : 22),

                      // Título
                      Text(
                        'Meus Jogos.',
                        style: TextStyle(
                          color: const Color(0xFFF5F1FB),
                          fontSize: titleSize,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -1,
                        ),
                      ),

                      const SizedBox(height: 3),

                      Text(
                        'Todos os seus jogos em um só lugar.',
                        style: TextStyle(
                          color: const Color(0xFF9D96AA),
                          fontSize: compact ? 11 : 13,
                        ),
                      ),

                      SizedBox(height: compact ? 9 : 20),

                      // Cartão da biblioteca
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: compact ? 13 : 18,
                          vertical: compact ? 9 : 16,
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
                              width: compact ? 30 : 36,
                              height: compact ? 30 : 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFF251C37),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.grid_view_rounded,
                                color: _mint,
                                size: compact ? 17 : 20,
                              ),
                            ),
                            SizedBox(width: compact ? 9 : 12),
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
                                  SizedBox(height: 3),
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
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: compact ? 24 : 28,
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

                      SizedBox(height: compact ? 9 : 24),

                      const Text(
                        'MINHA BIBLIOTECA',
                        style: TextStyle(
                          color: _mint,
                          fontWeight: FontWeight.w800,
                          fontSize: 11,
                          letterSpacing: 1.8,
                        ),
                      ),

                      SizedBox(height: compact ? 6 : 14),

                      // Conteúdo ocupa o espaço restante.
                      Expanded(
                        child: _buildConteudo(vm, wide, compact),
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
              padding: EdgeInsets.fromLTRB(
                16,
                MediaQuery.sizeOf(context).height < 520 ? 3 : 8,
                16,
                MediaQuery.sizeOf(context).height < 520 ? 5 : 12,
              ),
              child: Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _sairDaConta,
                    icon: const Icon(
                      Icons.logout_rounded,
                      size: 18,
                    ),
                    label: const Text('Sair da conta'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(
                        color: Color(0xFF49305E),
                      ),
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            MediaQuery.sizeOf(context).height < 520 ? 11 : 14,
                        vertical:
                            MediaQuery.sizeOf(context).height < 520 ? 9 : 16,
                      ),
                      textStyle: TextStyle(
                        fontSize:
                            MediaQuery.sizeOf(context).height < 520 ? 12 : 14,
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
                    icon: const Icon(
                      Icons.add_rounded,
                      size: 18,
                    ),
                    label: const Text('Adicionar jogo'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _purple,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal:
                            MediaQuery.sizeOf(context).height < 520 ? 12 : 16,
                        vertical:
                            MediaQuery.sizeOf(context).height < 520 ? 9 : 17,
                      ),
                      textStyle: TextStyle(
                        fontSize:
                            MediaQuery.sizeOf(context).height < 520 ? 12 : 14,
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

  Widget _buildConteudo(
    CatalogoViewModel vm,
    bool wide,
    bool compact,
  ) {
    switch (vm.status) {
      case CatalogoStatus.initial:
      case CatalogoStatus.loading:
        return const Center(
          child: CircularProgressIndicator(color: _mint),
        );

      case CatalogoStatus.error:
        return Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline,
                  color: const Color(0xFFE89AAB),
                  size: compact ? 32 : 42,
                ),
                SizedBox(height: compact ? 6 : 12),
                Text(
                  vm.errorMessage ?? 'Ocorreu um erro.',
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: compact ? 6 : 12),
                FilledButton.icon(
                  onPressed: vm.carregar,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        );

      case CatalogoStatus.empty:
        return _EstadoVazio(
          compact: compact,
          onAdd: () {
            _abrirFormulario();
          },
        );

      case CatalogoStatus.success:
        return GridView.builder(
          padding: const EdgeInsets.only(
            bottom: 12,
            top: 2,
          ),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: wide ? 2 : 1,
            crossAxisSpacing: 14,
            mainAxisSpacing: 12,
            mainAxisExtent: compact ? 132 : 150,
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
  const _EstadoVazio({
    required this.onAdd,
    required this.compact,
  });

  final VoidCallback onAdd;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.videogame_asset_outlined,
              size: compact ? 36 : 48,
              color: const Color(0xFF9B72F2),
            ),
            SizedBox(height: compact ? 5 : 8),
            Text(
              'Seu catálogo está vazio',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: compact ? 17 : 20,
                fontWeight: FontWeight.w800,
                color: const Color(0xFFF5F1FB),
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
            SizedBox(height: compact ? 5 : 8),
            FilledButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Adicionar primeiro jogo'),
            ),
          ],
        ),
      ),
    );
  }
}