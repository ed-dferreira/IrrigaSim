# Revisão de conformidade UML 2.5 — diagramas IrrigaSIM

Data: 2026-12-01
Escopo: `docs/documentação_sistema/diagramas/*.svg`

## 1. Método

Cada SVG foi inspecionado em três níveis:

1. **Semântica da notação** — tipo de linha, ponta de seta, compartimentos, estereótipos e relação representada.
2. **Consistência com o código** — nomes, visibilidade, direção das associações e cardinalidades.
3. **Renderização** — validação XML e conversão para PNG para conferir recortes, sobreposições e conexões fora da caixa.

## 2. Resumo das correções

| Diagrama | Situação anterior | Correções aplicadas |
|---|---|---|
| `casos_de_uso.svg` | Export do draw.io em 307×292, recortado, com página embutida e nomes em negrito inconsistente; associações ator–caso de uso com ponta de seta. | Reescrito em SVG puro, 1200×780, com fronteira do sistema, ator, três casos de uso e associações contínuas **sem seta**. Tipografia uniforme e legenda de notação. |
| `diagrama_classes_compartilhado.svg` | Pacotes como retângulos tracejados; `«abstract»`, `«utility»`, `«le»`; dependências sólidas; generalização invertida entre `ScenarioService` e `LocalScenarioStore`; associação `parametros` invertida; atributos privados com `_`; rótulos de fim no lado errado. | Pacotes em notação de pasta; `«abstract»` removido e `CodecMetodo` em itálico; `«utility»` removido e operações estáticas sublinhadas; `«le»` → `«use»`; dependências tracejadas; associação navegável no lugar da generalização; direção de `parametros` corrigida; `_` → `-`; rótulos movidos para o fim correto; seta duplicada removida; rota de `anexos` sem cruzar `CodecMetodo`; multiplicidade `CenarioSalvo` → `SimulationResult` ajustada para `1`. |
| `diagrama_classes_metodos.svg` | Pacotes como retângulos tracejados; `«realize»`; classes implementadoras marcadas com `«AnexoSimulacao»` além das realizações tracejadas. | Pacotes em notação de pasta; `«realize»` removido (a linha tracejada + triângulo vazado já é realização); `«AnexoSimulacao»` removido dos implementadores; nomes centralizados nos cabeçalhos. |
| `diagrama_componentes.svg` | Dependências `«use»`/`«create»` com linha sólida; rótulo `«create» · «use»`; `«(de)serializa»`; dependências terminando na faixa, não no componente. | Dependências tracejadas; `«create» · «use»` → `«create»`; `«(de)serializa»` → `«use» (de)serializa`; linhas ajustadas para tocar os componentes; nota de perfil local e legenda; subtítulo atualizado. |
| `diagrama_sequencia.svg` | Mensagens síncronas com ponta aberta; `«create»` aplicado a uma linha de vida que já existia desde o topo; sem ativação das telas. | Mensagens síncronas com ponta cheia; linha de vida de `SimulationResult` criada no ponto do `«create»`; barras de ativação de `ProjectScreen` e `ResultsScreen`; retorno `resultado` reposicionado; nota de perfil e legenda. |

## 3. Checklist UML 2.5

| Item | Status | Observação |
|---|---|---|
| Ator e fronteira do sistema (casos de uso) | OK | Nome do sistema no canto superior esquerdo; ator fora da fronteira. |
| Associação ator–caso de uso sem navegabilidade | OK | Linha contínua, sem ponta de seta. |
| Classes com compartimentos de nome/atributos/operações | OK | Compartimentos separados por linhas. |
| Visibilidade `+`, `-`, `#`, `~` | OK | Prefixos `+`/`-` usados; `_` substituído por `-`. |
| Classe abstrata | OK | Nome em itálico, sem estereótipo `«abstract»`. |
| Interface | OK | `«interface»` no compartimento de nome. |
| Enumeração | OK | `«enumeration»` e literais. |
| Generalização | OK | Linha sólida + triângulo vazado. |
| Realização | OK | Linha tracejada + triângulo vazado. |
| Agregação compartilhada | OK | Losango vazado no lado do todo. |
| Composição | OK | Losango cheio no lado do todo (ver pendência da árvore comum). |
| Associação navegável | OK | Linha sólida + ponta aberta. |
| Dependência | OK | Linha tracejada + ponta aberta; `«use»`/`«create»` quando aplicável. |
| Componente | OK | Ícone de componente; estereótipos de camada documentados na nota de perfil. |
| Mensagem síncrona | OK | Linha sólida + ponta cheia. |
| Mensagem de retorno | OK | Linha tracejada + ponta aberta. |
| Criação (`«create»`) | OK | Linha de vida criada no ponto da mensagem. |
| Fragmentos `loop` e `alt` | OK | Operandos e guardas delimitados. |
| Barras de ativação | OK | Presentes nas linhas de vida que executam comportamento. |

