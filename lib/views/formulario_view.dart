import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/jogo.dart';
import '../services/rawg_service.dart';
import '../widgets/campo_formulario.dart';

class FormularioView extends StatefulWidget {
  final Jogo? jogo;

  const FormularioView({
    super.key,
    this.jogo,
  });

  @override
  State<FormularioView> createState() => _FormularioViewState();
}

class _FormularioViewState extends State<FormularioView> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();
  final RawgService _rawgService = RawgService();

  // Controladores dos campos
  late final TextEditingController _nome;
  late final TextEditingController _genero;
  late final TextEditingController _plataforma;
  late final TextEditingController _nota;
  late final TextEditingController _descricao;

  // Controlador permanente da pesquisa RAWG
  final TextEditingController _pesquisaRawgController = TextEditingController();

  String? _imagemUrl;
  bool _selecionandoImagem = false;

  @override
  void initState() {
    super.initState();

    final jogo = widget.jogo;

    _nome = TextEditingController(text: jogo?.nome ?? '');
    _genero = TextEditingController(text: jogo?.genero ?? '');
    _plataforma = TextEditingController(text: jogo?.plataforma ?? '');
    _nota = TextEditingController(text: jogo?.nota.toString() ?? '');
    _descricao = TextEditingController(text: jogo?.descricao ?? '');

    _imagemUrl = jogo?.imagemUrl;
  }

  @override
  void dispose() {
    _nome.dispose();
    _genero.dispose();
    _plataforma.dispose();
    _nota.dispose();
    _descricao.dispose();

    // O controlador só é destruído quando a tela é destruída.
    _pesquisaRawgController.dispose();

    super.dispose();
  }

  // Escolher imagem da galeria
  Future<void> _escolherImagem() async {
    if (_selecionandoImagem) return;

    setState(() {
      _selecionandoImagem = true;
    });

    try {
      final XFile? imagem = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1200,
      );

      if (!mounted) return;

      if (imagem != null) {
        setState(() {
          _imagemUrl = imagem.path;
        });
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível acessar a galeria.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _selecionandoImagem = false;
        });
      }
    }
  }

  // Pesquisar jogos na API RAWG
  Future<void> _pesquisarNaInternet() async {
    if (!mounted) return;

    _pesquisaRawgController.clear();

    List<RawgJogo> resultados = [];
    bool carregando = false;
    String? erro;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, atualizarDialog) {
            final alturaLista = MediaQuery.of(dialogContext).size.height * 0.40;

            Future<void> pesquisar() async {
              final termo = _pesquisaRawgController.text.trim();

              if (termo.isEmpty) {
                atualizarDialog(() {
                  erro = 'Digite o nome de um jogo.';
                });
                return;
              }

              atualizarDialog(() {
                carregando = true;
                erro = null;
                resultados = [];
              });

              try {
                final encontrados = await _rawgService.pesquisar(termo);

                if (!dialogContext.mounted) return;

                atualizarDialog(() {
                  resultados = encontrados;

                  if (encontrados.isEmpty) {
                    erro = 'Nenhum jogo encontrado.';
                  }
                });
              } catch (e) {
                if (!dialogContext.mounted) return;

                debugPrint('Erro na pesquisa RAWG: $e');

                atualizarDialog(() {
                  erro =
                      'Não foi possível pesquisar. Verifique sua conexão e a chave da API.';
                });
              } finally {
                if (dialogContext.mounted) {
                  atualizarDialog(() {
                    carregando = false;
                  });
                }
              }
            }

            return AlertDialog(
              title: const Text(
                'Pesquisar jogo na internet',
              ),
              content: SizedBox(
                width: 420,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _pesquisaRawgController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Nome do jogo',
                        hintText: 'Ex.: Minecraft',
                        prefixIcon: Icon(Icons.search),
                      ),
                      onSubmitted: (_) => pesquisar(),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: carregando ? null : pesquisar,
                        icon: const Icon(Icons.search),
                        label: const Text('Pesquisar'),
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (carregando)
                      const Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      )
                    else if (erro != null)
                      Padding(
                        padding: const EdgeInsets.all(12),
                        child: Text(
                          erro!,
                          textAlign: TextAlign.center,
                        ),
                      )
                    else if (resultados.isNotEmpty)
                      SizedBox(
                        height: alturaLista,
                        child: ListView.builder(
                          itemCount: resultados.length,
                          itemBuilder: (context, index) {
                            final jogo = resultados[index];

                            return ListTile(
                              leading: SizedBox(
                                width: 55,
                                height: 65,
                                child: jogo.imagemUrl != null
                                    ? Image.network(
                                        jogo.imagemUrl!,
                                        fit: BoxFit.cover,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          return const Icon(
                                            Icons.videogame_asset,
                                          );
                                        },
                                      )
                                    : const Icon(
                                        Icons.videogame_asset,
                                      ),
                              ),
                              title: Text(jogo.nome),
                              subtitle: Text(
                                '${jogo.genero}\n${jogo.plataforma}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              isThreeLine: true,
                              onTap: () {
                                if (!mounted) return;

                                setState(() {
                                  _nome.text = jogo.nome;
                                  _genero.text = jogo.genero;
                                  _plataforma.text = jogo.plataforma;
                                  _descricao.text = jogo.descricao;
                                  _imagemUrl = jogo.imagemUrl;
                                });

                                Navigator.of(dialogContext).pop();
                              },
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                  },
                  child: const Text('Fechar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Validar campos obrigatórios
  String? _obrigatorio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo obrigatório';
    }

    return null;
  }

  // Validar nota
  String? _validarNota(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe uma nota';
    }

    final nota = double.tryParse(
      value.replaceAll(',', '.'),
    );

    if (nota == null || nota < 0 || nota > 10) {
      return 'Use um número entre 0 e 10';
    }

    return null;
  }

  // Capa padrão
  Widget _capaPadrao() {
    return Container(
      color: const Color(0xFF33204F),
      alignment: Alignment.center,
      child: const Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.sports_esports,
            color: Colors.white,
            size: 55,
          ),
          SizedBox(height: 8),
          Text(
            'Sem capa',
            style: TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }

  // Construir imagem local ou da internet
  Widget _construirImagem() {
    final imagem = _imagemUrl;

    if (imagem == null || imagem.isEmpty) {
      return _capaPadrao();
    }

    final uri = Uri.tryParse(imagem);

    final imagemOnline =
        uri != null && (uri.scheme == 'http' || uri.scheme == 'https');

    if (imagemOnline) {
      return Image.network(
        imagem,
        width: 160,
        height: 200,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _capaPadrao();
        },
      );
    }

    return Image.file(
      File(imagem),
      width: 160,
      height: 200,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _capaPadrao();
      },
    );
  }

  // Visualização da capa
  Widget _visualizacaoImagem() {
    final possuiImagem = _imagemUrl != null && _imagemUrl!.isNotEmpty;

    return Column(
      children: [
        Container(
          width: 160,
          height: 200,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0xFF33204F),
            borderRadius: BorderRadius.circular(18),
          ),
          child: _construirImagem(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _selecionandoImagem ? null : _escolherImagem,
              icon: const Icon(Icons.photo_library),
              label: const Text('Escolher capa'),
            ),
            if (possuiImagem) ...[
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Remover capa',
                onPressed: () {
                  setState(() {
                    _imagemUrl = null;
                  });
                },
                icon: const Icon(Icons.delete_outline),
              ),
            ],
          ],
        ),
        if (_selecionandoImagem)
          const Padding(
            padding: EdgeInsets.all(8),
            child: CircularProgressIndicator(),
          ),
        const SizedBox(height: 14),
      ],
    );
  }

  // Salvar jogo
  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final nota = double.parse(
      _nota.text.replaceAll(',', '.'),
    );

    final jogo = Jogo(
      id: widget.jogo?.id ?? DateTime.now().microsecondsSinceEpoch,
      nome: _nome.text.trim(),
      genero: _genero.text.trim(),
      plataforma: _plataforma.text.trim(),
      nota: nota,
      descricao: _descricao.text.trim(),
      imagemUrl: _imagemUrl,
    );

    Navigator.pop(context, jogo);
  }

  @override
  Widget build(BuildContext context) {
    final editando = widget.jogo != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          editando ? 'Editar jogo' : 'Novo jogo',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Botão de pesquisa RAWG
            FilledButton.icon(
              onPressed: _pesquisarNaInternet,
              icon: const Icon(Icons.travel_explore),
              label: const Text(
                'Pesquisar jogo na internet',
              ),
            ),

            const SizedBox(height: 18),

            _visualizacaoImagem(),

            CampoFormulario(
              controller: _nome,
              label: 'Nome',
              validator: _obrigatorio,
            ),

            const SizedBox(height: 14),

            CampoFormulario(
              controller: _genero,
              label: 'Gênero',
              validator: _obrigatorio,
            ),

            const SizedBox(height: 14),

            CampoFormulario(
              controller: _plataforma,
              label: 'Plataforma',
              validator: _obrigatorio,
            ),

            const SizedBox(height: 14),

            CampoFormulario(
              controller: _nota,
              label: 'Nota (0 a 10)',
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _validarNota,
            ),

            const SizedBox(height: 14),

            CampoFormulario(
              controller: _descricao,
              label: 'Descrição',
              maxLines: 4,
              validator: _obrigatorio,
            ),

            const SizedBox(height: 20),

            FilledButton.icon(
              onPressed: _salvar,
              icon: const Icon(Icons.save),
              label: Text(
                editando ? 'Salvar alterações' : 'Adicionar jogo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
