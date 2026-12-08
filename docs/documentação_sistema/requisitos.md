# Requisitos do Sistema — IrrigaSIM

> Documento oficial de requisitos funcionais, regras de negócio, requisitos não
> funcionais e rastreabilidade do IrrigaSIM.
> As equações completas, exemplos e observações de divergência das fontes estão
> em [`formulas/`](formulas/): [sulcos](formulas/formulas_sulcos.md),
> [faixas](formulas/formulas_faixas.md) e
> [inundação](formulas/formulas_inundacao.md).

| Campo | Valor |
|---|---|
| Produto | IrrigaSIM — Simulação e ensino de irrigação por superfície |
| Versão do documento | 2.0 |
| Versão do aplicativo | 1.0.0+1 |
| Data | 06/12/2026 |
| Status | Para revisão |
| Responsáveis | Equipe IrrigaSIM (Eduardo Ferreira e Luan Martins) |
| Público-alvo | Equipe de desenvolvimento, orientadores e avaliadores |

## Sumário

- [1. Objetivo](#1-objetivo)
- [2. Escopo](#2-escopo)
- [3. Público-alvo e stakeholders](#3-público-alvo-e-stakeholders)
- [4. Glossário](#4-glossário)
- [5. Premissas, restrições e dependências](#5-premissas-restrições-e-dependências)
- [6. Requisitos funcionais](#6-requisitos-funcionais)
- [7. Regras de negócio](#7-regras-de-negócio)
- [8. Requisitos não funcionais](#8-requisitos-não-funcionais)
- [9. Matriz de rastreabilidade](#9-matriz-de-rastreabilidade)
- [10. Histórico de revisões](#10-histórico-de-revisões)
- [11. Referências](#11-referências)

---

## 1. Objetivo

O IrrigaSIM é um aplicativo **Flutter/Dart** para simulação didática e
dimensionamento preliminar de **irrigação por superfície**, contemplando os
métodos **sulcos**, **faixas** e **inundação/bacias**. O sistema deve permitir
que estudantes, professores, extensionistas e técnicos:

1. informem os parâmetros de solo, cultura, clima, geometria e operação;
2. executem o cálculo de avanço, infiltração, lâminas, eficiências, perdas e
   planejamento operacional;
3. interpretem os resultados por meio de indicadores, gráficos, alertas e
   auditoria do cálculo;
4. salvem, comparem, importem e exportem cenários localmente;
5. utilizem todo o fluxo sem conexão com a internet, sem cadastro e sem backend.

## 2. Escopo

### 2.1 Incluído no escopo

- Simulação dos métodos **sulcos**, **faixas** e **inundação/bacias**.
- Assistentes guiados em etapas, com confirmação obrigatória e tela de revisão.
- Entrada de dados agronômicos, climáticos, hidráulicos, geométricos e de
  operação.
- Ensaios de campo: avanço, entrada e saída, erosão, recessão e infiltração.
- Cálculo de indicadores de desempenho e balanço hídrico.
- Gráficos, alertas, recomendações orientativas e auditoria do cálculo.
- Persistência local de cenários, perfil e preferências.
- Listagem, busca, detalhes, edição, exclusão e comparação de cenários.
- Exportação em **CSV** e **PDF A4**; importação de **CSV** gerado pelo próprio
  IrrigaSIM, com revisão antes de salvar.
- Cenários de exemplo, migração de dados legados e tutorial embutido.
- Preferências de acessibilidade: tema, alto contraste, negrito, tamanho da
  fonte, redução de animações e modo leitor de tela.
- Funcionamento offline em Android, iOS, Web, Windows e Linux.

### 2.2 Fora do escopo

- Sensoriamento remoto, telemetria, automação de equipamentos e controle de
  válvulas.
- Previsão meteorológica, recomendação agronômica prescritiva e laudo técnico.
- Gestão de propriedades rurais, financeiro, estoque ou recursos humanos.
- Sincronização em nuvem, colaboração multiusuário, login e autenticação.
- Substituição de projeto executivo, memorial descritivo ou responsabilidade
  técnica.
- Simulação de métodos pressurizados (gotejamento, aspersão, pivô).
- Simulação de faixa com jusante fechado, redução de vazão ou reuso enquanto o
  motor não implementar esses cenários.
- Simulação de perfis longitudinais com inversão de declive ou declive variável
  no motor de faixas.

## 3. Público-alvo e stakeholders

| Stakeholder | Interesse / uso esperado |
|---|---|
| Estudantes de Agronomia e Engenharia Agrícola | Aprender os métodos e visualizar o efeito dos parâmetros. |
| Professores e extensionistas | Demonstrar cálculos e comparar cenários em aula. |
| Técnicos e produtores rurais | Realizar dimensionamento preliminar em campo. |
| Equipe de desenvolvimento | Implementar, testar e manter o sistema. |
| Orientadores e avaliadores acadêmicos | Verificar aderência ao problema, às fórmulas e aos requisitos. |
| Instituição de ensino (UNIPAMPA) | Uso didático, extensão e divulgação acadêmica. |
| Comunidade de software livre | Reutilização mediante consulta aos autores. |

## 4. Glossário

| Termo | Definição |
|---|---|
| **Avanço** | Deslocamento da frente de água ao longo do sulco, faixa ou tabuleiro. |
| **Bacia / tabuleiro** | Área nivelada ou pouco inclinada, delimitada por taipas, inundada para irrigação. |
| **CUC** | Coeficiente de uniformidade de Christiansen; mede a uniformidade das lâminas infiltradas. |
| **DU** | Uniformidade de distribuição; razão entre a média do terço inferior e a média geral das lâminas. |
| **Ea** | Eficiência de aplicação; relação entre a lâmina armazenada/útil e a lâmina aplicada. |
| **Ed** | Eficiência de distribuição; relação entre a lâmina final e a lâmina média infiltrada. |
| **Er** | Eficiência de requerimento/armazenamento; relação entre a lâmina útil e a lâmina requerida. |
| **ETc** | Evapotranspiração da cultura, em mm/dia. |
| **ETo** | Evapotranspiração de referência, em mm/dia. |
| **Faixa** | Área contínua e declivosa, irrigada por lâmina de água que escoa superficialmente. |
| **IRN** | Irrigação real necessária; lâmina líquida que deve ser reposta, em mm. |
| **Kostiakov-Lewis** | Modelo de infiltração `Z(τ) = k·τ^a + VIB·τ`. |
| **Lâmina** | Volume de água por unidade de área, expresso em mm. |
| **Manning** | Coeficiente de rugosidade usado no escoamento superficial. |
| **Perfil longitudinal** | Representação do terreno ao longo do comprimento da área. |
| **Percolação profunda** | Água que infiltra além da zona radicular e não é aproveitada pela cultura. |
| **Recessão** | Fase em que a lâmina superficial deixa de cobrir o ponto ou a área. |
| **Sulco** | Canaleta aberta no solo para conduzir e infiltrar água ao longo de uma cultura em fileira. |
| **Taipa / dique** | Estrutura de solo que delimita tabuleiros e contém a água. |
| **Tempo de oportunidade** | Tempo durante o qual a água permanece disponível para infiltrar em um ponto. |
| **Turno de rega (TR)** | Intervalo, em dias, entre irrigações sucessivas. |
| **VIB** | Velocidade de infiltração básica do solo, em mm/h ou m/min, conforme o modelo. |
| **Wizard / assistente** | Conjunto de etapas guiadas para configurar e calcular uma simulação. |

## 5. Premissas, restrições e dependências

### 5.1 Premissas

- O usuário possui conhecimento básico de irrigação por superfície ou utiliza o
  modo guiado e o tutorial.
- Os dados informados são de responsabilidade do usuário; o sistema não calibra
  sensores nem valida medições de campo.
- Os resultados são didáticos e de dimensionamento preliminar, não substituindo
  projeto executivo.
- O dispositivo possui armazenamento local disponível para banco SQLite,
  preferências e arquivos exportados.
- A interface é usada em português do Brasil.
- O sistema não depende de servidor, conta ou conexão de rede para as
  funcionalidades principais.

### 5.2 Restrições

- O motor de faixas implementa apenas **jusante aberto**, **vazão constante** e
  perfil longitudinal de **declive único**.
- O motor de inundação considera bacias/tabuleiros de forma regular e
  escoamento em uma única direção.
- O regime permanente de inundação não usa balanço de IRN; usa vazão de
  enchimento/manutenção e turno de rega contínuo.
- O CSV exportado é um **resumo** de parâmetros e resultados; curvas, métricas
  adicionais e planejamento operacional não são reconstruídos na importação.
- PDF é relatório de saída; não é formato de importação de dados.
- O sistema não faz compactação de arquivos; exporta CSV e PDF separadamente.
- O aplicativo não inclui autenticação, criptografia de banco local nem
  sincronização.
- O build mobile usa as versões mínimas definidas pelo projeto Flutter; iOS
  exige 15.0 ou superior.
- O uso comercial e a redistribuição dependem de consulta aos autores, pois o
  repositório não inclui arquivo de licença.

### 5.3 Dependências

| Dependência | Uso |
|---|---|
| Flutter stable / Dart `^3.13.2` | Framework e linguagem. |
| `flutter_riverpod` | Estado e composição de serviços. |
| `go_router` | Navegação e deep links. |
| `sqflite` / `sqflite_common_ffi` | Banco local de cenários. |
| `shared_preferences` | Perfil e preferências. |
| `pdf` | Relatório PDF A4. |
| `file_selector`, `file_picker`, `share_plus`, `web` | Seleção, gravação, compartilhamento e download. |
| `fl_chart` | Gráficos. |
| `flutter_markdown`, `markdown` | Tutorial embutido. |
| `path_provider`, `path`, `uuid`, `intl` | Caminhos, identificadores e formatação. |

---

## 6. Requisitos funcionais

**Prioridade:** `E` = Essencial (MVP), `I` = Importante, `D` = Desejável.

### 6.1 Navegação e início

| ID | Requisito | Prioridade |
|---|---|---|
| **RF01** | O sistema deve apresentar uma tela inicial com saudação pelo primeiro nome do perfil e cartões para os métodos **sulcos**, **faixas** e **inundação**. | E |
| **RF02** | O sistema deve disponibilizar três abas fixas: **Simulação**, **Cenários** e **Perfil**, preservando o estado de navegação entre elas. | E |
| **RF03** | O sistema deve permitir iniciar uma nova simulação a partir da escolha do método e retomar um cenário salvo por deep link `?cenarioId=...`. | E |

### 6.2 Sulcos

| ID | Requisito | Prioridade |
|---|---|---|
| **RF04** | O sistema deve permitir selecionar um dos seis tipos de sulco: comuns, em contorno, corrugados, em nível (tabuleiros), em nível (fechados) e em zigue-zague. | E |
| **RF05** | O sistema deve bloquear tipos de sulco incompatíveis com o motor de sulco aberto, exibindo o motivo do bloqueio. | E |
| **RF06** | O sistema deve oferecer assistente guiado de **sete etapas** para sulcos: área/geometria, solo, cultura, clima, avanço, operação e revisão. | E |
| **RF07** | O sistema deve permitir informar dados de solo, cultura, clima, geometria, operação, ensaio de avanço, ensaio de entrada e saída, erosão e recessão, com presets quando aplicável. | E |
| **RF08** | O sistema deve calcular e apresentar avanço, infiltração, tempo de oportunidade, lâminas, balanço hídrico, indicadores de desempenho e planejamento operacional. | E |
| **RF09** | O sistema deve avaliar comprimento de sulco, vazão máxima não erosiva, vazão reduzida e alternativas de manejo, emitindo alertas quando os limites forem excedidos. | I |
| **RF10** | O sistema deve apresentar auditoria do cálculo, separando dados informados, valores calculados, hipóteses, origem dos dados e alertas. | I |

### 6.3 Faixas

| ID | Requisito | Prioridade |
|---|---|---|
| **RF11** | O sistema deve oferecer assistente guiado de **oito etapas** para faixas, incluindo dimensões da faixa e avanço/manejo. | E |
| **RF12** | O sistema deve permitir informar geometria, solo, cultura, clima, ensaio de avanço, infiltração, condição de jusante, cobertura, manejo, IRN e operação. | E |
| **RF13** | O sistema deve calcular e apresentar avanço, recessão, infiltração, lâminas, eficiências, perdas, balanço hídrico e planejamento operacional. | E |
| **RF14** | O sistema deve buscar alternativas de vazão e comprimento que maximizem a eficiência de aplicação, registrando candidatas viáveis e rejeitadas com o motivo. | I |
| **RF15** | O sistema deve disponibilizar tabelas de referência de Marr e Booher para apoio ao dimensionamento, sem usá-las como cálculo automático. | D |
| **RF16** | O sistema deve validar a largura máxima da faixa pela declividade transversal e emitir aviso quando a geometria ou o modelo estiverem fora do domínio. | E |
| **RF17** | O sistema deve apresentar auditoria do cálculo e as restrições do modelo (jusante aberto, vazão constante, declive único). | I |

### 6.4 Inundação / bacias

| ID | Requisito | Prioridade |
|---|---|---|
| **RF18** | O sistema deve permitir escolher o regime **intermitente** ou **permanente/contínuo**. | E |
| **RF19** | O sistema deve oferecer assistente guiado de **oito etapas** para inundação: regime, área, tabuleiro/taipa, solo, cultura, clima, operação e revisão. | E |
| **RF20** | O sistema deve permitir informar geometria do tabuleiro, taipa, declividade, solo, cultura, clima, IRN, vazão, lâminas e dados do arroz, conforme o regime. | E |
| **RF21** | O sistema deve calcular e apresentar avanço, lâminas, infiltração, eficiência, vazões de enchimento/manutenção, turno de rega, volumes e planejamento operacional. | E |
| **RF22** | O sistema deve disponibilizar uma tela de referência do método sem perder o estado do projeto em edição. | D |
| **RF23** | O sistema deve validar a regra 2/3, os limites de taipa, a área do tabuleiro e a declividade máxima, bloqueando ou alertando conforme o caso. | E |
| **RF24** | O sistema deve apresentar auditoria do cálculo e as restrições do modelo de inundação. | I |

### 6.5 Validação, revisão e resultados

| ID | Requisito | Prioridade |
|---|---|---|
| **RF25** | O sistema deve validar entradas obrigatórias, valores finitos, faixas numéricas e unidades, distinguindo erro bloqueante, aviso orientativo, fora do domínio, ausência de convergência e modelo não implementado. | E |
| **RF26** | O sistema deve exigir confirmação de cada etapa e liberar o botão **Calcular** somente após todas as etapas obrigatórias estarem confirmadas. | E |
| **RF27** | O sistema deve apresentar tela de revisão com pendências, avisos e resumo dos dados antes do cálculo. | E |
| **RF28** | O sistema deve exibir KPIs, classificação de desempenho, alertas, resumo textual e gráficos de avanço, infiltração, tempo de oportunidade, balanço hídrico, perfil longitudinal e barras de desempenho. | E |
| **RF29** | O sistema deve recomendar alternativas orientativas, como busca de vazão em faixas e avaliação de comprimento em sulcos, sem prescrever decisões agronômicas. | I |

### 6.6 Cenários

| ID | Requisito | Prioridade |
|---|---|---|
| **RF30** | O sistema deve salvar cenários localmente com nome, método, parâmetros de entrada, resultados, data de criação e data de modificação. | E |
| **RF31** | O sistema deve listar e buscar cenários por nome ou método, com ordenação e estado vazio orientativo. | E |
| **RF32** | O sistema deve permitir abrir, visualizar detalhes, editar e excluir cenários salvos, com confirmação antes da exclusão. | E |
| **RF33** | O sistema deve comparar dois ou mais cenários **do mesmo método**, destacando as melhores métricas e exibindo gráficos comparativos. | I |
| **RF34** | O sistema deve semear cenários de exemplo na primeira execução e migrar automaticamente cenários do formato legado em `SharedPreferences` para SQLite. | I |

### 6.7 Exportação, importação e compartilhamento

| ID | Requisito | Prioridade |
|---|---|---|
| **RF35** | O sistema deve exportar um cenário em **CSV** com separador `;`, decimal com vírgula e BOM UTF-8, contendo parâmetros e resultados principais. | E |
| **RF36** | O sistema deve exportar um cenário em **PDF A4**, com cabeçalho, identificação do método, data de geração e seções de parâmetros e resultados. | E |
| **RF37** | O sistema deve permitir gravar o arquivo exportado no destino escolhido pelo usuário, compartilhar em Android/iOS e baixar no navegador. | E |
| **RF38** | O sistema deve importar **CSV gerado pelo próprio IrrigaSIM**, validar o cabeçalho e os campos obrigatórios e apresentar o cenário reconstruído para revisão antes de salvar. | E |
| **RF39** | O sistema deve rejeitar arquivos CSV de formato desconhecido com mensagem amigável, sem alterar os cenários existentes. | E |

### 6.8 Perfil, acessibilidade e tutorial

| ID | Requisito | Prioridade |
|---|---|---|
| **RF40** | O sistema deve permitir editar nome, instituição e curso do perfil, exibindo total de simulações e método mais usado. | I |
| **RF41** | O sistema deve permitir configurar tema claro/escuro, alto contraste, texto em negrito, tamanho da fonte, redução de animações e modo leitor de tela, persistindo as preferências. | E |
| **RF42** | O sistema deve oferecer tutorial embutido em Markdown, organizado por categorias, com atalhos para telas reais. | I |
| **RF43** | O sistema deve exibir unidades e formatar números no padrão pt-BR (vírgula decimal), com conversão explícita entre unidades de tempo, comprimento, vazão e lâmina. | E |
| **RF44** | O sistema deve operar sem login, cadastro ou backend, mantendo perfil, preferências e cenários apenas no dispositivo. | E |

---

## 7. Regras de negócio

As regras abaixo são a especificação normativa dos cálculos. As equações
completas, exemplos numéricos e observações sobre divergências das fontes estão
nos documentos de fórmulas referenciados no início deste arquivo.

### 7.1 Regras gerais

| ID | Regra | Condição / critério |
|---|---|---|
| **RN-G01** | **Unidades e conversão.** Tempos de avanço e infiltração em minutos; lâminas em mm; comprimentos em m; vazões em L/s ou m³/min conforme a equação; declividades em % ou m/m conforme indicado. | Toda fórmula deve declarar a unidade de entrada e de saída; conversões devem ser explícitas. |
| **RN-G02** | **Dado ausente não é zero.** Campo não informado permanece nulo e não participa do cálculo; nunca deve ser convertido silenciosamente em zero. | Ausência de insumo obrigatório bloqueia o cálculo com `entrada_invalida`. |
| **RN-G03** | **Validação tipada.** Os status são `valido_no_modelo`, `aviso_orientativo`, `entrada_invalida`, `fora_do_dominio`, `sem_convergencia`, `balanco_inconsistente`, `dado_fonte_suspeito` e `modelo_nao_implementado`. | Apenas `valido_no_modelo` e `aviso_orientativo` permitem resultado utilizável sem ressalva bloqueante. |
| **RN-G04** | **IRN e turno de rega.** `IRN = ((UCC − UPMP) / 10) · Ds · z · f`; `TR = IRN / (ETc − Pef)`. | `UCC > UPMP`; `0 < f ≤ 1`; `ETc − Pef > 0`; turno operacional mínimo de 1 dia. |
| **RN-G05** | **Indicadores de desempenho.** `Ea = (lâmina armazenada / lâmina aplicada) · 100`; `Er = Σ min(Zi, IRN) / (IRN · n) · 100`; `CUC = (1 − Σ|Zi − Z̄| / (n · Z̄)) · 100`; `DU = média do terço inferior / média geral · 100`. | `Zi` é a lâmina infiltrada no ponto `i`; `n` é o número de pontos; resultados em %. |
| **RN-G06** | **Perdas.** `Pp = máx(0, (Lmi − LL) / Lm) · 100`; `Pe = 100 − Ea − Pp`. | `Lmi` é a lâmina média infiltrada, `LL` a lâmina líquida necessária e `Lm` a lâmina média aplicada. |
| **RN-G07** | **Classificação de desempenho.** Ea: ≥85 Excelente, ≥75 Bom, ≥65 Regular, <65 Ruim. CUC: ≥90 Excelente, ≥80 Bom, ≥70 Regular, <70 Ruim. DU: ≥85 Excelente, ≥75 Bom, ≥65 Regular, <65 Ruim. | Limiares de referência didática; não substituem critério de projeto. |
| **RN-G08** | **Planejamento operacional.** `NTS = (Lt · Wt) / (L · E)`; `NSD = NTS / PI`; `TIP = ti + tmud`; `NPD = TDF / TIP`; `NSP = NSD / NPD`; `Q = NSP · Q0 + PC`. | Contagens inteiras arredondadas para cima; `NPD` limitado pela jornada; agenda inviável se `dias_necessarios > PI` ou `Q > vazão disponível`. |
| **RN-G09** | **Proveniência e auditoria.** Cada dado deve indicar origem: informado, medido em campo, calculado por equação, assumido ou proveniente de preset. | Resultados devem distinguir dados informados, calculados, hipóteses e alertas. |
| **RN-G10** | **Exportação CSV.** Formato `Seção;Campo;Valor`, UTF-8 com BOM, decimal com vírgula, campos com `;` entre aspas. | Importação aceita exatamente esse formato; CSV resumido não reconstrói curvas nem planejamento. |
| **RN-G11** | **Versionamento e migração.** Cenários e projetos possuem versão de contrato; campos antigos ausentes permanecem nulos. | Migração deve ser idempotente e não pode inventar valores. |

### 7.2 Regras de sulcos

| ID | Regra | Fórmula / condição |
|---|---|---|
| **RN-S01** | **Curva de avanço.** O tempo de avanço segue `T(x) = k · x^b`. | `x` em m; `T` em min; `k` e `b` ajustados por dois pontos ou mínimos quadrados em log-log. |
| **RN-S02** | **Ajuste por dois pontos.** `b = (ln(T0,5x) − ln(Tx)) / ln(0,5)`; `k = Tx / x^b`. | Requer `T0,5x`, `Tx` e `x` positivos. |
| **RN-S03** | **Ajuste por mínimos quadrados.** Linearização `log T = log k + b · log x`; `b = (Σxy − ΣxΣy/N) / (Σx² − (Σx)²/N)`; `a = ȳ − b·x̄`; `k = 10^a`. | Descartar pontos com `x ≤ 0` ou `T ≤ 0`. |
| **RN-S04** | **Infiltração por entrada e saída.** `VI = K · T^n` (VI em mm/h; T em min). | Ajuste log-log com `T > 0` e `VI > 0`; remover `T = 0`. |
| **RN-S05** | **Infiltração acumulada.** `I = K / (60 · (n + 1)) · T^(n+1)`. | `I` em mm; `K` em mm/h; `T` em min; `n ≠ −1`. |
| **RN-S06** | **Tempo de oportunidade.** `To(i) = Tc − Tx(i) + Td + Trec(i)`; tempo de reposição `Tr = Tc − Tx`. | `Tc` é o tempo de corte/irrigação; `Td` é a drenagem; `Trec` é a recessão. |
| **RN-S07** | **Vazão máxima não erosiva.** `qmax = c / S^a` (L/s; `S` em %), com `c` e `a` por textura; forma simplificada `qmax = 0,631 / S`. | Tabela: muito fina `0,892/0,937`; fina `0,988/0,550`; média `0,613/0,733`; grossa `0,644/0,704`; muito grossa `0,665/0,548`. |
| **RN-S08** | **Faixa operacional de vazão.** A vazão adotada deve ficar preferencialmente entre 0,5 e 2 L/s, com valor comum de 1,0 L/s, e não pode exceder `qmax`. | Vazão acima de `qmax` gera alerta de risco erosivo; abaixo da vazão reduzida gera alerta de avanço lento. |
| **RN-S09** | **Lâmina média aplicada com vazão constante.** `Lm = (Tt · qc) / (C · L) · 3600`. | `Tt` em h; `qc` em L/s; `C` e `L` em m; `Lm` em mm. |
| **RN-S10** | **Lâmina média aplicada com redução de vazão.** `Lm = ((Tt − Tr) · qi + Tr · qr) / (C · L) · 3600`. | `Tr` deve ser múltiplo de `Tt` quando possível; `qi` e `qr` em L/s. |
| **RN-S11** | **Lâmina média infiltrada.** `Lmi = (Li + Lf) / 2` ou média das lâminas nas estacas. | Usar a mesma unidade (mm) para `Li`, `Lf` e `Lm`. |
| **RN-S12** | **Eficiência de distribuição.** `Ed = Lf / ((Li + Lf)/2) · 100`. | Referência: `Ed > 70%`, exceto solos muito permeáveis. A fonte admite 70% ou 80%; adotar 70% como padrão e manter o limite parametrizável. |
| **RN-S13** | **Eficiência de aplicação.** `Ea = Lf / Lm · 100`. | Mínimo aceitável 60%; ideal acima de 70%. A fonte admite ideal de 70% ou 75%; adotar 70% como padrão e manter o limite parametrizável. |
| **RN-S14** | **Grau de adequação.** `GA = lâmina infiltrada útil / lâmina requerida · 100`. | `GA = 100%` ideal; `<100%` déficit; `>100%` excesso/percolação. |
| **RN-S15** | **Perdas.** `Pp = (Lmi − LL) / Lm · 100`; `Pe = (Lm − Lmi) / Lm · 100`. | Referências: `Pp ≤ 15%` e `Pe ≤ 10%`; conferir `Pp + Pe ≈ 100% − Ea`. |
| **RN-S16** | **Vazão reduzida.** `Qr = (f0 · L · E · fator) / 3600`, com `fator` entre 1,0 e 1,1. | `f0` em mm/h; `L` e `E` em m; `Qr` em L/s. O fator 1,1 é opcional e deve ser auditado. |
| **RN-S17** | **Tempo de irrigação e turno.** `Ti = t0 + ta`; `TR = CRA / (ETc − Pe)`. | `Ti`, `t0` e `ta` em h; `CRA` em mm; `ETc` e `Pe` em mm/dia; `ETc − Pe > 0`. |
| **RN-S18** | **Dimensionamento da área.** `NTS = (Lt · Wt) / (L · E)`; `NSD = NTS / PI`; `TIP = ti + tmud`; `NPD = TDF / TIP`; `NSP = NSD / NPD`; `Q = NSP · Q0 + PC`. | `NTS` e `NSP` arredondados para cima; `NPD` pela jornada; `PC` são perdas em L/s. |
| **RN-S19** | **Comprimento por Criddle.** `Ta = To / 4` para estimar o tempo de avanço máximo e o comprimento máximo do sulco. | Aplicável quando o usuário opta por dimensionar o comprimento. |
| **RN-S20** | **Tipos de sulco.** O motor de sulco aberto só simula tipos compatíveis com escoamento terminal; tipos fechados ou com dinâmica não representada devem ser bloqueados com explicação. | O bloqueio ocorre antes do cálculo. |

### 7.3 Regras de faixas

| ID | Regra | Fórmula / condição |
|---|---|---|
| **RN-F01** | **Desnível transversal máximo.** `D ≤ (2/5) · hm ≤ (2/5) · 10 ≤ 4 cm ≤ 0,04 m`. | `hm` é a lâmina normal que se movimenta sobre a faixa. |
| **RN-F02** | **Largura da faixa.** `D = St · L`, logo `L = D / St`; largura usual entre 4 e 20 m. | `St` é a declividade transversal; a largura deve ser submúltiplo da largura da área. |
| **RN-F03** | **Tempo de depleção e recessão.** `td = ti + (y0 · L) / (2 · Q0)`; `tr − td = 0,095 · n^0,47565 · Sy^0,20725 · L^0,6829 / (VIM^0,52435 · S0^0,237825)`. | Unidades coerentes; `n` é Manning; `Sy` é a relação de volume de escoamento. |
| **RN-F04** | **Lâmina e volume de escoamento.** `Sy = yf / L`; `yf = ((Q0 − VIM · L) · n / (60 · S0^0,5))^0,6`; `Qf = Q0 − VIM · L`. | `Q0` em m³/min/m; `L` em m; `yf` em m. |
| **RN-F05** | **Velocidade de infiltração média.** `VIM = (a · k / 2) · [td^(a−1) + (td − ta)^(a−1)] + VIB`. | `k`, `a` e `VIB` da equação de Kostiakov-Lewis; tempos em min. |
| **RN-F06** | **Infiltração acumulada.** `I = k · to^a + VIB · to`; volume infiltrado por trapézios `Vi = (L / 2n) · (I0 + 2I1 + … + In)`. | `I` em mm; `to` em min; `n` é o número de intervalos. |
| **RN-F07** | **Vazão máxima não erosiva (Hart et al.).** `Qmax = 0,01059 · S0^−0,75` (m³/min/m). | Usar o valor para culturas que não cobrem toda a superfície; usar o dobro para cobertura total. |
| **RN-F08** | **Vazão máxima alternativa.** `Qmax = (Vmax^ρ2 · n² / (3600 · S0 · ρ1))^(1/(ρ2−2))`. | `ρ1`, `ρ2` e `Vmax` informados/auditados; `ρ2 ≠ 2`. |
| **RN-F09** | **Vazão mínima (Walker e Skogerboe).** `Qmin = 0,000357 · L · S0^0,5 · n^−1` (m³/min). | `L` em m; `S0` em m/m; `n` positivo. |
| **RN-F10** | **Comprimento da faixa.** `L ≤ Qmax / VIB`. | Arredondar para submúltiplo do comprimento da área imediatamente inferior. |
| **RN-F11** | **Profundidade na entrada.** `y0 = (Q0² · n² / (3600 · S0))^0,3`. | Verificar se `y0` não excede a altura dos diques. |
| **RN-F12** | **Tempo de oportunidade (Newton-Raphson).** Resolver `k · t0^a + VIB · t0 = IRN` com `t0(i+1) = t0(i) − (k·t0(i)^a + VIB·t0(i) − IRN) / (k·a·t0(i)^(a−1) + VIB)`. | Chute inicial 100 min; parar quando `|Δt0| < 0,1 min`. |
| **RN-F13** | **Avanço por balanço volumétrico.** `Q0 · tx = 0,77 · A0 · L + σz · k · tx^a · L + VIB · tx · L / (1 + r)`; `σz = (a + r(1−a) + 1) / ((1+a)(1+r))`; `r = (ln Lmax − ln Lmed) / (ln txmax − ln txmed)`. | Resolver `tx` e `r` por Newton; chute `tx = 5,0 · A0 · L / Q0`; `r` inicial entre 0,5 e 0,9. |
| **RN-F14** | **Correção de Newton.** `corr = (Q0·tx − 0,77·A0·L − σz·k·tx^a·L − VIB·tx·L/(1+r)) / (Q0 − σz·a·k·L/tx^(1−a) − VIB·L/(1+r))`. | Se `|corr|` desprezível, adotar `tx`; caso contrário, repetir. Se `Q0` for pequeno para `L`, não converge: aumentar vazão ou reduzir comprimento. |
| **RN-F15** | **Área molhada em nível.** `A0 = (Q0² · n² · X / 3600)^(3/13)`. | Em solos em declive, usar `L`; em nível, substituir também `A0` pela equação da área molhada. |
| **RN-F16** | **Revisão de r.** `r(i+1) = ln(2) / (ln tx − ln txmed)`. | Repetir até a diferença entre `r(i)` e `r(i+1)` ser desprezível. |
| **RN-F17** | **Adequação da irrigação.** `Io = k · td^a + VIB · td`. | Se `Io > IRN`, irrigação adequada (`td > to`); se `Io < IRN`, inadequada (`td < to`). |
| **RN-F18** | **Tempo de irrigação e Ea (adequada).** `ti = td − (y0 · L) / (2 · Q0)`; `Ea = (IRN · L) / (Q0 · ti) · 100`. | `ti` em min; `Q0` em m³/min/m; `IRN` em mm. |
| **RN-F19** | **Eficiências e perdas (faixas).** `Ea = (IRN · Xa + Vd) / (Q0 · ti) · 100`; `Pp = (Va − IRN · Xa) / (Q0 · ti) · 100`; `Pe = 100 − Ea − Pp`; `Er = (IRN · Xa + Vd) / (IRN · L) · 100`. | `Va` é o volume infiltrado na região adequada; `Vd` na região deficiente. |
| **RN-F20** | **Otimização da vazão inicial.** Reduzir `Q0` em incrementos de 0,05 L/s e repetir os passos de dimensionamento até maximizar `Ea`. | O resultado deve registrar a vazão, o tempo de irrigação e a eficiência selecionados. |
| **RN-F21** | **Dimensionamento do conjunto de parcelas.** `TIP = ti + tmu`; `NPD = TDF / TIP`; `APP = (Wt · Lt) / (NPD · PI)`; `W0 = APP / (NFP · L)`; `NTF = NFP · NPD · PI`; `Qt = NFP · W0 · Q0`. | `W0` deve ser submúltiplo da largura da área; `PI` em dias; `TDF` em h. |
| **RN-F22** | **Tabelas de referência.** As tabelas de Marr e Booher orientam faixas, declividades, vazões e diâmetros. | Uso apenas como referência; não substituem o cálculo. Valores suspeitos da fonte devem ser sinalizados. |
| **RN-F23** | **Domínio do motor de faixas.** O modelo exige `S0 > 0`, `k > 0`, `0 < a < 1`, `VIB ≥ 0`, `IRN > 0`, `Q0 > 0` e `n > 0`. | Jusante fechado, redução de vazão, reuso, corte precoce e perfil variável não são simulados e devem ser bloqueados com status adequado. |

### 7.4 Regras de inundação / bacias

| ID | Regra | Fórmula / condição |
|---|---|---|
| **RN-I01** | **Tamanho do tabuleiro (Henderson).** `A = 100 · Q / VIB`. | `A` em m²; `Q` em m³/h; `VIB` em mm/h. |
| **RN-I02** | **Regra 2/3.** `Z < (2/3) · Lm`; `Lm = (Li + Lf) / 2`. | `Z` é o desnível admissível; `Lm` é a lâmina média no tabuleiro; `Li` e `Lf` são as lâminas inicial e final. A fonte usa a mesma forma para a largura média do canal; no motor, `Lm` é a lâmina média. |
| **RN-I03** | **Declividade e profundidade.** `S0 = Sf = y0 / X`; `y0 = (Q0² · n² · X / 3600)^0,23`. | O núcleo adota o expoente exato `3/13` para evitar acúmulo de erro. |
| **RN-I04** | **Infiltração no início da área.** `I0 = k · ta^a + VIB · ta + 0,80 · y0 + Q0 · (ti − ta) / L`. | Os dois primeiros termos são a infiltração durante o avanço; o terceiro é a lâmina média. |
| **RN-I05** | **Tempo de irrigação (intermitente).** `ti = (IRN · L − 0,8 · y0 · L) / Q0 + ta`; adotar `ti = max(ta, ...)`. | O corte não pode ocorrer antes de a água atingir o fim do tabuleiro. |
| **RN-I06** | **Vazão máxima não erosiva.** `Q0max = (Vmax^(13/3) · n² · L / 3600)^(3/7)` (m³/m/min). | `Vmax` é a velocidade máxima não erosiva; `n` é Manning; `L` em m. |
| **RN-I07** | **Avanço por balanço volumétrico.** Mesma forma de RN-F13/RN-F14, com `A0` da equação da área molhada e `r` revisado por `r(i+1) = ln(2) / (ln tx − ln txmed)`. | Resolver por Newton-Raphson; se `Q0` for pequeno para `L`, não converge. |
| **RN-I08** | **Área molhada em nível.** `A0 = (Q0² · n² · X / 3600)^(3/13)`. | Para `txmed`, substituir `L` por `0,5·L` e, em nível, também `A0`. |
| **RN-I09** | **Eficiência de aplicação (intermitente).** `Ea = (IRN · L) / (Q0 · ti) · 100`. | `Q0` em m³/min/m; `ti` em min; `L` em m; `IRN` em mm. |
| **RN-I10** | **Largura e número de tabuleiros.** `W0 = APP / (NTP · L)`; `NTT = NTP · NPD · PI`. | `APP` é a área mínima por parcela; `NTP` é o número de tabuleiros por parcela. |
| **RN-I11** | **Vazão total e operação.** `Q = W0 · NTP · Q0`; `TPP = ti + tm`; `NPD = floor(TDF / TPP)`; `APP = área total / (NPD · PI)`. | Adotar a parte inteira de `NPD`; manter o valor teórico para auditoria. |
| **RN-I12** | **Irrigação contínua — enchimento.** `Qe = 0,116 · (φ·Z + Lm + ETpc·TR + K0·TR) · A / TR`; `TR = (DTA · f · Z) / ETc`. | `Qe` em L/s; `A` em ha; `φ` decimal; `Z` em mm na equação de `Qe` e em cm em `DTA · f · Z` (DTA em mm/cm, de modo que o produto resulte em mm); `ETpc`, `K0` e `ETc` em mm/dia; `TR` em dias. |
| **RN-I13** | **Irrigação contínua — manutenção.** `Qm = 0,116 · (ETpc + K0) · A`; `Ec = Qm / Qd · 100`; `Ea = Les / Las · 100`; `Las = Qm · ti / A · 3600`. | `Qm` em L/s; `Qd` é a vazão derivada; `A` em m² na equação de `Las`; `ti` em h. |
| **RN-I14** | **Limites do tabuleiro e da taipa.** Área do tabuleiro entre 1 m² e 5 ha; base da taipa entre 0,60 e 1,80 m; altura entre 0,60 e 0,80 m; margem livre entre 0,05 e 0,20 m. | Fora desses limites: `entrada_invalida`. |
| **RN-I15** | **Declividade e regra 2/3.** Declividade longitudinal deve ser `< 2%`; o desnível real `Δz = declividade · L` não pode exceder `2/3 · Lm`. | Violação resulta em `fora_do_dominio`. |
| **RN-I16** | **Intervalo entre irrigações.** O intervalo informado deve ser maior ou igual ao turno de rega calculado pela IRN: `intervalo ≥ IRN / (ETc − Pef)`. | Intervalo menor gera `aviso_orientativo`. |
| **RN-I17** | **Vazão aplicada.** A vazão total informada não deve superar `Q0max`; se superar, a aula recomenda usar `Q0max`. | Excesso gera `aviso_orientativo`; não bloqueia automaticamente. |
| **RN-I18** | **Domínio do motor de inundação.** Considerar apenas bacias/tabuleiros de forma regular e escoamento em uma única direção. | Regime permanente não usa balanço de IRN; usa vazão de enchimento/manutenção. |

### 7.5 Regras de consistência e interpretação

| ID | Regra | Condição / critério |
|---|---|---|
| **RN-C01** | **Balanço hídrico coerente.** `Pp + Pe` deve ser compatível com `100% − Ea`, dentro da tolerância numérica adotada. | Inconsistência relevante gera `balanco_inconsistente`. |
| **RN-C02** | **Extrapolação de avanço.** Se o tempo calculado exceder o domínio da curva ajustada, o resultado deve ser sinalizado como extrapolado. | Não ocultar extrapolação; exibir alerta. |
| **RN-C03** | **Comparação de cenários.** Só comparar cenários do mesmo método; destacar melhores valores por métrica, sem misturar unidades. | Cenários de métodos diferentes não entram na mesma comparação. |
| **RN-C04** | **Exclusão de cenário.** A exclusão deve ser confirmada e remove o registro do banco local; não há lixeira nem sincronização. | Ação irreversível no dispositivo. |
| **RN-C05** | **Importação segura.** A importação não sobrescreve cenário existente; cria um novo registro após revisão e confirmação. | ID é gerado apenas ao salvar. |
| **RN-C06** | **Relatório PDF.** O PDF deve refletir as mesmas seções e valores do resumo do cenário exportado em CSV. | Divergência entre CSV e PDF é defeito. |

---

## 8. Requisitos não funcionais

### 8.1 Acessibilidade

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF01** | A interface deve atender às diretrizes **WCAG 2.1 nível AA** e, no contexto acadêmico/governamental brasileiro, ao **eMAG**. | Contraste mínimo de 4,5:1 para texto normal e 3:1 para texto grande; nenhuma informação transmitida apenas por cor. | Auditoria manual com verificador de contraste + inspeção das telas + testes de acessibilidade. |
| **RNF02** | O texto deve poder ser ampliado sem perda de conteúdo ou funcionalidade. | Até 200% de ampliação sem sobreposição, corte ou rolagem horizontal obrigatória. | Teste com o tamanho máximo de fonte do app e com escala do sistema em 200%. |
| **RNF03** | Componentes interativos devem ter rótulos semânticos e ser navegáveis por leitor de tela. | 100% dos botões, campos, gráficos e ícones com semântica/label; ordem de foco lógica. | TalkBack/VoiceOver + `Semantics` + testes de acessibilidade. |
| **RNF04** | Alvos de toque devem ser adequados ao uso em campo. | Área mínima de 44 × 44 dp (ou 48 × 48 dp quando aplicável). | Inspeção de layout e testes em dispositivos pequenos. |
| **RNF05** | Web e desktop devem permitir navegação por teclado. | Tab, Shift+Tab, Enter, Espaço e Esc funcionam nos fluxos principais; foco visível. | Teste manual em Web/Windows/Linux. |

### 8.2 Funcionamento offline

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF06** | Todas as funcionalidades de simulação, persistência, comparação, importação e exportação devem operar **100% offline**. | 0 requisições de rede obrigatórias; 100% dos fluxos principais concluídos em modo avião. | Teste em modo avião/sem rede em Android, iOS, Web e desktop. |
| **RNF07** | O aplicativo não deve exigir login, cadastro, backend ou serviço externo em tempo de execução. | 0 chamadas a API própria; 0 dependência de conta. | Inspeção de código/rede + teste de execução limpa. |
| **RNF08** | Links externos opcionais podem abrir o navegador, mas não podem ser condição para usar o app. | Funcionalidades principais disponíveis com links indisponíveis. | Teste com rede desligada e com `url_launcher` indisponível. |

### 8.3 Desempenho

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF09** | O cálculo de uma simulação padrão deve ser rápido em dispositivo de referência. | ≤ 2 s para um cenário típico de cada método. | Benchmark com `Stopwatch` nos testes e em dispositivo real. |
| **RNF10** | A abertura do app e a renderização dos resultados devem ser responsivas. | Abertura ≤ 5 s; tela de resultados ≤ 3 s após o cálculo. | Medição manual em dispositivo de referência. |
| **RNF11** | Listagem, busca e importação devem manter interatividade. | 1.000 cenários listados/buscados em ≤ 1 s; CSV de até 1 MB importado em ≤ 2 s. | Teste de carga com base sintética. |
| **RNF12** | O cálculo não deve bloquear a interface de forma perceptível. | Nenhum congelamento > 200 ms durante o processamento. | Profiling e teste manual. |

### 8.4 Compatibilidade e portabilidade

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF13** | O sistema deve funcionar em **Android, iOS, Web, Windows e Linux**. | Build e fluxo principal funcionando em cada plataforma. | CI de build + teste manual por plataforma. |
| **RNF14** | O sistema deve respeitar as versões mínimas declaradas no projeto. | Android conforme `flutter.minSdkVersion`; iOS 15.0+; Windows 10+; Linux x64 com GTK3; navegadores atuais. | `flutter doctor`, builds de release e testes em dispositivos/emuladores. |
| **RNF15** | O layout deve ser responsivo. | Larguras de 320 px a 1920 px sem overflow ou perda de conteúdo. | Testes de widget com diferentes tamanhos de tela. |

### 8.5 Usabilidade

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF16** | O fluxo guiado deve ser compreensível e curto. | No máximo 8 etapas por método; etapa atual, pendências e próximo passo sempre visíveis. | Inspeção de UI + teste de navegação. |
| **RNF17** | Mensagens de erro devem explicar o campo, o motivo e a correção. | 100% dos erros bloqueantes com mensagem acionável, sem código interno cru. | Revisão de textos + testes de formulário. |
| **RNF18** | Ações destrutivas devem exigir confirmação. | 100% das exclusões e descartes com confirmação. | Teste manual e de widget. |

### 8.6 Confiabilidade e integridade

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF19** | A persistência de cenários deve ser atômica e resistente a falhas. | Nenhuma perda de cenário já salvo em fechamento inesperado; migração idempotente. | Testes de persistência e migração. |
| **RNF20** | Falha de banco ou disco não deve derrubar o app. | App continua em modo memória e informa a limitação. | Teste com banco indisponível/corrompido. |
| **RNF21** | Resultados numéricos devem ser reproduzíveis. | Mesmos dados de entrada produzem os mesmos resultados dentro da tolerância definida. | Testes de regressão numérica e golden tests. |

### 8.7 Segurança e privacidade

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF22** | O sistema não deve coletar, transmitir ou compartilhar dados pessoais. | 0 telemetria; 0 envio de dados a servidores; dados apenas no dispositivo. | Inspeção de código/rede + teste offline. |
| **RNF23** | O tratamento de dados deve observar a **LGPD** no que couber a um app local sem cadastro. | Nenhum dado pessoal obrigatório; perfil é opcional e local. | Revisão de privacidade + inspeção de armazenamento. |
| **RNF24** | A exclusão de dados deve ser efetiva no dispositivo. | Excluir cenário remove o registro do SQLite; limpar preferências remove os dados locais. | Teste de persistência e de exclusão. |

### 8.8 Manutenibilidade e testabilidade

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF25** | O código deve passar na análise estática sem issues. | `flutter analyze` sem erros/warnings. | CI. |
| **RNF26** | A suíte de testes deve passar integralmente. | `flutter test` com 100% de sucesso. | CI. |
| **RNF27** | Cálculos devem ter testes de regressão e valores de referência. | Cobertura dos três métodos, fórmulas e bordas de domínio. | `test/features/irrigation/*_formulas_*`, golden tests. |
| **RNF28** | A arquitetura deve separar domínio, estado, persistência e UI. | Nenhuma dependência de `features` dentro de `shared`; domínio testável sem UI. | `test/architecture/*`. |

### 8.9 Armazenamento e ciclo de vida

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF29** | Cenários devem ser armazenados em SQLite local e preferências em `SharedPreferences`. | 100% dos cenários persistidos no banco; perfil/preferências nas chaves locais. | Testes de persistência. |
| **RNF30** | O sistema deve suportar um histórico razoável de cenários. | Pelo menos 1.000 cenários sem degradação superior a 2 s na listagem. | Teste de carga. |
| **RNF31** | O usuário deve poder exportar seus dados para backup manual. | CSV e PDF exportáveis a qualquer momento, sem depender de nuvem. | Teste de exportação. |

### 8.10 Localização e formatos

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF32** | A interface e os conteúdos devem estar em português do Brasil. | 100% dos textos visíveis em pt-BR. | Inspeção de UI e conteúdo. |
| **RNF33** | Números, datas e CSV devem seguir o padrão brasileiro. | Decimal com vírgula; CSV com `;`; UTF-8 com BOM; datas `dd/MM/aaaa` na UI e ISO na persistência. | Testes de formatação e importação/exportação. |
| **RNF34** | Unidades devem ser exibidas com clareza. | Toda grandeza com unidade no rótulo ou no valor; conversões explícitas. | Inspeção de formulários e resultados. |

### 8.11 Distribuição e documentação

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF35** | O projeto deve gerar artefatos de release para as cinco plataformas. | APK/AAB, iOS ZIP, Web ZIP, Linux TAR.GZ e Windows ZIP. | Workflow de build por tag `v*`. |
| **RNF36** | A documentação deve permitir executar, testar e entender o sistema. | README com pré-requisitos, execução, testes, build e arquitetura; tutorial embutido. | Revisão da documentação e teste de onboarding. |
| **RNF37** | Dependências de terceiros devem ter licenças compatíveis com uso acadêmico. | Nenhuma dependência com licença incompatível ou uso comercial obrigatório. | Auditoria de licenças no `pubspec.lock`. |

### 8.12 Eficiência de recursos

| ID | Requisito | Métrica | Forma de verificação |
|---|---|---|---|
| **RNF38** | O app não deve manter processos em segundo plano desnecessários. | 0 serviços em background; consumo de bateria compatível com uso interativo. | Inspeção de manifesto e profiling. |
| **RNF39** | O tamanho do aplicativo deve ser compatível com distribuição móvel. | APK de release sem assets desnecessários; meta ≤ 100 MB. | Medição do artefato de release. |

---

## 9. Matriz de rastreabilidade

A matriz liga cada requisito funcional às regras de negócio, aos requisitos não
funcionais e à evidência de verificação. Arquivos de teste são exemplos; a
verificação final inclui inspeção e teste manual quando indicado.

| RF | Regras de negócio | RNFs relacionados | Evidência de verificação |
|---|---|---|---|
| RF01 | RN-G09 | RNF13, RNF15, RNF16 | `test/features/home/home_screen_test.dart` |
| RF02 | — | RNF13, RNF14, RNF15 | Inspeção + `test/features/irrigation/home_method_navigation_test.dart` |
| RF03 | RN-G11 | RNF19, RNF21 | `test/features/home/home_screen_test.dart` + teste de deep link |
| RF04 | RN-S20 | RNF16, RNF17 | `test/models/tipo_sulco_declividade_test.dart` |
| RF05 | RN-S20 | RNF17 | `test/features/irrigation/furrow_domain_test.dart` |
| RF06 | RN-S01 a RN-S20 | RNF16, RNF17 | `test/features/irrigation/project_step_navigation_test.dart` |
| RF07 | RN-S01, RN-S04, RN-S07, RN-S16 | RNF17, RNF34 | `test/features/irrigation/sulcos_formulario_test.dart` |
| RF08 | RN-S01 a RN-S18 | RNF09, RNF21, RNF27 | `test/features/irrigation/sulcos_formulas_exaustivo_test.dart` |
| RF09 | RN-S07, RN-S08, RN-S16, RN-S19 | RNF17 | `test/features/irrigation/furrow_erosion_reduction_test.dart` |
| RF10 | RN-G09, RN-C02 | RNF21, RNF27 | `test/features/irrigation/furrow_balance_test.dart` |
| RF11 | RN-F01 a RN-F23 | RNF16, RNF17 | `test/features/irrigation/controlador_projeto_faixa_test.dart` |
| RF12 | RN-F01, RN-F05, RN-F23 | RNF17, RNF34 | `test/features/irrigation/faixa_formulario_test.dart` |
| RF13 | RN-F03 a RN-F21 | RNF09, RNF21, RNF27 | `test/features/irrigation/faixa_hidraulica_test.dart` |
| RF14 | RN-F20 | RNF09, RNF17 | `test/features/irrigation/faixa_planejamento_test.dart` |
| RF15 | RN-F22 | RNF34 | `test/features/irrigation/faixa_tabelas_referencia_test.dart` |
| RF16 | RN-F01, RN-F02, RN-F23 | RNF17 | `test/features/irrigation/faixa_formulario_test.dart` |
| RF17 | RN-F23, RN-G09 | RNF17, RNF21 | `test/features/irrigation/faixa_resultados_form_test.dart` |
| RF18 | RN-I01 a RN-I18 | RNF16 | `test/features/irrigation/basin_project_controller_test.dart` |
| RF19 | RN-I01 a RN-I18 | RNF16, RNF17 | `test/features/irrigation/basin_project_screen_test.dart` |
| RF20 | RN-I01 a RN-I18 | RNF17, RNF34 | `test/features/irrigation/basin_project_contract_test.dart` |
| RF21 | RN-I01 a RN-I13 | RNF09, RNF21, RNF27 | `test/features/irrigation/inundacao_formulas_exaustivas_test.dart` |
| RF22 | RN-I18 | RNF16 | `test/features/irrigation/basin_reference_screen_test.dart` |
| RF23 | RN-I14, RN-I15, RN-I16, RN-I17 | RNF17 | `test/features/irrigation/basin_project_contract_test.dart` |
| RF24 | RN-G09, RN-I18 | RNF21 | `test/features/irrigation/basin_results_screen_test.dart` |
| RF25 | RN-G02, RN-G03 | RNF17 | `test/features/irrigation/furrow_domain_test.dart`, `test/features/irrigation/faixa_persistencia_test.dart` |
| RF26 | RN-G03 | RNF16, RNF18 | `test/features/irrigation/project_step_navigation_test.dart` |
| RF27 | RN-G03, RN-G09 | RNF16, RNF17 | `test/features/irrigation/sulcos_ponta_a_ponta_test.dart` |
| RF28 | RN-G05, RN-G06, RN-G07 | RNF09, RNF10, RNF27 | `test/shared/irrigation/irrigation_chart_section_test.dart` |
| RF29 | RN-S08, RN-S16, RN-F20 | RNF17 | `test/features/irrigation/furrow_erosion_reduction_test.dart`, `test/features/irrigation/faixa_planejamento_test.dart` |
| RF30 | RN-G11, RN-G09 | RNF19, RNF29 | `test/models/cenario_salvo_test.dart` |
| RF31 | RN-G11 | RNF19, RNF30 | `test/features/cenarios/cenarios_screen_test.dart` |
| RF32 | RN-C03, RN-C04 | RNF18, RNF19, RNF24 | `test/features/cenarios/cenarios_screen_test.dart` |
| RF33 | RN-C03 | RNF15, RNF21 | `test/features/cenarios/comparacao_cenarios_test.dart` |
| RF34 | RN-G11 | RNF19 | `test/features/cenarios/cenarios_de_exemplo_test.dart` |
| RF35 | RN-G10 | RNF32, RNF33 | `test/features/cenarios/cenario_exportador_test.dart` |
| RF36 | RN-C06 | RNF10, RNF33 | `test/features/cenarios/cenario_exportador_test.dart`, `test/features/irrigation/pdf_contract_examples_test.dart` |
| RF37 | RN-G10 | RNF13, RNF14 | `test/features/cenarios/cenario_exportador_test.dart` |
| RF38 | RN-G10, RN-C05 | RNF17, RNF33 | `test/features/cenarios/cenario_importador_test.dart` |
| RF39 | RN-G03, RN-G10 | RNF17 | `test/features/cenarios/cenario_importador_test.dart` |
| RF40 | RN-G09 | RNF22, RNF23 | `test/features/perfil/perfil_sections_test.dart`, `test/features/perfil/perfil_privacidade_test.dart` |
| RF41 | — | RNF01, RNF02, RNF03, RNF04, RNF05 | `test/features/perfil/perfil_sections_test.dart`, `test/features/tutorial/tutorial_acessibilidade_test.dart` |
| RF42 | — | RNF01, RNF02, RNF36 | `test/features/tutorial/tutorial_screen_test.dart` |
| RF43 | RN-G01 | RNF32, RNF33, RNF34 | `test/shared/irrigation/formatacao_numerica_test.dart` |
| RF44 | RN-G02, RN-G11 | RNF06, RNF07, RNF22, RNF23, RNF24, RNF29 | `test/features/cenarios/local_scenario_store_persistence_test.dart`, `test/features/perfil/perfil_privacidade_test.dart` |

### 9.1 Cobertura das regras de negócio

| Grupo de regras | Requisitos funcionais cobertos | Requisitos não funcionais principais |
|---|---|---|
| RN-G01 a RN-G11 | RF07, RF08, RF13, RF21, RF25 a RF44 | RNF17, RNF21, RNF27, RNF33 |
| RN-S01 a RN-S20 | RF04 a RF10 | RNF09, RNF17, RNF21, RNF27 |
| RN-F01 a RN-F23 | RF11 a RF17 | RNF09, RNF17, RNF21, RNF27 |
| RN-I01 a RN-I18 | RF18 a RF24 | RNF09, RNF17, RNF21, RNF27 |
| RN-C01 a RN-C06 | RF10, RF17, RF24, RF28, RF32, RF33, RF36 | RNF18, RNF21, RNF24 |

## 10. Histórico de revisões

| Versão | Data | Autor | Descrição |
|---|---|---|---|
| 1.0 | 01/12/2026 | Equipe IrrigaSIM | Versão inicial com RF01–RF05 e RNF01–RNF02. |
| 1.1 | 03/12/2026 | Equipe IrrigaSIM | Ajuste do RF04 para exportação e inclusão do RF05 (simulação guiada). |
| 2.0 | 06/12/2026 | Equipe IrrigaSIM | Reestruturação completa: objetivo, escopo, stakeholders, glossário, premissas, 44 requisitos funcionais, regras de negócio dos três métodos, 39 requisitos não funcionais com métrica e verificação, matriz de rastreabilidade e histórico. |

## 11. Referências

- [Fórmulas — Sulcos](formulas/formulas_sulcos.md)
- [Fórmulas — Faixas](formulas/formulas_faixas.md)
- [Fórmulas — Inundação](formulas/formulas_inundacao.md)
- [Diagramas](diagramas/)
- [README do projeto](../../README.md)
- WCAG 2.1 — Web Content Accessibility Guidelines, nível AA.
- eMAG — Modelo de Acessibilidade em Governo Eletrônico.
- LGPD — Lei Geral de Proteção de Dados (Lei nº 13.709/2018).


fazer a implementação desses ultimos 3 topicos