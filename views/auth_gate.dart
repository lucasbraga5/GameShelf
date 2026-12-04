import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../viewmodels/catalogo_viewmodel.dart';
import 'catalogo_view.dart';
import 'login_view.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, required this.catalogoViewModel});
  final CatalogoViewModel catalogoViewModel;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasData) return CatalogoView(viewModel: catalogoViewModel);
        return const LoginView();
      },
    );
  }
}
