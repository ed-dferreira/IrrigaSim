<p align="center">
  <img src="web/icons/Icon-192.png" width="140" alt="IrrigaSIM" />
</p>

<h1 align="center">IrrigaSIM 💧</h1>

<p align="center">
  <strong>Simulação e ensino de irrigação por superfície</strong><br />
  Sulcos · Faixas · Inundação/Bacias
</p>

<p align="center">
  <a href="https://flutter.dev/"><img src="https://img.shields.io/badge/Flutter-stable-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter" /></a>
  <a href="https://dart.dev/"><img src="https://img.shields.io/badge/Dart-3.13-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart" /></a>
  <a href="https://riverpod.dev/"><img src="https://img.shields.io/badge/Riverpod-2.6-2E7D32?style=flat-square" alt="Riverpod" /></a>
  <a href="#"><img src="https://img.shields.io/badge/Plataformas-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Windows%20%7C%20Linux-3DDC84?style=flat-square" alt="Android, iOS, Web, Windows e Linux" /></a>
  <a href="#"><img src="https://img.shields.io/badge/Offline--first-100%25-1565C0?style=flat-square" alt="Offline-first" /></a>
</p>

---

O **IrrigaSIM** é um aplicativo **Flutter/Dart** para simulação didática e dimensionamento
preliminar de **irrigação por superfície**. O usuário configura solo, cultura, clima, geometria e
operação em um assistente guiado e recebe indicadores de desempenho, balanço hídrico e gráficos
para interpretar o cálculo.

O app foi pensado para uso em sala de aula e em campo: funciona **integralmente offline**, não exige
cadastro, login ou backend e mantém perfil, preferências e cenários salvos no próprio dispositivo.

> **Público-alvo:** estudantes de Agronomia e Engenharia Agrícola, professores, extensionistas e
> técnicos que precisam comparar alternativas de irrigação superficial.

---

## 📌 Sumário

