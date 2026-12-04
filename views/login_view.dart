
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final _email = TextEditingController();
  final _senha = TextEditingController();
  final _confirmarSenha = TextEditingController();

  bool _cadastro = false;
  bool _carregando = false;
  bool _ocultarSenha = true;
  bool _ocultarConfirmacao = true;

  String? _erro;

  static const _roxo = Color(0xFF9B75FF);
  static const _menta = Color(0xFF65E6C4);
  static const _fundo = Color(0xFF0D0B16);

  Future<void> _enviar() async {
    final email = _email.text.trim();
    final senha = _senha.text;

    if (email.isEmpty || senha.isEmpty) {
      setState(() => _erro = 'Preencha o e-mail e a senha.');
      return;
    }

    if (_cadastro && _confirmarSenha.text.isEmpty) {
      setState(() => _erro = 'Repita sua senha para confirmar.');
      return;
    }

    if (_cadastro && senha != _confirmarSenha.text) {
      setState(() => _erro = 'As senhas não coincidem. Confira os dois campos.');
      return;
    }

    if (_cadastro && senha.length < 6) {
      setState(() => _erro = 'A senha precisa ter pelo menos 6 caracteres.');
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      if (_cadastro) {
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: senha,
        );
      } else {
        await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: senha,
        );
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _erro = _mensagem(e.code));
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _erro =
              'Não foi possível concluir. Verifique sua conexão.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }

  String _mensagem(String code) {
    switch (code) {
      case 'email-already-in-use':
        return 'Este e-mail já possui uma conta.';
      case 'invalid-email':
        return 'Digite um e-mail válido.';
      case 'weak-password':
        return 'A senha é muito fraca. Use pelo menos 6 caracteres.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'E-mail ou senha incorretos.';
      case 'network-request-failed':
        return 'Sem conexão com a internet.';
      case 'too-many-requests':
        return 'Muitas tentativas. Aguarde um pouco e tente novamente.';
      default:
        return 'Ocorreu um erro. Tente novamente.';
    }
  }

  void _alternarModo() {
    setState(() {
      _cadastro = !_cadastro;
      _erro = null;
      _senha.clear();
      _confirmarSenha.clear();
    });
  }

  @override
  void dispose() {
    _email.dispose();
    _senha.dispose();
    _confirmarSenha.dispose();
    super.dispose();
  }

  InputDecoration _decoracao(
    String label,
    IconData icone, {
    Widget? sufixo,
  }) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icone, color: const Color(0xFFB7A5E8)),
      suffixIcon: sufixo,
      filled: true,
      fillColor: const Color(0xFF1A1725),
      labelStyle: const TextStyle(color: Colors.white60),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 18,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFF353044)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: _roxo, width: 1.5),
      ),
    );
  }

  Widget _campoSenha() {
    return TextField(
      controller: _senha,
      obscureText: _ocultarSenha,
      autofillHints: [
        _cadastro
            ? AutofillHints.newPassword
            : AutofillHints.password,
      ],
      decoration: _decoracao(
        'Senha',
        Icons.lock_outline,
        sufixo: IconButton(
          tooltip: _ocultarSenha ? 'Mostrar senha' : 'Ocultar senha',
          icon: Icon(
            _ocultarSenha
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          onPressed: () {
            setState(() => _ocultarSenha = !_ocultarSenha);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _fundo,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(26, 26, 26, 30),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 56,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 76,
                            height: 76,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [
                                  _roxo,
                                  Color(0xFF6942C5),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: _roxo.withValues(alpha: 0.25),
                                  blurRadius: 28,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.sports_esports_rounded,
                              color: Colors.white,
                              size: 39,
                            ),
                          ),
                        ),

                        const SizedBox(height: 18),

                        const Text(
                          'GAMESHELF',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            letterSpacing: 3.2,
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                            color: _menta,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          _cadastro
                              ? 'Monte sua coleção.'
                              : 'Seus jogos.\nSeu universo.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 31,
                            height: 1.12,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.7,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          _cadastro
                              ? 'Crie sua conta e organize seus jogos em um só lugar.'
                              : 'Entre para continuar de onde sua diversão parou.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),

                        const SizedBox(height: 30),

                        Container(
                          padding: const EdgeInsets.all(22),
                          decoration: BoxDecoration(
                            color: const Color(0xFF15121F),
                            borderRadius: BorderRadius.circular(25),
                            border: Border.all(
                              color: const Color(0xFF332B45),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _cadastro
                                        ? Icons.person_add_alt_1_rounded
                                        : Icons.login_rounded,
                                    color: _roxo,
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    _cadastro
                                        ? 'Criar conta'
                                        : 'Acessar minha conta',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 22),

                              TextField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                autofillHints: const [
                                  AutofillHints.email,
                                ],
                                decoration: _decoracao(
                                  'E-mail',
                                  Icons.mail_outline_rounded,
                                ),
                              ),

                              const SizedBox(height: 15),

                              _campoSenha(),

                              if (_cadastro) ...[
                                const SizedBox(height: 15),

                                TextField(
                                  controller: _confirmarSenha,
                                  obscureText: _ocultarConfirmacao,
                                  autofillHints: const [
                                    AutofillHints.newPassword,
                                  ],
                                  decoration: _decoracao(
                                    'Repita sua senha',
                                    Icons.verified_user_outlined,
                                    sufixo: IconButton(
                                      tooltip: _ocultarConfirmacao
                                          ? 'Mostrar senha'
                                          : 'Ocultar senha',
                                      icon: Icon(
                                        _ocultarConfirmacao
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                      ),
                                      onPressed: () {
                                        setState(() {
                                          _ocultarConfirmacao =
                                              !_ocultarConfirmacao;
                                        });
                                      },
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 9),

                                const Text(
                                  'Use pelo menos 6 caracteres.',
                                  style: TextStyle(
                                    color: Colors.white54,
                                    fontSize: 12,
                                  ),
                                ),
                              ] else ...[
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _carregando
                                        ? null
                                        : _recuperarSenha,
                                    child: const Text(
                                      'Esqueci minha senha',
                                      style: TextStyle(color: _menta),
                                    ),
                                  ),
                                ),
                              ],

                              if (_erro != null) ...[
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF3B1F2A),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    _erro!,
                                    style: const TextStyle(
                                      color: Color(0xFFFFA6B5),
                                    ),
                                  ),
                                ),
                              ],

                              const SizedBox(height: 18),

                              SizedBox(
                                height: 54,
                                child: FilledButton(
                                  onPressed: _carregando ? null : _enviar,
                                  style: FilledButton.styleFrom(
                                    backgroundColor: _roxo,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: _carregando
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : Text(
                                          _cadastro
                                              ? 'Criar minha conta'
                                              : 'Entrar no GameShelf',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                          ),
                                        ),
                                ),
                              ),

                              const SizedBox(height: 14),

                              const Row(
                                children: [
                                  Expanded(
                                    child: Divider(
                                      color: Color(0xFF383246),
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Text(
                                      'OU',
                                      style: TextStyle(
                                        color: Colors.white38,
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Divider(
                                      color: Color(0xFF383246),
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              TextButton(
                                onPressed: _carregando
                                    ? null
                                    : _alternarModo,
                                child: Text(
                                  _cadastro
                                      ? 'Já tem uma conta? Faça login'
                                      : 'Ainda não tem conta? Cadastre-se',
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    color: _menta,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 22),

                        const Text(
                          'SUA BIBLIOTECA GAMER, DO SEU JEITO.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white30,
                            fontSize: 10,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _recuperarSenha() async {
    final email = _email.text.trim();

    if (email.isEmpty) {
      setState(() {
        _erro = 'Informe seu e-mail para receber o link de redefinição.';
      });
      return;
    }

    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (mounted) {
        setState(() {
          _erro = 'Enviamos um link de redefinição para seu e-mail.';
        });
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        setState(() => _erro = _mensagem(e.code));
      }
    } finally {
      if (mounted) {
        setState(() => _carregando = false);
      }
    }
  }
}
