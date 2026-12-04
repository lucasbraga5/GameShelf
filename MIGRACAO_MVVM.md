# Mobile II — base corrigida

## O que contém

- Camadas View, ViewModel, Repository e Service conectadas;
- persistência local do catálogo em JSON com `shared_preferences` / `SharedPreferencesAsync`;
- injeção de Repository em `CatalogoApp` para permitir testes de widget sem plugin nativo;
- testes unitários de ViewModel e do serviço, além de teste de widget.

## Aplicar na sua pasta Mobile II

1. Faça uma cópia de segurança da pasta atual `Mobile II`.
2. Extraia este pacote numa pasta temporária.
3. Copie `lib`, `test`, `pubspec.yaml`, `analysis_options.yaml` e `README.md` para a pasta do projeto Mobile II, substituindo os arquivos correspondentes.
4. **Não substitua nem apague** `android`, `ios`, `web`, `windows`, `linux`, `macos` ou `pubspec.lock` à mão. O Flutter atualizará o lockfile ao executar `flutter pub get`.
5. Abra o terminal na raiz do projeto (a pasta que contém `pubspec.yaml` e `android`) e rode:

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

## Limites conhecidos

Este pacote não é o projeto completo de plataforma: ele não inclui as pastas Android/iOS/Web/Windows do app. Elas devem permanecer na pasta Mobile II criada com Flutter. Firebase, autenticação, Firestore, API externa, recurso nativo e builds assinados continuam sendo etapas futuras.
