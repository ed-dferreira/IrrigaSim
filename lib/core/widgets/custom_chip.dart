import 'package:material_ui/material_ui.dart';
import 'package:irrigasim/app/app.dart';
import 'package:irrigasim/app/theme/app_animations.dart';

class CustomChip<T> extends StatelessWidget {
  final T value;
  final String label;
  final bool selected;
  final VoidCallback onSelected;
  final Color? selectedColor;

  const CustomChip({
    super.key,
    required this.value,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.selectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final chipColor = selectedColor ?? colorScheme.primary;
    final reduced = AppAccessibility.reducedAnimations(context);

    // O chip é um botão selecionável: além da cor, expõe estado e rótulo ao
    // leitor de tela (WCAG 1.4.1 e 4.1.2) e garante alvo de toque de 48 dp.
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onSelected,
      excludeSemantics: true,
      child: InkWell(
        onTap: onSelected,
        borderRadius: BorderRadius.circular(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
          child: AnimatedContainer(
            duration: animationDuration(
              reduced,
              normal: const Duration(milliseconds: 200),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? chipColor.withValues(alpha: 0.15)
                  : colorScheme.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? chipColor : colorScheme.outline,
                width: selected ? 2 : 1,
              ),
            ),
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: selected ? chipColor : colorScheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