- [Recursos](#-recursos)
- [Métodos suportados](#-métodos-suportados)
- [Fluxo de uso](#-fluxo-de-uso)
- [Fundamentação dos cálculos](#-fundamentação-dos-cálculos)
- [Arquitetura e tecnologias](#-arquitetura-e-tecnologias)
- [Estrutura do projeto](#-estrutura-do-projeto)
- [Como executar](#-como-executar)
- [Testes e análise estática](#-testes-e-análise-estática)
- [Build e release](#-build-e-release)
- [Git e contribuição](#-git-e-contribuição)
- [Documentação](#-documentação)
- [Autoria e uso acadêmico](#-autoria-e-uso-acadêmico)

---

## 🚀 Recursos

### Simulação guiada

- 🌾 **Três métodos de irrigação superficial**: sulcos, faixas e inundação/bacias.
- 🧙 **Assistentes em etapas**, com confirmação obrigatória de cada etapa antes do cálculo:
    - **Sulcos:** 7 etapas (área/geometria, solo, cultura, clima, avanço, operação e revisão).
    - **Faixas:** 8 etapas (inclui dimensões da faixa e avanço/manejo).
    - **Inundação:** 8 etapas (regime, área, tabuleiro/taipa, solo, cultura, clima, operação e
      revisão).
- 📋 **Etapa de revisão** com pendências e botão **Calcular** liberado somente após as confirmações.
- 🧪 **Dados de campo**: ensaio de avanço, ensaio de entrada e saída, erosão, recessão e presets de
  solo/cultura quando aplicável.
- 🌱 **Presets de cultura e clima**, incluindo demanda por evapotranspiração e lâmina requerida.

### Resultados e visualizações

- 📊 **Gráficos** de avanço da água, infiltração, tempo de oportunidade, balanço hídrico, perfil
  longitudinal, barras de desempenho e comparação entre cenários.
- 🧮 **Indicadores de desempenho**:
    - **Ea** — Eficiência de aplicação;
    - **Er** — Eficiência de requerimento;
    - **CUC** — Coeficiente de uniformidade de Christiansen;
    - **DU** — Uniformidade de distribuição;
    - Eficiência de distribuição, perdas por percolação e escoamento, entre outras métricas do
      método.
- 🧾 **Auditoria do cálculo**: seções que distinguem dados informados, valores calculados,
  hipóteses e alertas.
- 🗺️ **Vista do terreno** para representar o traçado e a geometria do método.
- 💧 **Recomendações orientativas**, como busca de alternativas de vazão em faixas e avaliação de
  comprimento em sulcos.

### Cenários

- 🗂️ **Histórico local** com busca por nome ou método, detalhes, edição e exclusão.
- ⚖️ **Comparação lado a lado** de dois ou mais cenários **do mesmo método**, com destaque das
  melhores métricas e gráficos comparativos.
- 📥 **Importação de CSV** gerado pelo próprio IrrigaSIM, com revisão antes de salvar.
- 📤 **Exportação em CSV e PDF A4**, com compartilhamento nativo no Android/iOS, diálogo de gravação
  em plataformas com seletor de arquivos e download no navegador.
- 🌱 **Cenários de exemplo** semeados na primeira execução para facilitar testes e demonstrações.
- 🔄 **Migração** automática dos cenários do formato antigo em `SharedPreferences` para o SQLite.

### Perfil, tutorial e acessibilidade

- 👤 **Perfil local**: nome, instituição e curso; total de simulações e método mais usado.
- ♿ **Preferências persistidas**: tema claro/escuro, alto contraste, texto em negrito, tamanho da
  fonte, redução de animações e modo leitor de tela.
- 📖 **Tutorial embutido** em Markdown, organizado por categorias, com atalhos para telas reais.
- 🔒 **Sem login e sem backend**: apenas armazenamento local.
- 🛡️ **Privacidade (LGPD)**: aviso de privacidade no app e ação para apagar perfil, preferências e cenários do dispositivo.

---

## 📐 Métodos suportados

| Método               | Aplicação típica                          | Características principais                                                                                                                                                      |
|----------------------|-------------------------------------------|---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Sulcos**           | Culturas em fileira (milho, feijão, cana) | Seis tipos de sulco; seção trapezoidal; vazão máxima não erosiva; curvas de avanço medidas ou estimadas; manejos de vazão constante, reduzida e surtirção.                      |
| **Faixas**           | Pastagens e cereais                       | Lâmina contínua em faixa com declive controlado; largura máxima limitada pelo desnível transversal; ensaio de avanço; busca de alternativas de vazão; tabelas de Marr e Booher. |
| **Inundação/Bacias** | Arroz irrigado e talhões nivelados        | Regime intermitente ou permanente; tabuleiro e taipa; checagem hidráulica; tela de referência do método.                                                                        |

> Tipos de sulco disponíveis: comuns, em contorno, corrugados, em nível (tabuleiros), em nível
> (fechados) e em zigue-zague. O motor de sulco aberto bloqueia tipos incompatíveis com escoamento
> terminal e explica o motivo.

---

## 🔄 Fluxo de uso

```mermaid
flowchart LR
    A[Home] --> B[Método]
    B --> C[Assistente em etapas]
    C --> D[Confirmação de cada etapa]
    D --> E[Revisão]
    E --> F[Calcular]
    F --> G[Resultados]
    G --> H[Salvar cenário]
    H --> I[(SQLite local)]
    G --> J[Exportar CSV/PDF]
    I --> K[Comparar cenários]
```

A navegação principal tem três abas fixas:

1. **Simulação** — escolha do método e início de um novo projeto.
2. **Cenários** — lista, busca, comparação, importação e exportação.
3. **Perfil** — dados do usuário, estatísticas, tutorial, acessibilidade e cálculos.

---

## 🧮 Fundamentação dos cálculos

O núcleo de cálculo fica em `lib/shared/irrigacao/services/` e nos `services/` de cada feature.

### Infiltração — Kostiakov-Lewis

$$
Z(\tau) = k \cdot \tau^{a} + VIB \cdot \tau
$$

- $Z$: lâmina infiltrada acumulada;
- $\tau$: tempo de oportunidade;
- $k$ e $a$: coeficientes empíricos;
- $VIB$: taxa de infiltração básica.

### Avanço da água

Curva potencial ajustada por dois pontos ou por mínimos quadrados, ou informada por ensaio de campo:

$$
T(x) = k \cdot x^{b}
$$

### Lâmina requerida e turno de rega

$$
IRN = \frac{(UCC - UPMP)}{10} \cdot D_s \cdot z \cdot f
\qquad
TR = \frac{IRN}{\text{demanda diária}}
$$

### Indicadores de desempenho

- **Eficiência de aplicação:
  ** $E_a = \dfrac{\text{lâmina armazenada}}{\text{lâmina aplicada}} \times 100$
- **Eficiência de requerimento:** relação entre a lâmina útil e a lâmina requerida.
- **CUC:** $CUC = \left(1 - \dfrac{\sum |Z_i - \bar{Z}|}{n \cdot \bar{Z}}\right) \times 100$
- **DU:** relação entre a média do terço inferior e a média geral das lâminas infiltradas.
- **Balanço hídrico:** lâmina útil, percolação profunda, escoamento superficial, déficit e resíduo.

As equações completas, com exemplos e observações de divergência das fontes, estão em
[`docs/documentação_sistema/formulas/`](docs/documentação_sistema/formulas/):
[sulcos](docs/documentação_sistema/formulas/formulas_sulcos.md),
[faixas](docs/documentação_sistema/formulas/formulas_faixas.md) e
[inundação](docs/documentação_sistema/formulas/formulas_inundacao.md).

---

## 🏗️ Arquitetura e tecnologias

O projeto usa **feature-first + camadas**, com estado compartilhado via Riverpod e navegação
centralizada no `go_router`:

```mermaid
flowchart TD
    UI[app + core + features/*/views] --> VM[Controllers / ViewModels<br/>Riverpod StateNotifier]
    VM --> DOM[Domínio<br/>features/*/services + shared/irrigacao/services]
    VM --> DATA[Dados locais<br/>SQLite + SharedPreferences]
    DOM --> MOD[Modelos<br/>shared/irrigacao/models + models por feature]
    UI --> ROUTER[go_router<br/>StatefulShellRoute]
```

- **Composition root:** `lib/app/router/app_router.dart` monta as rotas de cada feature.
- **Estado:** `flutter_riverpod`, com controllers por método e providers de cenários/perfil.
- **Navegação:** `go_router` com `StatefulShellRoute.indexedStack` (abas com estado preservado) e
  deep links por query string (`?cenarioId=...`).
- **Domínio:** cálculos puros e testáveis, separados das telas.
- **Persistência:** SQLite (`sqflite`) para cenários e `SharedPreferences` para perfil/preferências.
- **UI:** Material 3, componentes próprios em `core/widgets` e `shared/irrigacao/widgets`.

### Stack

| Item          | Definição                                                           |
|---------------|---------------------------------------------------------------------|
| Linguagem     | Dart (`^3.13.2`)                                                    |
| Framework     | Flutter (canal stable)                                              |
| UI            | Material 3, temas claro e escuro                                    |
| Estado        | `flutter_riverpod`                                                  |
| Navegação     | `go_router`                                                         |
| Persistência  | `sqflite` / `sqflite_common_ffi` + `shared_preferences`             |
| Gráficos      | `fl_chart` + pintura nativa (`CustomPainter`)                       |
| Relatórios    | `pdf`, `share_plus`, `file_selector`, `web`                         |
| Conteúdo      | `flutter_markdown`, `markdown`                                      |
| Utilitários   | `uuid`, `intl`, `path_provider`, `path`, `url_launcher`             |
| Plataformas   | Android, iOS, Web, Windows e Linux                                  |
| Idioma        | Português do Brasil                                                 |
| Conectividade | Não requerida; sem backend                                          |

> O `pubspec.yaml` é a fonte de verdade das versões.

---

## 📁 Estrutura do projeto

```text
IrrigaSim/
├── android/                         # Projeto Android (Flutter)
├── ios/                             # Projeto iOS (Flutter)
├── web/                             # Alvo Web
├── linux/                           # Alvo Linux desktop
├── windows/                         # Alvo Windows desktop
├── lib/
│   ├── main.dart                    # Bootstrap: codecs + preferências + ProviderScope
│   ├── app/
│   │   ├── app.dart                 # MaterialApp.router + tema + acessibilidade
│   │   ├── codecs.dart              # Registro dos codecs de persistência
│   │   ├── router/                  # Rotas canônicas e composition root
│   │   └── theme/                   # Tema, tipografia e animações
│   ├── core/
│   │   ├── navigation/              # MainShell com as três abas
│   │   ├── theme/                   # Cores e ícones
│   │   └── widgets/                 # Componentes reutilizáveis
│   ├── features/
│   │   ├── home/                    # Escolha do método
│   │   ├── irrigacao_sulcos/        # Modelos, serviços, controllers, wizard e resultados
│   │   ├── irrigacao_faixas/        # Idem para faixas
│   │   ├── irrigacao_inundacao/     # Idem para inundação/bacias
│   │   ├── cenarios/                # SQLite, importação/exportação, comparação e exemplos
│   │   ├── perfil/                  # Dados, preferências e conteúdo de cálculos
│   │   └── tutorial/                # Manual de operação em Markdown
│   └── shared/
│       ├── clima/                   # Evapotranspiração e demanda
│       ├── comum/                   # Unidades e utilitários
│       ├── cultura/                 # Presets de cultura
│       └── irrigacao/               # Modelos, serviços e widgets comuns aos métodos
├── test/                            # Testes de domínio, telas, persistência e acessibilidade
├── docs/
│   ├── documentação_sistema/        # Visão geral, requisitos, fórmulas e diagramas
│   └── materiais_origem/            # PDFs e planilhas de referência
├── .github/workflows/               # CI e build de release
├── analysis_options.yaml
└── pubspec.yaml
```

---

## ⚡ Como executar

### Pré-requisitos

- **Flutter** no canal stable com **Dart 3.13+**
- **Android Studio** e **Android SDK** para Android
- **Xcode 15+** em macOS para iOS
- **Visual Studio 2022** com o workload **Desktop development with C++** para Windows
- **clang**, **cmake**, **ninja-build**, **pkg-config** e **libgtk-3-dev** para Linux
- Um dispositivo, emulador ou navegador disponível

Verifique o ambiente:

```bash
flutter doctor -v
```

### Instalar dependências e rodar

```bash
git clone https://github.com/ed-dferreira/IrrigaSim.git
cd IrrigaSim
flutter pub get
flutter run
```

Para escolher o dispositivo:

```bash
flutter devices
flutter run -d <device-id>
```

Execução por plataforma:

```bash
flutter run -d chrome     # Web
flutter run -d linux      # Linux desktop
flutter run -d windows    # Windows desktop
```

---

## 🧪 Testes e análise estática

```bash
flutter analyze
flutter test
```

Os testes cobrem, entre outros pontos:

- cálculos de domínio dos três métodos e regressões numéricas;
- contratos de persistência e migração de cenários;
- importação/exportação CSV e geração de PDF;
- navegação dos wizards e telas de resultados;
- comparação de cenários e resumo do perfil;
- acessibilidade e conteúdo do tutorial.

A integração contínua (`.github/workflows/ci.yml`) executa `flutter pub get`, `flutter analyze` e
`flutter test` em pull requests e pushes para a branch `main`.

---

## 📦 Build e release

### Android

```bash
flutter build apk --release
flutter build appbundle --release
```

Artefatos:

- `build/app/outputs/flutter-apk/app-release.apk`
- `build/app/outputs/bundle/release/app-release.aab`

### iOS

```bash
flutter build ios --release --no-codesign
```

### Web

```bash
flutter build web --release
```

Artefato: `build/web/`. Para publicar em um subdiretório (por exemplo, GitHub Pages em
`https://usuario.github.io/IrrigaSim/`), use `flutter build web --release --base-href /IrrigaSim/`.

### Linux

```bash
flutter build linux --release
```

Artefato: `build/linux/x64/release/bundle/`.

### Windows

```bash
flutter build windows --release
```

Artefato: `build/windows/x64/runner/Release/`.

### Release automatizado

O workflow `.github/workflows/build.yml` é disparado por tags `v*` (ou manualmente pela aba
**Actions**) e:

1. compila APK e AAB;
2. compila o app iOS sem assinatura e empacota em ZIP;
3. compila o app Web e empacota em ZIP;
4. compila o app Linux (x64) e empacota em TAR.GZ;
5. compila o app Windows (x64) e empacota em ZIP;
6. publica os artefatos em um GitHub Release.

```bash
git tag v1.0.0
git push origin v1.0.0
```

> O build Android usa os secrets `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`,
> `ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`.

---

## 🔄 Git e contribuição

```bash
# Remote atual
git remote -v
# origin  https://github.com/ed-dferreira/IrrigaSim.git (fetch)
# origin  https://github.com/ed-dferreira/IrrigaSim.git (push)
```

- **Branches principais:** `main` e `develop`.
- **Commits:** padrão [Conventional Commits](https://www.conventionalcommits.org/).
- **Hook de validação:** habilitar com

  ```bash
  git config core.hooksPath .githooks
  ```

Antes de abrir um pull request, rode `flutter analyze` e `flutter test` e preencha o template em
`.github/PULL_REQUEST_TEMPLATE.md`.

---

## 📚 Documentação

| Documento                                                                        | Conteúdo                                                     |
|----------------------------------------------------------------------------------|--------------------------------------------------------------|
| [Visão geral do sistema](docs/documentação_sistema/visão_geral.md)               | Objetivo, escopo, funcionalidades, arquitetura e padrões.    |
| [Requisitos](docs/documentação_sistema/requisitos.md)                            | Requisitos funcionais e não funcionais.                      |
| [Fórmulas — sulcos](docs/documentação_sistema/formulas/formulas_sulcos.md)       | Avanço, infiltração, lâminas, eficiências e dimensionamento. |
| [Fórmulas — faixas](docs/documentação_sistema/formulas/formulas_faixas.md)       | Declividade, largura, avanço, recessão e tabelas.            |
| [Fórmulas — inundação](docs/documentação_sistema/formulas/formulas_inundacao.md) | Tabuleiros, bacias, regime intermitente e permanente.        |
| [Diagramas](docs/documentação_sistema/diagramas/)                                | Casos de uso e classes.                                      |
| [Materiais de origem](docs/materiais_origem/)                                    | Aulas, planilhas e exemplos de dimensionamento.              |

---

## 👥 Autoria e uso acadêmico

Desenvolvido como projeto acadêmico no âmbito da **UNIPAMPA — Campus Alegrete**, com apoio de
materiais didáticos de irrigação por superfície.

- **Eduardo Ferreira** — [@ed-dferreira](https://github.com/ed-dferreira)
- **Luan Martins** — [@lowgue](https://github.com/lowgue)

> O repositório não inclui um arquivo de licença. O código é disponibilizado para fins de pesquisa,
> ensino e avaliação acadêmica. Para reutilização, distribuição ou uso comercial, consulte os
> autores.
