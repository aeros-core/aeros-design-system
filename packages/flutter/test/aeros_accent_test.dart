// Accent hues: the token sets, the theme extension, and the widgets that take one.
import 'dart:math' as math;

import 'package:aeros_design_system/aeros_design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child, {bool dark = false}) => MaterialApp(
      theme: dark ? AerosTheme.dark() : AerosTheme.light(),
      home: Scaffold(body: Center(child: child)),
    );

/// WCAG 2.x contrast ratio between two opaque colours.
double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05);
}

BoxDecoration _decoration(WidgetTester tester, Finder within) => tester
    .widget<Container>(find.descendant(of: within, matching: find.byType(Container)).first)
    .decoration! as BoxDecoration;

void main() {
  group('accent tokens', () {
    test('every hue resolves in both themes, and the themes differ', () {
      for (final accent in AerosAccent.values) {
        final light = AerosAccentColors.light.of(accent);
        final dark = AerosAccentColors.dark.of(accent);
        expect(light.solid, isNot(dark.solid), reason: accent.name);
        expect(light.subtle, isNot(dark.subtle), reason: accent.name);
      }
    });

    test('a hue label is AA on its chip and wash; the solid is a 3:1 mark', () {
      for (final (accents, aliases) in [
        (AerosAccentColors.light, AerosAliasColors.light),
        (AerosAccentColors.dark, AerosAliasColors.dark),
      ]) {
        for (final accent in AerosAccent.values) {
          final hue = accents.of(accent);
          expect(_contrast(hue.text, hue.bg), greaterThanOrEqualTo(4.5), reason: '${accent.name} text on bg');
          expect(_contrast(hue.text, hue.subtle), greaterThanOrEqualTo(4.5), reason: '${accent.name} text on subtle');
          expect(_contrast(hue.text, aliases.bgSurface), greaterThanOrEqualTo(4.5), reason: '${accent.name} text on surface');
          expect(_contrast(hue.solid, aliases.bgSurface), greaterThanOrEqualTo(3), reason: '${accent.name} solid on surface');
          expect(_contrast(aliases.fgInverse, hue.solid), greaterThanOrEqualTo(3), reason: '${accent.name} glyph on solid');
          expect(_contrast(aliases.fgMuted, hue.subtle), greaterThanOrEqualTo(4.5), reason: '${accent.name} muted text on subtle');
        }
      }
    });

    test('lerp interpolates every role', () {
      final mid = AerosAccentColors.lerp(AerosAccentColors.light, AerosAccentColors.dark, 0.5);
      expect(mid.rose.solid, Color.lerp(AerosAccentColors.light.rose.solid, AerosAccentColors.dark.rose.solid, 0.5));
      expect(AerosAccentColors.lerp(AerosAccentColors.light, AerosAccentColors.dark, 1).teal.text, AerosAccentColors.dark.teal.text);
    });
  });

  group('theme extension', () {
    testWidgets('context.aerosAccents follows the theme brightness', (tester) async {
      late AerosAccentColors seen;
      Widget probe() => Builder(builder: (context) {
            seen = context.aerosAccents;
            return const SizedBox();
          });
      await tester.pumpWidget(_app(probe()));
      expect(seen.iris.solid, AerosAccentColors.light.iris.solid);
      await tester.pumpWidget(_app(probe(), dark: true));
      await tester.pumpAndSettle();
      expect(seen.iris.solid, AerosAccentColors.dark.iris.solid);
    });

    test('an extension built without accents takes the set for its brightness', () {
      const ext = AerosThemeExtension(aliases: AerosAliasColors.dark, isDark: true);
      expect(ext.accents.gold.solid, AerosAccentColors.dark.gold.solid);
    });
  });

  group('AerosIconTile', () {
    testWidgets('tinted: the hue tint behind a glyph in the hue', (tester) async {
      await tester.pumpWidget(_app(const AerosIconTile(icon: Icons.flag_outlined, accent: AerosAccent.orange)));
      final hue = AerosAccentColors.light.orange;
      expect(_decoration(tester, find.byType(AerosIconTile)).color, hue.bg);
      expect(tester.widget<Icon>(find.byType(Icon)).color, hue.solid);
    });

    testWidgets('solid: the hue as the fill under an inverse glyph', (tester) async {
      await tester.pumpWidget(_app(
        const AerosIconTile(icon: Icons.flag_outlined, accent: AerosAccent.orange, variant: AerosIconTileVariant.solid),
        dark: true,
      ));
      expect(_decoration(tester, find.byType(AerosIconTile)).color, AerosAccentColors.dark.orange.solid);
      expect(tester.widget<Icon>(find.byType(Icon)).color, AerosAliasColors.dark.fgInverse);
    });

    testWidgets('without an accent it is neutral, and each size has its box', (tester) async {
      await tester.pumpWidget(_app(const AerosIconTile(icon: Icons.flag_outlined, size: AerosIconTileSize.lg)));
      expect(_decoration(tester, find.byType(AerosIconTile)).color, AerosAliasColors.light.bgSubtle);
      expect(tester.getSize(find.byType(AerosIconTile)), const Size.square(AerosSizeTokens.avatarLg));
    });

    testWidgets('is hidden from screen readers unless labelled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_app(const AerosIconTile(icon: Icons.flag_outlined, accent: AerosAccent.rose)));
      expect(find.bySemanticsLabel('Goals'), findsNothing);
      await tester.pumpWidget(
        _app(const AerosIconTile(icon: Icons.flag_outlined, accent: AerosAccent.rose, semanticLabel: 'Goals')),
      );
      expect(find.bySemanticsLabel('Goals'), findsOneWidget);
      handle.dispose();
    });
  });

  group('widgets that take an accent', () {
    testWidgets('AerosTag and AerosBadge take the chip roles of the hue', (tester) async {
      await tester.pumpWidget(_app(const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AerosTag(label: 'Launch', accent: AerosAccent.teal),
          AerosBadge(label: 'Health', accent: AerosAccent.rose),
        ],
      )));
      final teal = AerosAccentColors.light.teal;
      final rose = AerosAccentColors.light.rose;
      final tag = _decoration(tester, find.byType(AerosTag));
      expect(tag.color, teal.bg);
      expect((tag.border! as Border).top.color, teal.border);
      expect(tester.widget<Text>(find.text('Launch')).style!.color, teal.text);
      expect(_decoration(tester, find.byType(AerosBadge)).color, rose.bg);
      expect(tester.widget<Text>(find.text('Health')).style!.color, rose.text);
    });

    testWidgets('a tone still applies when no accent is given', (tester) async {
      await tester.pumpWidget(_app(const AerosBadge(label: 'Paid', tone: AerosBadgeTone.success)));
      expect(_decoration(tester, find.byType(AerosBadge)).color, AerosSemanticColors.light.successBg);
    });

    testWidgets('AerosProgress fills with the hue solid', (tester) async {
      await tester.pumpWidget(_app(const SizedBox(width: 200, child: AerosProgress(value: 0.4, accent: AerosAccent.violet))));
      final bar = tester.widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator));
      expect(bar.valueColor!.value, AerosAccentColors.light.violet.solid);
    });

    testWidgets('AerosCard washes in the hue; an explicit colour wins', (tester) async {
      await tester.pumpWidget(_app(const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AerosCard(accent: AerosAccent.gold, child: Text('a')),
          AerosCard(accent: AerosAccent.gold, color: Color(0xFF123456), child: Text('b')),
        ],
      )));
      final surfaces = tester.widgetList<AerosSurface>(find.byType(AerosSurface)).toList();
      expect(surfaces[0].color, AerosAccentColors.light.gold.subtle);
      expect(surfaces[0].borderColor, AerosAccentColors.light.gold.border);
      expect(surfaces[1].color, const Color(0xFF123456));
      expect(surfaces[1].borderColor, AerosAliasColors.light.borderDefault);
    });

    testWidgets('AerosEmptyState tints its icon box in the hue', (tester) async {
      await tester.pumpWidget(_app(const AerosEmptyState(icon: Icons.flag_outlined, title: 'No goals', accent: AerosAccent.orange)));
      final hue = AerosAccentColors.light.orange;
      expect(_decoration(tester, find.byType(AerosEmptyState)).color, hue.bg);
      expect(tester.widget<Icon>(find.byType(Icon)).color, hue.solid);
    });

    testWidgets('AerosDot is the hue solid, or a given colour', (tester) async {
      await tester.pumpWidget(_app(const Row(
        mainAxisSize: MainAxisSize.min,
        children: [AerosDot(accent: AerosAccent.moss), AerosDot(color: Color(0xFF00FF00))],
      )));
      final dots = tester.widgetList<Container>(find.byType(Container)).map((c) => (c.decoration! as BoxDecoration).color).toList();
      expect(dots, [AerosAccentColors.light.moss.solid, const Color(0xFF00FF00)]);
    });
  });
}
