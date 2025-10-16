# flutter_application_1

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Persistência local

Este projeto agora salva as rotas localmente usando `shared_preferences`.

- As rotas são serializadas em JSON e armazenadas com a chave `saved_routes_json`.
- Ao abrir o app, as rotas salvas são carregadas automaticamente.
- Ao adicionar ou editar uma rota, a lista é salva automaticamente.

Para testar localmente:

```powershell
flutter pub get
flutter run
```

Abra o app, crie/edite rotas e reinicie o app para verificar que as rotas persistem.
