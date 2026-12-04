
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';
import 'repositories/jogos_repository.dart';
import 'services/local_jogos_service.dart';
import 'viewmodels/catalogo_viewmodel.dart';
import 'views/auth_gate.dart';
import 'views/catalogo_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const CatalogoApp());
}

class CatalogoApp extends StatefulWidget {
  const CatalogoApp({
    super.key,
    this.repository,
    this.requireAuth = true,
  });

  final JogosRepository? repository;
  final bool requireAuth;

  @override
  State<CatalogoApp> createState() => _CatalogoAppState();
}

class _CatalogoAppState extends State<CatalogoApp> {
  CatalogoViewModel? _viewModel;

  @override
  void initState() {
    super.initState();

    if (!widget.requireAuth) {
      _viewModel = CatalogoViewModel(
        widget.repository ??
            JogosRepositoryLocal(LocalJogosService()),
      );
    }
  }

  @override
  void dispose() {
    _viewModel?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF0D0B14);

    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF9B72F2),
      brightness: Brightness.dark,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GameShelf',
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: Color(0xFFF5F1FB),
          elevation: 0,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
        ),
      ),
      home: widget.requireAuth
          ? const AuthGate()
          : CatalogoView(viewModel: _viewModel!),
    );
  }
}
