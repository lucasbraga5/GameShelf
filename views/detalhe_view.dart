
import 'dart:io';

import 'package:flutter/material.dart';

import '../models/jogo.dart';

class DetalheView extends StatelessWidget {
  final Jogo jogo;
  final VoidCallback onEdit;

  const DetalheView({
    super.key,
    required this.jogo,
    required this.onEdit,
  });

  Widget _capaPadrao(String letra) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF7041B8),
            Color(0xFF33204F),
          ],
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        letra,
        style: const TextStyle(
          fontSize: 70,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _construirCapa(String letra) {
    final imagem = jogo.imagemUrl;

    if (imagem == null || imagem.trim().isEmpty) {
      return _capaPadrao(letra);
    }

    final uri = Uri.tryParse(imagem);

    final imagemOnline = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https');

    if (imagemOnline) {
      return Image.network(
        imagem,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _capaPadrao(letra);
        },
      );
    }

    return Image.file(
      File(imagem),
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _capaPadrao(letra);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final letra = jogo.nome.trim().isEmpty
        ? '?'
        : jogo.nome.trim()[0].toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes do jogo'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Container(
              width: 190,
              height: 250,
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x447D4BD4),
                    blurRadius: 18,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: _construirCapa(letra),
            ),
          ),

          const SizedBox(height: 22),

          Text(
            jogo.nome,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: Color(0xFFF4F0FA),
            ),
          ),

          const SizedBox(height: 24),

          _Info(
            label: 'Gênero',
            value: jogo.genero,
          ),

          _Info(
            label: 'Plataforma',
            value: jogo.plataforma,
          ),

          _Info(
            label: 'Nota',
            value: '${jogo.nota.toStringAsFixed(1)}/10',
          ),

          _Info(
            label: 'Descrição',
            value: jogo.descricao,
          ),

          const SizedBox(height: 20),

          FilledButton.icon(
            onPressed: onEdit,
            icon: const Icon(Icons.edit),
            label: const Text('Editar jogo'),
          ),
        ],
      ),
    );
  }
}

class _Info extends StatelessWidget {
  final String label;
  final String value;

  const _Info({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: const Color(0xFF1B1926),
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        title: Text(
          label,
          style: const TextStyle(
            color: Color(0xFFAAA3B7),
            fontSize: 13,
          ),
        ),
        subtitle: Text(
          value,
          style: const TextStyle(
            color: Color(0xFFF4F0FA),
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
