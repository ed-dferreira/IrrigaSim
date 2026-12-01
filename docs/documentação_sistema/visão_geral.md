# Visão Geral do Sistema — IrrigaSIM

> Documento de visão geral do IrrigaSIM: objetivo, escopo, funcionalidades,
> arquitetura, ambiente de execução e padrões de desenvolvimento.
> Complementa o [documento de requisitos](requisitos.md), que é a fonte oficial
> para requisitos funcionais, regras de negócio e critérios de aceite.

| Campo                 | Valor                                                            |
|-----------------------|------------------------------------------------------------------|
| Produto               | IrrigaSIM — Simulação e ensino de irrigação por superfície       |
| Versão do documento   | 1.0                                                              |
| Versão do aplicativo  | 1.0.0+1                                                          |
| Data                  | 01/12/2026                                                       |
| Status                | Rascunho para revisão                                            |
| Documento relacionado | [Requisitos do Sistema](requisitos.md)                           |
| Público-alvo          | Equipe de desenvolvimento, orientadores e avaliadores do projeto |

## Sumário

- [1. Objetivo](#1-objetivo)
- [2. Público-alvo](#2-público-alvo)
- [3. Visão geral da solução](#3-visão-geral-da-solução)
- [4. Métodos de irrigação suportados](#4-métodos-de-irrigação-suportados)
- [5. Principais funcionalidades](#5-principais-funcionalidades)
- [6. Tecnologias e dependências](#6-tecnologias-e-dependências)
- [7. Arquitetura](#7-arquitetura)
- [8. Estrutura do projeto](#8-estrutura-do-projeto)
- [9. Configuração do ambiente](#9-configuração-do-ambiente)
- [10. Padrões de desenvolvimento](#10-padrões-de-desenvolvimento)
- [11. Requisitos e regras de negócio](#11-requisitos-e-regras-de-negócio)
- [12. Documentação pública](#12-documentação-pública)
- [13. Limitações e pontos de atenção](#13-limitações-e-pontos-de-atenção)
- [14. Histórico de revisões](#14-histórico-de-revisões)

---

## 1. Objetivo

O IrrigaSIM é um aplicativo **Flutter/Dart** para simulação didática e
dimensionamento preliminar de **irrigação por superfície**. O sistema permite
configurar solo, cultura, clima, geometria e operação, calcular o avanço e a
infiltração da água e interpretar indicadores de desempenho dos métodos
**sulcos**, **faixas** e **inundação/bacias**.

O aplicativo foi pensado para uso em sala de aula e em campo: funciona
**integralmente offline**, não exige cadastro, login ou backend, e mantém os
cenários salvos no próprio dispositivo.

### 1.1 Problema que resolve

O dimensionamento de irrigação por superfície envolve diversas variáveis
interdependentes — textura do solo, curva de infiltração, declividade,
geometria, vazão e tempo de aplicação. O IrrigaSIM torna esse encadeamento
visível e reproduzível, permitindo comparar alternativas e compreender os
efeitos de cada parâmetro sobre a eficiência e a uniformidade da irrigação.

### 1.2 Fora do escopo

- Sensoriamento remoto, telemetria de campo e automação de equipamentos.
- Previsão meteorológica e recomendação agronômica prescritiva.
- Gestão de propriedades rurais.
- Sincronização em nuvem, colaboração multiusuário e autenticação.
- Substituição de projeto executivo ou laudo técnico.

---

## 2. Público-alvo

| Público                                       | Uso esperado                                              |
|-----------------------------------------------|-----------------------------------------------------------|
| Estudantes de Agronomia e Engenharia Agrícola | Aprender os métodos e visualizar o efeito dos parâmetros. |
| Professores e extensionistas                  | Demonstrar cálculos e comparar cenários em aula.          |
| Técnicos e produtores rurais                  | Realizar dimensionamento preliminar em campo.             |

---

## 3. Visão geral da solução

O aplicativo é organizado em três abas fixas:

1. **Simulação** — início de um novo projeto e escolha do método.
2. **Cenários** — lista, busca, comparação, importação e exportação de simulações salvas.
3. **Perfil** — dados do usuário, estatísticas, tutorial, acessibilidade e cálculos.

O caminho típico de uma simulação é:

```mermaid
flowchart LR
    A[Home] --> B[Método]
    B --> C[Assistente em etapas]
    C --> D[Revisão]
    D --> E[Cálculo]
    E --> F[Resultados]
    F --> G[Salvar cenário]
    G --> H[(SQLite local)]
    F --> I[Exportar CSV/PDF]
```

Cada método possui um assistente com etapas nomeadas, confirmação obrigatória e
uma tela de revisão. O botão **Calcular** só é liberado quando todas as etapas
obrigatórias estão confirmadas.

---

## 4. Métodos de irrigação suportados

| Método               | Aplicação típica                          | Características principais                                                                                                                                                          |
|----------------------|-------------------------------------------|-------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Sulcos**           | Culturas em fileira (milho, feijão, cana) | Seis tipos de sulco; seção trapezoidal; vazão não erosiva; curvas de avanço medidas ou estimadas; manejos de vazão constante, reduzida ou surtirção.                                |
| **Faixas**           | Pastagens e cereais                       | Lâmina contínua em faixa com declive controlado; largura máxima limitada pelo desnível transversal; comparação entre primeira e terceira irrigação; busca de alternativas de vazão. |
| **Inundação/Bacias** | Arroz irrigado e talhões nivelados        | Regime intermitente (sem circulação) ou permanente (com circulação); dimensionamento de tabuleiros e taipas; tabelas de referência do método.                                       |

### 4.1 Modelos de cálculo

- **Infiltração:** Kostiakov-Lewis, `Z(τ) = k · τ^a + VIB · τ`.
- **Avanço:** curva potencial `T(x) = k · x^b`, ajustada por dois pontos ou por
  mínimos quadrados, ou informada por ensaio de campo.
- **Indicadores:** eficiência de aplicação (Ea), eficiência de requerimento (Er),
  CUC, DU, eficiência de distribuição (Ed) e adequação útil (Ga).
- **Balanço hídrico:** lâmina armazenada, percolação profunda e escoamento superficial.
- **Planejamento operacional:** tempo por parcela, número de ciclos e jornada,
  quando os dados permitem.

As equações de referência estão documentadas em
[`docs/Irrigacao_comum`](../Irrigacao_comum/), [`docs/Pacote_sulcos`](../Pacote_sulcos/),
[`docs/Pacote_faixas`](../Pacote_faixas/) e [`docs/Pacote_Inundacao`](../Pacote_Inundacao/),
e replicadas nos arquivos `formulas_*.md` de cada feature.

---

## 5. Principais funcionalidades

| Módulo                    | Funcionalidades                                                                                                                                                             |
|---------------------------|-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------|
| **Home**                  | Saudação pelo primeiro nome do perfil; cartões dos três métodos; layout responsivo.                                                                                         |
| **Sulcos**                | Seleção entre seis tipos de sulco; tabela de corrugados; assistente de sete etapas; bloqueio de tipos incompatíveis com o motor de sulco aberto; avaliação de comprimentos. |
| **Faixas**                | Assistente de oito etapas; largura máxima por declividade transversal; ensaio de avanço; busca de alternativas de vazão; tabelas de Marr e Booher.                          |
| **Inundação**             | Escolha do regime; assistente de oito etapas; validação de tabuleiro e taipa; tela de referência sem perda do estado do projeto.                                            |
| **Resultados**            | KPIs, classificação de desempenho, alertas, gráficos de avanço, infiltração, tempo de oportunidade, balanço hídrico e barras de desempenho.                                 |
| **Cenários**              | Persistência local, busca por nome ou método, detalhes, edição, exclusão, semeadura de exemplos e migração do formato legado.                                               |
| **Comparação**            | Seleção de dois ou mais cenários do mesmo método, destaques das melhores métricas e gráficos comparativos.                                                                  |
| **Importação/Exportação** | CSV com separador `;`, decimal com vírgula e BOM UTF-8; PDF A4; entrega por compartilhamento, diálogo de gravação ou download.                                              |
| **Tutorial**              | Manual de operação em Markdown, organizado em cinco categorias, com atalhos para telas reais.                                                                               |
| **Perfil**                | Nome, instituição e curso; total de simulações e método mais usado; tema, contraste, negrito, animações, leitor de tela e tamanho da fonte.                                 |

---

## 6. Tecnologias e dependências

### 6.1 Stack

| Item                 | Definição                                          |
|----------------------|----------------------------------------------------|
| Linguagem            | Dart (SDK `^3.13.2`)                               |
| Framework            | Flutter (canal stable)                             |
| UI                   | Material 3, com temas claro e escuro               |
| Estado               | `flutter_riverpod` (`StateNotifier` e providers)   |
| Navegação            | `go_router`, com `StatefulShellRoute.indexedStack` |
| Persistência         | SQLite local (`sqflite`) e `SharedPreferences`     |
| Relatórios           | `pdf`, `file_selector`, `share_plus`               |
| Gráficos             | `fl_chart` e pintura nativa                        |
| Plataformas oficiais | Android e iOS                                      |
| Idioma               | Português do Brasil                                |
| Conectividade        | Não requerida; sem backend                         |

### 6.2 Dependências relevantes

| Dependência                                             | Uso                                                             |
|---------------------------------------------------------|-----------------------------------------------------------------|
| `flutter_riverpod`                                      | Gerenciamento de estado e composição de serviços.               |
| `go_router`                                             | Rotas centralizadas e navegação por abas com estado preservado. |
| `shared_preferences`                                    | Perfil, preferências de acessibilidade e chave de migração.     |
| `sqflite`, `sqflite_common_ffi`, `sqlite3_flutter_libs` | Banco local de cenários e suporte a desktop via FFI.            |
| `path_provider`, `path`                                 | Diretório de suporte da aplicação e composição de caminhos.     |
| `pdf`                                                   | Geração do relatório em PDF.                                    |
| `file_selector`                                         | Seleção de CSV e diálogo de gravação em desktop.                |
| `share_plus`                                            | Folha de compartilhamento nativa em Android/iOS.                |
| `web`                                                   | Download de arquivos no navegador.                              |
| `fl_chart`                                              | Gráficos comparativos e de desempenho.                          |
| `flutter_markdown`, `markdown`                          | Renderização de conteúdo textual de apoio.                      |
| `url_launcher`                                          | Abertura de links externos no Perfil.                           |
| `uuid`                                                  | Identificadores únicos de cenários.                             |

> O `pubspec.yaml` é a fonte de verdade das versões. Dependências são resolvidas
> pelo `flutter pub get`; não há instalação manual, variáveis de ambiente nem
> serviços externos obrigatórios.

---

# **Configuração do Ambiente:**

**Pré-requisitos:**

Git, Flutter e AndroidSDK

**Instalação das dependências:**

Projeto não possui;

**Variáveis de ambiente:**

Projeto não possui;

**Como executar o sistema localmente:**

Use o comando *flutter run* na pasta do projeto;

---

# **Padrões de desenvolvimento**

**Organização das pastas:**

Pastas do código fonte:

**Padrão de nomes:**

Segue o padrão do Effective Dart;

**Convenções de código:**

Segue o padrão do Effective Dart;

**Estratégia de branches e commits:**

Estratégia de branches temporárias para cada feature e o uso de conventional commits como padrão;