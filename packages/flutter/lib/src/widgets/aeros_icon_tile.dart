import 'package:flutter/material.dart';
import '../theme/aeros_theme_extension.dart';
import '../tokens/aeros_theme_tokens.g.dart';

/// How an [AerosIconTile] carries its colour.
enum AerosIconTileVariant {
  /// A tinted fill with the glyph in the hue. The default: quiet enough to
  /// repeat down a list.
  tinted,

  /// The hue as the fill with an inverse glyph. For the one tile that names
  /// the screen or the section — not for every row.
  solid,
}

/// The size of an [AerosIconTile]: the box, and the glyph inside it.
enum AerosIconTileSize {
  sm(AerosSizeTokens.avatarSm, AerosSizeTokens.iconSm),
  md(AerosSizeTokens.avatarMd, AerosSizeTokens.iconMd),
  lg(AerosSizeTokens.avatarLg, AerosSizeTokens.iconLg);

  const AerosIconTileSize(this.box, this.icon);
  final double box;
  final double icon;
}

/// An icon on a small rounded square — what a thing is, at a glance.
///
/// With an [accent] the tile carries that hue, so an area, a category or a
/// source keeps one colour wherever it appears. Without one it is neutral
/// (`bgSubtle` and a secondary glyph).
///
/// The tile is decoration next to a label that says the same thing, so it is
/// hidden from screen readers unless [semanticLabel] is given.
class AerosIconTile extends StatelessWidget {
  const AerosIconTile({
    super.key,
    required this.icon,
    this.accent,
    this.variant = AerosIconTileVariant.tinted,
    this.size = AerosIconTileSize.md,
    this.semanticLabel,
  });

  final IconData icon;

  /// The hue. Null is the neutral tile.
  final AerosAccent? accent;
  final AerosIconTileVariant variant;
  final AerosIconTileSize size;

  /// Announced for the tile. Null (the default) hides it from screen readers.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final a = context.aerosColors;
    final hue = accent == null ? null : context.aerosAccents.of(accent!);
    final solid = variant == AerosIconTileVariant.solid;
    final (Color fill, Color glyph) = switch ((hue, solid)) {
      (final h?, true) => (h.solid, a.fgInverse),
      (final h?, false) => (h.bg, h.solid),
      (null, true) => (a.bgInverse, a.fgInverse),
      (null, false) => (a.bgSubtle, a.fgSecondary),
    };
    final tile = Container(
      width: size.box,
      height: size.box,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.all(
          Radius.circular(size == AerosIconTileSize.sm ? AerosShapeTokens.item : AerosShapeTokens.control),
        ),
      ),
      child: Icon(icon, size: size.icon, color: glyph),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: tile);
    return Semantics(label: semanticLabel, image: true, child: ExcludeSemantics(child: tile));
  }
}
