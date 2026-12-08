# Acessibilidade — WCAG 2.1 AA e eMAG

> Registro das medidas de acessibilidade aplicadas ao IrrigaSIM e da forma de
> verificá-las. Complementa os requisitos não funcionais RNF01 a RNF05 em
> [`requisitos.md`](requisitos.md).

## 1. Escopo

A auditoria cobre as telas principais e os fluxos de projeto dos três métodos:

- Home (tema claro e escuro);
- Perfil;
- Cenários (estado vazio);
- Tutorial e artigo de resultados;
- Projeto de sulcos, faixas e inundação, incluindo todas as etapas de
  preenchimento;
- Componentes compartilhados (campos, chips, estados de carregamento, erro e
  vazio).

## 2. Diretrizes aplicadas

| Critério | Como é atendido |
|---|---|
| WCAG 1.1.1 / 4.1.2 | Botões de ícone usam `tooltip`; chips, etapas e gráficos expõem rótulo semântico. |
| WCAG 1.3.1 / 3.3.2 | Rótulos visíveis dos campos são associados ao controle via `InputDecoration.labelText`. |
| WCAG 1.4.1 | Estado selecionado e tom dos avisos não dependem apenas de cor. |
| WCAG 1.4.3 | Contraste mínimo verificado automaticamente com `textContrastGuideline` em tema claro e escuro. |
| WCAG 2.4.4 / 2.4.7 | Foco visível e ordem de leitura fornecidos pelos widgets Material. |
| WCAG 2.5.5 / eMAG | Alvos de toque verificados com as diretrizes Android (48 dp) e iOS (44 dp). |
| WCAG 4.1.3 / eMAG | Resultados e estados de carregamento/erro são anunciados como região viva (`liveRegion`). |

## 3. Medidas implementadas

- **Botões de ícone** do cabeçalho de Cenários e do indicador de etapas possuem
  `tooltip`, evitando alvos sem nome acessível.
- **Campos de formulário** dos projetos de sulcos, faixas e inundação usam
  `labelText` no próprio campo, o que dá nome acessível nativo ao leitor de tela
  sem duplicar o texto visível.
- **Chips de seleção** (`CustomChip`) expõem `button`, `selected`, `label` e ação
  de toque, com alvo mínimo de 48 × 48 dp.
- **Estados de carregamento, erro e vazio** usam `Semantics` com `liveRegion`,
  cabeçalho e rótulo, e escondem ícones puramente decorativos.
- **Textos de link no tutorial** usam cor do tema e sublinhado, não apenas cor.
- **Página web** declara `lang="pt-BR"`, `dir="ltr"` e metadados de idioma no
  manifesto; o app fixa `Locale('pt', 'BR')` e os delegates de localização.
- **Temas claro e escuro** foram validados quanto a contraste nas telas de
  projeto.

## 4. Verificação automatizada

Os testes ficam em `test/acessibilidade/` e usam as diretrizes nativas do
Flutter: `textContrastGuideline`, `labeledTapTargetGuideline`,
`androidTapTargetGuideline` e `iOSTapTargetGuideline`.

| Arquivo | Cobertura |
|---|---|
| `wcag_emag_test.dart` | Home (claro/escuro), Perfil, Cenários, Tutorial, artigo de resultados, projeto de sulcos, todas as etapas de faixas e inundação (claro) e telas de projeto em tema escuro. |
| `widgets_emag_test.dart` | Rótulo e estado selecionado do chip, associação de rótulo do campo, região viva de erro/carregamento e cabeçalho do estado vazio. |

Para executar apenas a auditoria:

```bash
flutter test --no-pub test/acessibilidade
```

Para executar a suíte completa:

```bash
flutter test --no-pub
flutter analyze --no-pub
```

## 5. Verificações manuais recomendadas

Os testes automatizados cobrem contraste, nomes acessíveis e alvos de toque.
Antes de uma entrega, recomenda-se ainda:

- percorrer os fluxos principais com **TalkBack** (Android) e **VoiceOver**
  (iOS);
- navegar por **Tab/Shift+Tab/Enter/Espaço/Esc** em Web e desktop, conferindo o
  foco visível (RNF05);
- ampliar a fonte do sistema e o tamanho interno do app até 200% (RNF02);
- conferir os gráficos com leitor de tela, garantindo que a descrição textual
  dos resultados seja suficiente.