## 4. Pendências conscientes

Estas pendências não impedem a leitura dos diagramas, mas ainda não são estritamente UML 2.5:

1. **Membros agrupados por vírgula/ponto e vírgula.**
   Exemplos: `+eficiencia, cuc, du: double`, `-k, a, vib: double`, `-listar, -salvar: Function`, `+duplicar(c); +comparar(a,b)`.
   Em UML 2.5, cada atributo/operação deve ocupar uma linha própria, com sua visibilidade e tipo. A correção exige reflow dos compartimentos (alguns ficariam muito comprimidos). Ocorrências:
   - `diagrama_classes_compartilhado.svg`: `IrrigationParameters`, `SimulationResult`, `CenarioSalvo`, `LocalScenarioStore`, `ProjectStore`, `CaracterizacaoArea`, `PlanejamentoOperacionalResultado`.
   - `diagrama_classes_metodos.svg`: `ProjetoSulco`, `ProjetoInundacao`, `AreaProjeto`, `RegistroAlternativaFaixa`, `DadosInfiltracaoFaixa`, `DadosInfiltracao`, `IndicadoresBalancoSulco`, `ResultadoFaixa`.
2. **Árvore de composição com tronco comum.**
   Em `diagrama_classes_metodos.svg`, cada projeto usa um losango e um tronco que se ramifica para as partes. UML representa cada associação separadamente; o efeito visual é equivalente, mas a notação é uma simplificação de layout.
3. **Faixas de camadas no diagrama de componentes.**
   São agrupamentos visuais de arquitetura, não elementos UML. A nota de perfil do diagrama registra isso explicitamente.
4. **Componentes sem portas/interfaces ball-and-socket.**
   O acoplamento é mostrado por dependências. Para uma visão estritamente de componentes UML 2, poderiam ser adicionadas interfaces providas/requeridas.
5. **Cobertura de casos de uso.**
   O diagrama mantém os três casos de uso originais. Se o escopo incluir gerenciamento/comparação de cenários, preferências e perfil, esses objetivos ainda não estão representados.
6. **Frame `sd` externo no diagrama de sequência.**
   O frame é opcional em UML 2.5; o diagrama usa título e notas no lugar.
7. **Estereótipos de camada.**
   `«app»`, `«view»`, `«viewmodel»`, `«provider»`, `«service»`, `«repository»`, `«adapter»`, `«model»`, `«core»` são um perfil local. A definição está na nota do `diagrama_componentes.svg` e na nota do `diagrama_sequencia.svg`. Em um projeto formal, o perfil deve ser declarado em um pacote `«profile»` separado.

## 5. Convenções do perfil local

Elemento base: `«component»` (indicado pelo ícone).

| Estereótipo | Uso |
|---|---|
| `«app»` | Raiz da aplicação / shell. |
| `«view»` | Tela ou widget de apresentação. |
| `«viewmodel»` | Controlador/coordenador de estado. |
| `«provider»` | Provider Riverpod. |
| `«service»` | Serviço de domínio/cálculo ou codec. |
| `«repository»` | Adaptador de persistência. |
| `«adapter»` | Adaptador de plataforma (arquivo, PDF, CSV). |
| `«model»` | Modelo/entidade de domínio. |
| `«core»` | Widgets e utilitários compartilhados. |

Dependências padrão: `«use»` e `«create»`. Linhas de vida do diagrama de sequência usam os mesmos estereótipos de camada.

## 6. Validação

- Os cinco arquivos passam em `xml.etree.ElementTree.parse`.
- Renderização conferida em PNG (ImageMagick) para `casos_de_uso.svg`, `diagrama_classes_compartilhado.svg`, `diagrama_classes_metodos.svg`, `diagrama_componentes.svg` e `diagrama_sequencia.svg`.
- O `casos_de_uso.svg` deixou de ser um export draw.io e passou a ser SVG puro, como os demais diagramas. A fonte editável do draw.io não está mais embutida nesse arquivo.
