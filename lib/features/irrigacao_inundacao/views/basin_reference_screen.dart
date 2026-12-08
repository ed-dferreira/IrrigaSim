import 'package:material_ui/material_ui.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:markdown/markdown.dart' show ExtensionSet;

import '../content/resumo_inundacao_aula8.dart';

/// Equivalente a `MarkdownStyleSheet.fromTheme`, mas construído a partir do
/// `ThemeData` do `material_ui`. O `flutter_markdown` ainda usa os tipos do
/// Material do SDK, então não é possível passar o tema da aplicação direto.
MarkdownStyleSheet _estiloMarkdown(ThemeData theme) {
  final corpo = theme.textTheme.bodyMedium ?? const TextStyle(fontSize: 14);
  final colors = theme.colorScheme;
  return MarkdownStyleSheet(
    // Links com sublinhado e cor de contraste do tema (WCAG 1.4.1/1.4.3):
    // a distinção não depende apenas da cor.
    a: TextStyle(
      color: colors.primary,
      decoration: TextDecoration.underline,
      decorationColor: colors.primary,
    ),
    p: corpo,
    pPadding: EdgeInsets.zero,
    code: corpo.copyWith(
      backgroundColor: theme.cardTheme.color,
      fontFamily: 'monospace',
      fontSize: (corpo.fontSize ?? 14) * 0.85,
    ),
    h1: theme.textTheme.headlineSmall,
    h1Padding: EdgeInsets.zero,
    h2: theme.textTheme.titleLarge,
    h2Padding: EdgeInsets.zero,
    h3: theme.textTheme.titleMedium,
    h3Padding: EdgeInsets.zero,
    h4: theme.textTheme.bodyLarge,
    h4Padding: EdgeInsets.zero,
    h5: theme.textTheme.bodyLarge,
    h5Padding: EdgeInsets.zero,
    h6: theme.textTheme.bodyLarge,
    h6Padding: EdgeInsets.zero,
    em: const TextStyle(fontStyle: FontStyle.italic),
    strong: const TextStyle(fontWeight: FontWeight.bold),
    del: const TextStyle(decoration: TextDecoration.lineThrough),
    blockquote: corpo,
    img: corpo,
    checkbox: corpo.copyWith(color: colors.primary),
    blockSpacing: 8,
    listIndent: 24,
    listBullet: corpo,
    listBulletPadding: const EdgeInsets.only(right: 4),
    tableHead: const TextStyle(fontWeight: FontWeight.w600),
    tableBody: corpo,
    tableHeadAlign: TextAlign.center,
    tablePadding: const EdgeInsets.only(bottom: 4),
    tableBorder: TableBorder.all(color: theme.dividerColor),
    tableColumnWidth: const FlexColumnWidth(),
    tableCellsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    tableCellsDecoration: const BoxDecoration(),
    blockquotePadding: const EdgeInsets.all(8),
    blockquoteDecoration: BoxDecoration(
      color: colors.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(2),
    ),
    codeblockPadding: const EdgeInsets.all(8),
    codeblockDecoration: BoxDecoration(
      color: theme.cardTheme.color ?? colors.surface,
      borderRadius: BorderRadius.circular(2),
    ),
    horizontalRuleDecoration: BoxDecoration(
      border: Border(top: BorderSide(width: 5, color: theme.dividerColor)),
    ),
  );
}

/// Tela didática com o resumo da Aula 8.
///
/// O conteúdo é uma constante Dart (`resumoInundacaoAula8`), portanto a tela
/// não depende de assets e continua disponível 100% offline (RNF06).
class BasinReferenceScreen extends StatelessWidget {
  const BasinReferenceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Referência — Aula 8')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Markdown(
            data: resumoInundacaoAula8,
            selectable: true,
            extensionSet: ExtensionSet.gitHubFlavored,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 48),
            styleSheet: _estiloMarkdown(theme),
          ),
        ),
      ),
    );
  }
}
