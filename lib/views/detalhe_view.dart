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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalhes do jogo')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          CircleAvatar(
            radius: 48,
            child: Text(
              jogo.nome.substring(0, 1).toUpperCase(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            jogo.nome,
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          _Info(label: 'Gênero', value: jogo.genero),
          _Info(label: 'Plataforma', value: jogo.plataforma),
          _Info(label: 'Nota', value: '${jogo.nota.toStringAsFixed(1)}/10'),
          _Info(label: 'Descrição', value: jogo.descricao),
          const SizedBox(height: 16),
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

  const _Info({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
