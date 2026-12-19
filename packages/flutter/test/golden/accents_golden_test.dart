import 'package:aeros_design_system/aeros_design_system.dart';
import 'package:flutter/material.dart';

import 'harness.dart';

void main() {
  goldenMatrix(
    'accents',
    size: const Size(720, 800),
    (context) => GoldenColumn(
      width: 680,
      children: [
        GoldenSection(
          'AerosIconTile tinted (every hue, then neutral)',
          child: GoldenRow(
            children: [
              for (final accent in AerosAccent.values) AerosIconTile(icon: Icons.flag_outlined, accent: accent),
              const AerosIconTile(icon: Icons.flag_outlined),
            ],
          ),
        ),
        GoldenSection(
          'AerosIconTile solid, lg (every hue, then neutral)',
          child: GoldenRow(
            children: [
              for (final accent in AerosAccent.values)
                AerosIconTile(
                  icon: Icons.flag_outlined,
                  accent: accent,
                  variant: AerosIconTileVariant.solid,
                  size: AerosIconTileSize.lg,
                ),
              const AerosIconTile(
                icon: Icons.flag_outlined,
                variant: AerosIconTileVariant.solid,
                size: AerosIconTileSize.lg,
              ),
            ],
          ),
        ),
        GoldenSection(
          'AerosIconTile sm',
          child: GoldenRow(
            children: [
              for (final accent in AerosAccent.values)
                AerosIconTile(icon: Icons.flag_outlined, accent: accent, size: AerosIconTileSize.sm),
            ],
          ),
        ),
        GoldenSection(
          'AerosDot (every hue, then neutral)',
          child: GoldenRow(
            children: [
              for (final accent in AerosAccent.values) AerosDot(accent: accent),
              const AerosDot(),
            ],
          ),
        ),
        GoldenSection(
          'AerosBadge with an accent',
          child: GoldenRow(
            children: [
              for (final accent in AerosAccent.values) AerosBadge(label: accent.name, accent: accent),
            ],
          ),
        ),
        GoldenSection(
          'AerosTag with an accent',
          child: GoldenRow(
            children: [
              for (final accent in AerosAccent.values) AerosTag(label: accent.name, accent: accent),
            ],
          ),
        ),
        GoldenSection(
          'AerosProgress with an accent',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final accent in [AerosAccent.teal, AerosAccent.violet, AerosAccent.orange]) ...[
                AerosProgress(value: 0.6, label: accent.name, accent: accent),
                const SizedBox(height: AerosSpacing.s3),
              ],
            ],
          ),
        ),
        GoldenSection(
          'AerosCard and AerosEmptyState with an accent',
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AerosCard(
                  accent: AerosAccent.iris,
                  title: 'Washed card',
                  child: Text(
                    'Its subtle fill and its border.',
                    style: AerosTypography.bodySm(color: context.aerosColors.fgSecondary),
                  ),
                ),
              ),
              const SizedBox(width: AerosSpacing.s4),
              const Expanded(
                child: AerosEmptyState(
                  icon: Icons.flag_outlined,
                  title: 'No goals yet',
                  description: 'The icon box takes the hue.',
                  accent: AerosAccent.orange,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
