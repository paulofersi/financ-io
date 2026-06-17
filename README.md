# Financ.io

App de controle financeiro pessoal com visual premium (dark mode, gradientes laranja/azul), arquitetura **MVVM** + **Firebase**.

## Stack

- Flutter 3.x + Dart
- Riverpod (estado)
- GoRouter (navegação)
- Firebase Auth (Google + E-mail) + Cloud Firestore
- fl_chart, flutter_animate, shimmer

## Executar

### 1. Chave do Google Maps (obrigatório para mapa/GPS)

A chave **não é versionada**. Configure localmente:

**Android** — copie o exemplo e edite:

```bash
copy android\local.properties.example android\local.properties
```

Adicione sua chave em `android/local.properties`:

```properties
MAPS_API_KEY=SUA_CHAVE_DO_GOOGLE_MAPS
```

**iOS** — copie o exemplo:

```bash
copy ios\Flutter\Secrets.example.xcconfig ios\Flutter\Secrets.xcconfig
```

Edite `ios/Flutter/Secrets.xcconfig` com a mesma chave. Detalhes: **[docs/MAPS_ANDROID_SETUP.md](docs/MAPS_ANDROID_SETUP.md)**.

### 2. Rodar o app

```bash
flutter pub get
flutter run
```

## Autenticação

O login principal é via **Google**. Após autenticar, os dados são salvos no **Firestore** em:

```
users/{userId}
  ├── salaries/{salaryId}
  ├── transactions/{transactionId}
  └── categories/{categoryId}
```

Na primeira entrada, as categorias padrão são criadas automaticamente no Firestore.

### Firebase Console

1. Ative **Authentication** → provedor **Google**
2. Ative **Cloud Firestore**
3. Publique as regras de `firestore.rules`
4. No Android: confirme que `google-services.json` está em `android/app/`

### Google Maps

A chave fica só em `android/local.properties` e `ios/Flutter/Secrets.xcconfig` (ambos no `.gitignore`). Se o mapa ficar em branco, veja **[docs/MAPS_ANDROID_SETUP.md](docs/MAPS_ANDROID_SETUP.md)**.

## Estrutura

```
lib/
├── core/           # tema, rotas, providers, utils
├── data/           # models, repositories firebase
├── domain/         # entities, contratos
├── presentation/   # telas e viewmodels por feature
└── shared/         # widgets reutilizáveis
```

## Funcionalidades

- Autenticação Google (principal) e e-mail/senha
- Dashboard com cards, gráficos e transações recentes
- CRUD de transações (entradas/saídas) no Firestore
- Salário mensal
- Mapa financeiro (pins + bottom sheet)
- Relatórios com gráficos
- Perfil e logout
