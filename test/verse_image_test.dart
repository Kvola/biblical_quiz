import 'dart:ui' as ui;

import 'package:biblical_quiz/bible/bible.dart';
import 'package:biblical_quiz/core/verse_ref.dart';
import 'package:biblical_quiz/domain/verse_tone.dart';
import 'package:biblical_quiz/l10n/gen/app_localizations.dart';
import 'package:biblical_quiz/ui/share/verse_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'content_test.dart' show loadBible;

void main() {
  test('texte de l’image : passage entier, ou coupé proprement au-delà de la limite', () {
    final lsg = loadBible(Translation.lsg);
    final (short, cutShort) = verseImageText(lsg.passage(VerseRef.parse('43:3:16')));
    expect(cutShort, isFalse);
    expect(short, startsWith('Car Dieu a tant aimé le monde'));
    final (long, cutLong) = verseImageText(lsg.passage(VerseRef.parse('45:8:1-39')));
    expect(cutLong, isTrue);
    expect(long.length, lessThanOrEqualTo(482));
    expect(long, endsWith(' …'));
    expect(long, isNot(contains(', …')));
  });

  test('taille du texte : grande pour un verset court, réduite pour un long', () {
    expect(verseImageFontSize(80), greaterThan(verseImageFontSize(250)));
    expect(verseImageFontSize(250), greaterThan(verseImageFontSize(470)));
  });

  testWidgets('la carte se rend en PNG 1080 × 1350', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(
          child: FittedBox(
            child: RepaintBoundary(
              key: key,
              child: const VerseCard(text: 'O Dieu! crée en moi un coeur pur', reference: 'Psaumes 51:10 · LSG', title: 'Un cœur nouveau'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('UN CŒUR NOUVEAU'), findsOneWidget);
    expect(find.text('«\u00A0O Dieu! crée en moi un coeur pur\u00A0»'), findsOneWidget);
    final png = (await tester.runAsync(() => captureVerseCard(key)))!;
    expect(png.sublist(1, 4), 'PNG'.codeUnits);
    final codec = (await tester.runAsync(() => ui.instantiateImageCodec(png)))!;
    final frame = (await tester.runAsync(codec.getNextFrame))!;
    expect((frame.image.width, frame.image.height), (1080, 1350));
  });

  testWidgets('thème crème : fond crème, texte bleu nuit, rendue elle aussi', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('fr'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Center(
          child: FittedBox(
            child: RepaintBoundary(
              key: key,
              child: const VerseCard(text: 'Jésus pleura.', reference: 'Jean 11:35 · LSG', theme: VerseImageTheme.cream),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final verse = tester.widget<Text>(find.text('«\u00A0Jésus pleura.\u00A0»'));
    expect(verse.style?.color, const Color(0xFF1E3A5F));
    final png = (await tester.runAsync(() => captureVerseCard(key)))!;
    expect(png.sublist(1, 4), 'PNG'.codeUnits);
  });

  group('thèmes de couleurs', () {
    double contrast(Color a, Color b) {
      final (la, lb) = (a.computeLuminance(), b.computeLuminance());
      return (la > lb ? la + 0.05 : lb + 0.05) / (la > lb ? lb + 0.05 : la + 0.05);
    }

    test('identifiants uniques, défaut bleu nuit, inconnu → défaut', () {
      final ids = VerseImageTheme.all.map((t) => t.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids.length, greaterThanOrEqualTo(6));
      expect(VerseImageTheme.fallback, VerseImageTheme.navy);
      expect(VerseImageTheme.all.first, VerseImageTheme.fallback);
      for (final t in VerseImageTheme.all) {
        expect(VerseImageTheme.byId(t.id), same(t));
      }
      expect(VerseImageTheme.byId(null), VerseImageTheme.navy);
      expect(VerseImageTheme.byId('theme-futur'), VerseImageTheme.navy);
      // Identifiants enregistrés chez les utilisateurs : ne jamais les renommer.
      expect(ids, containsAll(['navy', 'cream', 'honey', 'dawn', 'sunset', 'terracotta', 'burgundy', 'cacao']));
    });

    test('chaque thème reste lisible (contraste ≥ 4,5:1 sur tout le dégradé)', () {
      for (final t in VerseImageTheme.all) {
        expect(t.background, hasLength(greaterThanOrEqualTo(2)), reason: t.id);
        for (final bg in t.background) {
          expect(contrast(t.ink, bg), greaterThanOrEqualTo(4.5), reason: '${t.id} : verset');
          expect(contrast(t.accent, bg), greaterThanOrEqualTo(4.5), reason: '${t.id} : référence');
          final footer = Color.alphaBlend(t.footer, bg);
          expect(contrast(footer, bg), greaterThanOrEqualTo(4.5), reason: '${t.id} : nom de l’application');
        }
      }
    });

    test('chaque thème a un nom en français et en anglais', () async {
      for (final locale in const [Locale('fr'), Locale('en')]) {
        final l = await AppLocalizations.delegate.load(locale);
        final names = VerseImageTheme.all.map((t) => t.label(l)).toList();
        expect(names.toSet().length, names.length, reason: '$locale');
        expect(names.every((n) => n.trim().isNotEmpty), isTrue);
      }
      final fr = await AppLocalizations.delegate.load(const Locale('fr'));
      expect(VerseImageTheme.navy.label(fr), 'Bleu nuit');
      expect(VerseImageTheme.sunset.label(fr), 'Coucher de soleil');
    });

    testWidgets('chaque thème se rend en PNG 1080 × 1350 avec ses couleurs', (tester) async {
      for (final t in VerseImageTheme.all) {
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('fr'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Center(
              child: FittedBox(
                child: RepaintBoundary(
                  key: key,
                  child: VerseCard(text: 'Jésus pleura.', reference: 'Jean 11:35 · LSG', theme: t),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(find.text('«\u00A0Jésus pleura.\u00A0»')).style?.color, t.ink, reason: t.id);
        expect(tester.widget<Text>(find.text('Jean 11:35 · LSG')).style?.color, t.accent, reason: t.id);
        final png = (await tester.runAsync(() => captureVerseCard(key)))!;
        final codec = (await tester.runAsync(() => ui.instantiateImageCodec(png)))!;
        final frame = (await tester.runAsync(codec.getNextFrame))!;
        expect((frame.image.width, frame.image.height), (1080, 1350), reason: t.id);
        frame.image.dispose();
      }
    });

    testWidgets('pastilles : nom du thème choisi, coche, toucher → choix', (tester) async {
      VerseImageTheme? chosen;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: VerseThemePicker(selected: VerseImageTheme.honey, onSelected: (t) => chosen = t),
          ),
        ),
      );
      expect(find.text('Couleurs de l’image · Miel'), findsOneWidget);
      expect(find.byIcon(Icons.check), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(const ValueKey('image-theme-honey')), matching: find.byIcon(Icons.check)),
        findsOneWidget,
      );
      for (final t in VerseImageTheme.all) {
        expect(find.byKey(ValueKey('image-theme-${t.id}')), findsOneWidget);
        expect(tester.getSize(find.byKey(ValueKey('image-theme-${t.id}'))).width, greaterThanOrEqualTo(48));
      }
      await tester.tap(find.byKey(const ValueKey('image-theme-burgundy')));
      expect(chosen, VerseImageTheme.burgundy);
      expect(find.bySemanticsLabel('Bordeaux'), findsOneWidget);
    });
  });

  group('formats et écritures', () {
    test('largeur 1080 pour tous, hauteur selon le format ; identifiants stables', () {
      expect(VerseImageFormat.values.map((f) => f.pixels), [(1080, 1350), (1080, 1080), (1080, 1920)]);
      expect(VerseImageFormat.byId(null), VerseImageFormat.portrait);
      expect(VerseImageFormat.byId('futur'), VerseImageFormat.portrait);
      expect(VerseImageFormat.byId('story'), VerseImageFormat.story);
      expect(VerseImageFont.byId(null), VerseImageFont.classic);
      expect(VerseImageFont.byId('script'), VerseImageFont.script);
      expect([...VerseImageFormat.values.map((f) => f.id), ...VerseImageFont.values.map((f) => f.id)],
          ['portrait', 'square', 'story', 'classic', 'modern', 'script', 'calligraphy']);
      expect(VerseImageFont.byId('calligraphy').family, 'GreatVibes');
    });

    test('taille ajustée : le texte tient toujours, la plus grande possible', () {
      TextStyle style(double size) => TextStyle(fontSize: size, height: 1.4);
      const box = Size(300, 200);
      final long = List.filled(30, 'parole').join(' ');
      final size = fitVerseFontSize(long, style, box, max: 30);
      expect(size, lessThan(30));
      bool fits(double s) {
        final p = TextPainter(text: TextSpan(text: long, style: style(s)), textDirection: TextDirection.ltr)
          ..layout(maxWidth: box.width);
        final ok = p.height <= box.height;
        p.dispose();
        return ok;
      }
      expect(fits(size), isTrue);
      expect(fits(size + 0.5), isFalse, reason: 'pas plus petit que nécessaire');
      expect(fitVerseFontSize('Jésus pleura.', style, box, max: 30), 30);
    });

    testWidgets('chaque format × écriture se rend aux bonnes dimensions, sans débordement', (tester) async {
      final lsg = loadBible(Translation.lsg);
      for (final format in VerseImageFormat.values) {
        // Le plus long passage gardé pour ce format (Romains 8, coupé).
        final (text, _) = verseImageText(lsg.passage(VerseRef.parse('45:8:1-39')), maxChars: format.maxChars);
        for (final font in VerseImageFont.values) {
          final key = GlobalKey();
          await tester.pumpWidget(
            MaterialApp(
              locale: const Locale('fr'),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: MediaQuery(
                // Grand texte d'accessibilité : l'image n'en dépend pas.
                data: const MediaQueryData(textScaler: TextScaler.linear(2)),
                child: Center(
                  child: FittedBox(
                    child: RepaintBoundary(
                      key: key,
                      child: VerseCard(
                        text: text,
                        reference: 'Romains 8:1-39 · LSG',
                        title: 'Plus que vainqueurs',
                        format: format,
                        font: font,
                        theme: VerseImageTheme.honey,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '${format.id} × ${font.id}');
          final verse = find.textContaining('Il n’y a donc maintenant aucune condamnation'.substring(0, 10));
          final textBox = tester.getRect(verse.evaluate().isEmpty ? find.byType(Text).at(1) : verse);
          final cardBox = tester.getRect(find.byType(VerseCard));
          expect(textBox.bottom, lessThanOrEqualTo(cardBox.bottom), reason: '${format.id} × ${font.id}');
          final png = (await tester.runAsync(() => captureVerseCard(key)))!;
          final codec = (await tester.runAsync(() => ui.instantiateImageCodec(png)))!;
          final frame = (await tester.runAsync(codec.getNextFrame))!;
          expect((frame.image.width, frame.image.height), format.pixels, reason: '${format.id} × ${font.id}');
          frame.image.dispose();
        }
      }
    });
  });

  test('chaque ton a un thème et un nom', () async {
    final fr = await AppLocalizations.delegate.load(const Locale('fr'));
    for (final t in VerseTone.values) {
      expect(VerseImageTheme.all, contains(VerseImageTheme.forTone(t)));
      expect(verseToneLabel(t, fr).trim(), isNotEmpty);
    }
    expect(VerseImageTheme.forTone(VerseTone.love), VerseImageTheme.dawn);
    expect(VerseImageTheme.forTone(VerseTone.warning), VerseImageTheme.burgundy);
  });
}
