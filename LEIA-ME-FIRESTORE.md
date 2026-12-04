# GameShelf — layout de referência + Firebase por usuário

Este pacote integra o layout da imagem enviada com autenticação e armazenamento separado por usuário no Cloud Firestore.

## Conteúdo
- Tela do catálogo com cabeçalho, painel de contagem, cartões roxos, notas verde-menta e grade adaptável.
- Login e cadastro por e-mail/senha.
- Logout pelo menu “Minha Coleção”.
- Exclusão com confirmação.
- Firestore no caminho `usuarios/{uid}/jogos/{id}`.
- Repositório isolado por UID autenticado.
- Testes existentes da base MVVM.

## Aplicar
1. Faça uma cópia de segurança da pasta `chat`.
2. Extraia este ZIP.
3. Copie `lib`, `test`, `pubspec.yaml` e `analysis_options.yaml` para a pasta `chat`, substituindo os arquivos.
4. Copie `firestore.rules` para a raiz do projeto.
5. Preserve `android/`, `google-services.json` e `firebase_options.dart` que já estão configurados no projeto.
6. No Firebase Console do projeto `mobile-6890`, crie o Firestore Database.
7. Publique no Firestore a regra do arquivo `firestore.rules`.
8. Na raiz `chat`, execute:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Separação por usuário
O AuthGate observa `FirebaseAuth.instance.authStateChanges()`. Para cada UID autenticado, cria uma ViewModel com `JogosRepositoryFirestore(uid: uid)`. Os documentos ficam em `usuarios/{uid}/jogos/{id}` e as regras impedem acesso cruzado entre usuários.

## Dados antigos
Os jogos que estavam no SharedPreferences não são transferidos automaticamente. A coleção no Firestore inicia separada para cada conta. Faça a migração manual apenas para a conta que é dona desses dados, se precisar preservar a coleção antiga.

## Observação
Este ZIP é uma atualização de código, não inclui as pastas de plataforma. Não substitua a pasta Android nem o arquivo `google-services.json`.
