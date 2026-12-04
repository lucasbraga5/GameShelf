
import 'dart:io';

import 'package:flutter/material.dart';
import '../models/jogo.dart';

class JogoCard extends StatelessWidget {
  final Jogo jogo;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const JogoCard({
    super.key,
    required this.jogo,
    required this.onTap,
    required this.onDelete,
  });

  Widget _capaPadrao(String letra) {
    return Container(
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
      child: Stack(
        children: [
          const Positioned(
            top: 9,
            right: 9,
            child: Icon(
              Icons.sports_esports,
              size: 17,
              color: Color(0x667D65A8),
            ),
          ),
          Center(
            child: Text(
              letra,
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const Positioned(
            bottom: 8,
            left: 0,
            right: 0,
            child: Text(
              'GAME',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9,
                letterSpacing: 2,
                color: Color(0xFFDED0F7),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirCapa(String letra) {
    final imagem = jogo.imagemUrl;

    if (imagem == null || imagem.isEmpty) {
      return _capaPadrao(letra);
    }

    final uri = Uri.tryParse(imagem);

    final imagemOnline = uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https');

    if (imagemOnline) {
      return Image.network(
        imagem,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _capaPadrao(letra);
        },
      );
    }

    return Image.file(
      File(imagem),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _capaPadrao(letra);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    const roxo = Color(0xFF9B72F2);
    const mint = Color(0xFF63E6C5);

    final letra = jogo.nome.trim().isEmpty
        ? '?'
        : jogo.nome.trim()[0].toUpperCase();

    return Material(
      color: const Color(0xFF1B1926),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: const Color(0xFF302B3D),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 88,
                height: 124,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x337D4BD4),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: _construirCapa(letra),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      jogo.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFFF4F0FA),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${jogo.genero}  •  ${jogo.plataforma}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFAAA3B7),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: mint,
                          size: 19,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          jogo.nota.toStringAsFixed(1),
                          style: const TextStyle(
                            color: mint,
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        const Text(
                          ' / 10',
                          style: TextStyle(
                            color: Color(0xFFAAA3B7),
                            fontSize: 11,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Excluir jogo',
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints.tightFor(
                            width: 34,
                            height: 34,
                          ),
                          onPressed: onDelete,
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                          ),
                          color: const Color(0xFFE89AAB),
                        ),
                        const SizedBox(width: 2),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          color: roxo,
                          size: 19,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
