import 'package:material_ui/material_ui.dart';

/// Renderiza um ícone em PNG monocromático aplicando a cor do tema.
///
/// Os ícones ilustrados do IrrigaSIM são desenhados em traço, com fundo
/// transparente. O [ColorFilter] recolore os traços sem exigir uma variante
/// do arquivo para cada cor do tema.
class AppAssetIcon extends StatelessWidget {
  const AppAssetIcon(
    this.asset, {
    super.key,
    this.size = 24,
    this.color,
  });

  final String asset;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor =
        color ??
        IconTheme.of(context).color ??
        Theme.of(context).colorScheme.onSurface;

    return ExcludeSemantics(
      child: ColorFiltered(
        colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
        child: Image.asset(
          asset,
          width: size,
          height: size,
          filterQuality: FilterQuality.high,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}
