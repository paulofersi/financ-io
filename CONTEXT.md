# Contexto do Projeto — App de Finanças Flutter

> **Stack:** MVVM + Firebase · **Inspiração:** Nubank, Revolut, Mobills  
> Documento de referência para desenvolvimento e uso no Cursor.

---

## Índice

1. [Objetivo do App](#objetivo-do-app)
2. [Stack Principal](#stack-principal)
3. [Arquitetura](#arquitetura)
4. [Funcionalidades](#funcionalidades)
5. [Firestore Database](#firestore-database)
6. [Tema Visual](#tema-visual)
7. [Navegação e Animações](#navegação-e-animações)
8. [Responsividade e Segurança](#responsividade-e-segurança)
9. [Estados da Aplicação](#estados-da-aplicação)
10. [Repositórios e ViewModels](#repositórios-e-viewmodels)
11. [Features Futuras](#features-futuras)
12. [Pacotes Recomendados](#pacotes-recomendados)
13. [Fluxo do Usuário](#fluxo-do-usuário)
14. [Diretrizes para o Cursor](#diretrizes-para-o-cursor)
15. [Extras Visuais](#extras-visuais-importantes)

---

## Objetivo do App

Criar um aplicativo mobile moderno de **controle financeiro pessoal**, com visual premium (referência enviada pelo time) e experiência de fintech.

| Meta | Descrição |
|------|-----------|
| **Visual** | Design minimalista, cartões com gradientes, sombras suaves, dark mode elegante |
| **UX** | UI fluida, dashboard intuitivo, cadastro rápido de receitas e despesas |
| **Organização** | Categorias, geolocalização das movimentações |
| **Backend** | Sincronização em tempo real com Firebase |

**Sensação desejada:** sofisticação, fluidez, clareza visual, premium e simplicidade — inspirado em Revolut, Nubank, Monzo, Linear e Stripe Dashboard.

---

## Stack Principal

### Frontend

| Tecnologia | Uso |
|------------|-----|
| Flutter 3.x | Framework UI |
| Dart | Linguagem |
| **MVVM** | Arquitetura |
| Riverpod (preferencial) ou Provider | Estado |
| GoRouter | Navegação |
| Firebase Auth | Autenticação |
| Cloud Firestore | Banco em tempo real |
| Firebase Storage | Anexos (futuro) |
| Geolocator + Google Maps Flutter | Localização e mapa |
| Intl, Flutter Animate, Lottie, Cached Network Image | Utilidades e polish |

### Arquitetura — MVVM

Separação clara de responsabilidades:

```text
lib/
├── core/          # constantes, tema, rotas, serviços, utils
├── data/          # models, repositories, datasources, firebase
├── domain/        # entities, usecases, contratos de repository
├── presentation/  # telas, viewmodels, UI por feature
└── shared/        # widgets, componentes, dialogs reutilizáveis
```

```mermaid
flowchart LR
  UI[Presentation] --> VM[ViewModel]
  VM --> UC[Use Cases]
  UC --> REPO[Repository]
  REPO --> DS[DataSource / Firebase]
```

---

## Arquitetura

### Estrutura completa de pastas

```text
lib/
├── main.dart
│
├── core/
│   ├── constants/
│   ├── theme/
│   ├── routes/
│   ├── services/
│   ├── utils/
│   └── extensions/
│
├── data/
│   ├── models/
│   ├── repositories/
│   ├── datasources/
│   └── firebase/
│
├── domain/
│   ├── entities/
│   ├── usecases/
│   └── repositories/
│
├── presentation/
│   ├── auth/
│   ├── dashboard/
│   ├── transactions/
│   ├── categories/
│   ├── salary/
│   ├── profile/
│   ├── maps/
│   └── settings/
│
├── shared/
│   ├── widgets/
│   ├── components/
│   ├── dialogs/
│   └── animations/
│
└── firebase_options.dart
```

---

## Funcionalidades

### 1. Autenticação Firebase

| Ação | Detalhes |
|------|----------|
| **Login** | E-mail e senha, Google Login |
| **Recuperação** | Esqueci minha senha |
| **Sessão** | Persistência automática |
| **Cadastro** | Nome, e-mail, senha *(foto de perfil — futuro)* |

---

### 2. Dashboard Principal

Tela inspirada na referência visual do projeto.

#### Componentes

| Bloco | Conteúdo |
|-------|----------|
| **Header** | Saudação, avatar, saldo total, mês atual |
| **Card financeiro** | Total em conta, receita/despesa do mês, economia, mini gráfico |
| **Cards secundários** | Salário atual, gastos por categoria, entradas extras, últimas transações |
| **Gráficos** | Pizza por categoria, linha de evolução mensal, barras comparativas |

---

### 3. Controle de Salário

- **Cadastro mensal:** salário base, data de recebimento, observações
- **Regras:** apenas 1 salário principal por mês; histórico editável

---

### 4. Entradas Extras

**Exemplos:** freelance, venda, comissão, reembolso.

| Campo | Tipo |
|-------|------|
| título | texto |
| valor | numérico |
| categoria | referência |
| descrição | texto |
| data | data |
| localização | geo *(opcional)* |

---

### 5. Saídas / Despesas

**Exemplos:** alimentação, transporte, assinaturas, mercado, saúde, lazer.

| Campo | Tipo |
|-------|------|
| título | texto |
| valor | numérico |
| categoria | referência |
| descrição | texto |
| data | data |
| pagamento | PIX / cartão / dinheiro |
| localização | geo |
| anexos | *(futuro)* |

---

### 6. Geolocalização

Cada movimentação pode:

- Salvar `latitude` / `longitude`
- Salvar endereço formatado
- Exibir no mapa

**Exemplo de exibição:**

```text
McDonald's — R$ 42,00
Local: Av. Brasil, 2500
```

---

### 7. Mapa Financeiro

- Google Maps com pins de gastos
- Heatmap financeiro
- Filtro por categoria
- Bottom sheet ao tocar no pin *(ver Extras Visuais)*

---

## Firestore Database

### Visão das coleções

```text
users/{userId}
  ├── salaries/{salaryId}
  ├── transactions/{transactionId}
  └── categories/{categoryId}
```

### Schemas

#### `users/{userId}`

```json
{
  "name": "",
  "email": "",
  "photoUrl": "",
  "createdAt": "",
  "themeMode": "dark"
}
```

#### `users/{userId}/salaries/{salaryId}`

```json
{
  "amount": 5000,
  "month": 5,
  "year": 2026,
  "receivedAt": "Timestamp",
  "createdAt": "Timestamp"
}
```

#### `users/{userId}/transactions/{transactionId}`

```json
{
  "type": "income",
  "title": "Freelance",
  "amount": 800,
  "categoryId": "freela",
  "description": "",
  "date": "Timestamp",
  "paymentMethod": "pix",
  "location": {
    "latitude": 0,
    "longitude": 0,
    "address": ""
  },
  "createdAt": "Timestamp"
}
```

> `type`: `"income"` (entrada) ou `"expense"` (saída).

#### `users/{userId}/categories/{categoryId}`

```json
{
  "name": "Alimentação",
  "icon": "restaurant",
  "color": "#FF6B00",
  "type": "expense"
}
```

> `type` da categoria: `"income"` ou `"expense"`.

### Categorias padrão (seed)

| Entradas | Saídas |
|----------|--------|
| Salário | Alimentação |
| Freelance | Transporte |
| Investimentos | Mercado |
| Comissão | Saúde |
| Venda | Educação |
| | Streaming |
| | Moradia |
| | Lazer |

---

## Tema Visual

Baseado na referência: preto profundo, gradientes laranja/vermelho, azul neon suave, cards arredondados, glassmorphism leve.

### Dark Theme

| Token | Cor |
|-------|-----|
| `background` | `#070707` |
| `surface` | `#111111` |
| `card` | `#1A1A1A` |
| `primary` | `#FF6B00` |
| `secondary` | `#FF8A3D` |
| `accentBlue` | `#4D8DFF` |
| `success` | `#00C853` |
| `danger` | `#FF5252` |
| `textPrimary` | `#FFFFFF` |
| `textSecondary` | `#A0A0A0` |

### Light Theme

| Token | Cor |
|-------|-----|
| `background` | `#F5F7FA` |
| `surface` | `#FFFFFF` |
| `card` | `#FFFFFF` |
| `primary` | `#FF6B00` |
| `secondary` | `#FF8A3D` |
| `textPrimary` | `#1A1A1A` |
| `textSecondary` | `#6B7280` |

### Componentes visuais

| Elemento | Diretriz |
|----------|----------|
| **Cards** | Bordas 24px, gradientes suaves, shadow blur, micro animações |
| **Botões** | Rounded, glow discreto, feedback tátil |
| **Inputs** | Fundo translúcido, ícones minimalistas, bordas suaves |

---

## Navegação e Animações

### Bottom Navigation

| Aba | Rota lógica |
|-----|-------------|
| Home | Dashboard |
| Transações | Lista / CRUD |
| Mapa | Mapa financeiro |
| Relatórios | Gráficos e resumos |
| Perfil | Conta e configurações |

### Animações recomendadas

- Hero animations
- Fade, slide, scale
- `AnimatedContainer`
- **Flutter Animate** para transições de tela

---

## Responsividade e Segurança

### Plataformas

- Android
- iOS
- Tablets

### Firebase Security Rules

Usuário só acessa seus próprios dados:

```javascript
match /users/{userId} {
  allow read, write: if request.auth.uid == userId;
}
```

> Aplicar regras equivalentes em subcoleções (`salaries`, `transactions`, `categories`).

---

## Estados da Aplicação

| Estado | Comportamento |
|--------|---------------|
| **Loading** | Skeletons, shimmer |
| **Empty** | Ilustrações minimalistas + CTA |
| **Error** | Toast moderno + botão retry |

**Obrigatório:** loading e error em **todas** as requisições assíncronas.

---

## Repositórios e ViewModels

### Repositórios

| Repository | Métodos principais |
|------------|-------------------|
| `AuthRepository` | `signIn`, `signUp`, `signOut`, `resetPassword` |
| `TransactionRepository` | `create`, `update`, `delete`, `getTransactions` |
| `SalaryRepository` | `createSalary`, `getMonthlySalary` |

### ViewModels

| ViewModel | Responsabilidade |
|-----------|------------------|
| `AuthViewModel` | Login, cadastro, sessão |
| `DashboardViewModel` | Resumo financeiro, saldo, estatísticas |
| `TransactionViewModel` | CRUD, filtros, categorias |

---

## Features Futuras

### V2 (roadmap)

- OCR de comprovantes
- IA para análise financeira
- Metas financeiras
- Parcelamentos
- Exportação PDF
- Widgets Android / iOS
- Sincronização offline
- Open Finance

---

## Pacotes Recomendados

### Firebase

```yaml
firebase_core:
firebase_auth:
cloud_firestore:
firebase_storage:
google_sign_in:
```

### Estado

```yaml
flutter_riverpod:
```

### UI

```yaml
flutter_animate:
glassmorphism:
fl_chart:
lottie:
```

### Localização

```yaml
geolocator:
geocoding:
google_maps_flutter:
```

### Utilidades

```yaml
intl:
uuid:
freezed:
json_serializable:
```

---

## Fluxo do Usuário

### Primeiro acesso

```mermaid
flowchart TD
  A[Splash] --> B[Login]
  B --> C[Cadastro]
  C --> D[Dashboard vazio]
  D --> E[Criar salário]
  E --> F[Adicionar transações]
  F --> G[Dashboard completo]
```

---

## Diretrizes para o Cursor

O projeto **deve**:

| Regra | Detalhe |
|-------|---------|
| Arquitetura | MVVM rigoroso + repository pattern |
| Firebase | Modularizado em `data/firebase` |
| UI | Widgets reutilizáveis, **sem lógica de negócio na UI** |
| Tema | Centralizado em `core/theme` |
| Dados | Models tipados, streams do Firestore |
| Qualidade | Clean code, escalável |
| Estados | Loading / error em todas as requisições |

---

## Extras Visuais Importantes

### Home

- Card principal com gradiente animado
- Gráfico suave
- Lista de transações com ícones coloridos por categoria
- FAB moderno
- Blur no AppBar

### Transações

- Swipe actions (editar / excluir)
- Filtros animados
- Busca instantânea

### Mapa

- Pins personalizados por categoria
- Bottom sheet moderna ao tocar no pin

---

*Última atualização: documento de contexto do projeto `financ_io`.*
