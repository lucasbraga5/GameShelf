import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../repositories/jogos_repository_firestore.dart';
import '../viewmodels/catalogo_viewmodel.dart';
import 'catalogo_view.dart';
import 'login_view.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Color(0xFF0D0B14),
            body: Center(
              child: CircularProgressIndicator(color: Color(0xFF9B72F2)),
            ),
          );
        }
        if (snapshot.hasError) {
          return const Scaffold(
            backgroundColor: Color(0xFF0D0B14),
            body: Center(
              child: Text('Não foi possível verificar sua sessão.'),
            ),
          );
        }
        final user = snapshot.data;
        if (user == null) return const LoginView();
        return _CatalogoDoUsuario(
          key: ValueKey(user.uid),
          uid: user.uid,
        );
      },
    );
  }
}

class _CatalogoDoUsuario extends StatefulWidget {
  const _CatalogoDoUsuario({super.key, required this.uid});
  final String uid;

  @override
  State<_CatalogoDoUsuario> createState() => _CatalogoDoUsuarioState();
}

class _CatalogoDoUsuarioState extends State<_CatalogoDoUsuario> {
  late final CatalogoViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = CatalogoViewModel(
      JogosRepositoryFirestore(uid: widget.uid),
    );
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CatalogoView(viewModel: _viewModel);
  }
}
