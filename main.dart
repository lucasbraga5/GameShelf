import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'repositories/jogos_repository.dart';
import 'services/local_jogos_service.dart';
import 'viewmodels/catalogo_viewmodel.dart';
import 'views/auth_gate.dart';
import 'views/catalogo_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const CatalogoApp());
}

class CatalogoApp extends StatefulWidget {
  const CatalogoApp({super.key, this.repository, this.requireAuth = true});

  final JogosRepository? repository;
  final bool requireAuth;

  @override
  State<CatalogoApp> createState() => _CatalogoAppState();
}

class _CatalogoAppState extends State<CatalogoApp> {
  late final CatalogoViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    final repository = widget.repository ?? JogosRepositoryLocal(LocalJogosService());
    _viewModel = CatalogoViewModel(repository);
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF8B5CF6), brightness: Brightness.dark);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GameShelf',
      theme: ThemeData(
        colorScheme: scheme,
        scaffoldBackgroundColor: const Color(0xFF11111B),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF191927)),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(filled: true),
      ),
      home: widget.requireAuth
          ? AuthGate(catalogoViewModel: _viewModel)
          : CatalogoView(viewModel: _viewModel),
    );
  }
}
