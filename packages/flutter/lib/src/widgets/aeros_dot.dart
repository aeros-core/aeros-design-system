import 'package:flutter/material.dart';
import '../theme/aeros_theme_extension.dart';
import '../tokens/aeros_theme_tokens.g.dart';
import '../tokens/spacing.dart';

/// A small filled circle in an accent hue — the lightest way to say which
/// category a row belongs to (a calendar, a project, a source).
///
/// Colour alone never carries the meaning: put the dot beside the name it
/// stands for, or give it a [semanticLabel]. Without an [accent] (or a
/// [color]) it is a muted neutral dot.
class AerosDot extends StatelessWidget {
  const AerosDot({super.key, this.accent, this.color, this.size = AerosSpacing.s2, this.semanticLabel});

  /// The hue; the dot is its `solid`.
  final AerosAccent? accent;

  /// A colour that is not an accent — a status colour, say. Wins over [accent].
  final Color? color;

  /// Diameter. Defaults to 8.
  final double size;

  /// Announced for the dot. Null (the default) hides it from screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fill = color ?? (accent == null ? context.aerosColors.fgMuted : context.aerosAccents.of(accent!).solid);
    final dot = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: fill, borderRadius: const BorderRadius.all(Radius.circular(AerosShapeTokens.pill))),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: dot);
    return Semantics(label: semanticLabel, child: dot);
  }
}
