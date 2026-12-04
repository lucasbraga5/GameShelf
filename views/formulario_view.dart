
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/jogo.dart';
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

  late final TextEditingController _nome;
  late final TextEditingController _genero;
  late final TextEditingController _plataforma;
  late final TextEditingController _nota;
  late final TextEditingController _descricao;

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
    super.dispose();
  }

  Future<void> _escolherImagem() async {
    if (_selecionandoImagem) return;

    setState(() {
      _selecionandoImagem = true;
    });

    try {
      final imagem = await _picker.pickImage(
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
          content: Text('Não foi possível abrir a galeria.'),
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

  String? _obrigatorio(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Campo obrigatório';
    }

    return null;
  }

  String? _validarNota(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Informe uma nota';
    }

    final nota = double.tryParse(value.replaceAll(',', '.'));

    if (nota == null || nota < 0 || nota > 10) {
      return 'Use um número entre 0 e 10';
    }

    return null;
  }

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

  Widget _imagemPreview() {
    final imagem = _imagemUrl;

    if (imagem == null || imagem.isEmpty) {
      return _capaPadrao();
    }

    final uri = Uri.tryParse(imagem);

    final imagemOnline = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https');

    if (imagemOnline) {
      return Image.network(
        imagem,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _capaPadrao();
        },
      );
    }

    return Image.file(
      File(imagem),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _capaPadrao();
      },
    );
  }

  Widget _visualizacaoImagem() {
    final possuiImagem =
        _imagemUrl != null && _imagemUrl!.isNotEmpty;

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
          child: _imagemPreview(),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton.icon(
              onPressed: _selecionandoImagem
                  ? null
                  : _escolherImagem,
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

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final nota = double.parse(
      _nota.text.replaceAll(',', '.'),
    );

    final jogo = Jogo(
      id: widget.jogo?.id ??
          DateTime.now().microsecondsSinceEpoch,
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
              keyboardType:
                  const TextInputType.numberWithOptions(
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
                editando
                    ? 'Salvar alterações'
                    : 'Adicionar jogo',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
