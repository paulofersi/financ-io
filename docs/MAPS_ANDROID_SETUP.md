# Configurar Google Maps no Android (financ-io)

O erro `Authorization failure` significa que a **API Key** não está autorizada para **este app** (package + SHA-1).

## 1. Chave local (não versionada)

A chave **não fica no código**. Configure em `android/local.properties`:

```properties
MAPS_API_KEY=SUA_CHAVE_DO_GOOGLE_MAPS
```

Use o modelo em `android/local.properties.example` se ainda não tiver o arquivo.

## 2. Dados do app (restrições no Google Cloud)

| Campo | Valor |
|-------|--------|
| **Package name** | `com.paulofersi.financio` |
| **SHA-1 (debug)** | `D9:DA:53:69:72:27:8F:A5:4E:92:4F:0D:96:60:57:B7:E8:4F:9B:5E` |

## Passo a passo no Google Cloud Console

1. Abra [Google Cloud Console](https://console.cloud.google.com/) → projeto **financ-io**
2. **APIs e serviços** → **Biblioteca** → ative:
   - **Maps SDK for Android**
   - (recomendado) **Geocoding API** — endereço ao marcar pin
3. **APIs e serviços** → **Credenciais** → sua chave do Maps
4. Em **Restrições de aplicativo** → **Apps Android** → **Adicionar**:
   - Nome do pacote: `com.paulofersi.financio`
   - Impressão digital SHA-1: `D9:DA:53:69:72:27:8F:A5:4E:92:4F:0D:96:60:57:B7:E8:4F:9B:5E`
5. Em **Restrições de API** → **Restringir chave** → marque pelo menos:
   - Maps SDK for Android
   - Geocoding API *(opcional, para endereços)*
6. **Salvar** e aguarde **2–5 minutos**
7. Confirme que **faturamento** está ativo no projeto (Maps exige billing, mesmo no free tier)

## iOS

Copie `ios/Flutter/Secrets.example.xcconfig` para `ios/Flutter/Secrets.xcconfig` e defina a mesma `MAPS_API_KEY`.

## Teste rápido (só para validar)

Se quiser testar antes de restringir: em **Restrições de aplicativo** escolha **Nenhuma** temporariamente, salve, rode o app. Se o mapa aparecer, o problema é só a restrição Android/SHA-1 — volte a restringir com os dados da tabela acima.

## Rodar o app de novo

```bash
flutter clean
flutter pub get
flutter run
```

## Gerar SHA-1 de novo (se mudar de PC ou keystore)

```bash
cd android
gradlew signingReport
```

Procure a linha `SHA1:` em `Variant: debug`.
