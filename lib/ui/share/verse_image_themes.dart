import 'package:flutter/material.dart';

import '../../domain/verse_tone.dart';
import '../../l10n/gen/app_localizations.dart';

/// Couleurs d'une image de verset à partager.
///
/// Chaque thème garde un contraste d'au moins 4,5:1 (WCAG AA, texte courant)
/// entre le texte, la référence, le nom de l'application et les deux extrémités
/// du dégradé : vérifié par `test/verse_image_test.dart`.
@immutable
class VerseImageTheme {
  const VerseImageTheme._({
    required this.id,
    required this.background,
    required this.ink,
    required this.accent,
    required this.rule,
  });

  /// Identifiant enregistré dans les réglages : ne jamais le renommer.
  final String id;

  /// Dégradé du fond, du coin haut gauche au coin bas droit.
  final List<Color> background;

  /// Texte du verset.
  final Color ink;

  /// Titre et référence.
  final Color accent;

  /// Trait décoratif au-dessus du verset.
  final Color rule;

  /// Opacité du nom de l'application en bas de l'image.
  static const footerAlpha = 0.8;

  /// Le nom de l'application, tel qu'il est dessiné (encre adoucie).
  Color get footer => ink.withValues(alpha: footerAlpha);

  static const navy = VerseImageTheme._(
    id: 'navy',
    background: [Color(0xFF1E3A5F), Color(0xFF142A47)],
    ink: Color(0xFFFBF6EC),
    accent: Color(0xFFD4A72C),
    rule: Color(0xFFD4A72C),
  );

  static const cream = VerseImageTheme._(
    id: 'cream',
    background: [Color(0xFFFBF6EC), Color(0xFFF1E6CF)],
    ink: Color(0xFF1E3A5F),
    accent: Color(0xFF755A0C),
    rule: Color(0xFFD4A72C),
  );

  static const honey = VerseImageTheme._(
    id: 'honey',
    background: [Color(0xFFFEF3C7), Color(0xFFFCD34D)],
    ink: Color(0xFF451A03),
    accent: Color(0xFF92400E),
    rule: Color(0xFFB45309),
  );

  static const dawn = VerseImageTheme._(
    id: 'dawn',
    background: [Color(0xFFFFE8E0), Color(0xFFFED7AA)],
    ink: Color(0xFF4A1D1F),
    accent: Color(0xFF9F1239),
    rule: Color(0xFFE11D48),
  );

  static const sunset = VerseImageTheme._(
    id: 'sunset',
    background: [Color(0xFFA8360C), Color(0xFF8E1135)],
    ink: Color(0xFFFFF7ED),
    accent: Color(0xFFFEF3C7),
    rule: Color(0xFFFCD34D),
  );

  static const terracotta = VerseImageTheme._(
    id: 'terracotta',
    background: [Color(0xFF8A3112), Color(0xFF6B2A10)],
    ink: Color(0xFFFFF7ED),
    accent: Color(0xFFFED7AA),
    rule: Color(0xFFFDBA74),
  );

  static const burgundy = VerseImageTheme._(
    id: 'burgundy',
    background: [Color(0xFF7F1D1D), Color(0xFF4C0519)],
    ink: Color(0xFFFFF1E6),
    accent: Color(0xFFE9B949),
    rule: Color(0xFFE9B949),
  );

  static const cacao = VerseImageTheme._(
    id: 'cacao',
    background: [Color(0xFF5C3A21), Color(0xFF3B2314)],
    ink: Color(0xFFFBF1E3),
    accent: Color(0xFFE0B872),
    rule: Color(0xFFE0B872),
  );

  /// Ordre d'affichage : thème par défaut, clairs, puis foncés chaleureux.
  static const all = [
    navy,
    cream,
    honey,
    dawn,
    sunset,
    terracotta,
    burgundy,
    cacao,
  ];

  /// Thème par défaut (celui des versions précédentes).
  static const fallback = navy;

  /// Thème enregistré, ou [fallback] si l'identifiant est absent ou inconnu
  /// (réglage venu d'une version plus récente, valeur abîmée).
  static VerseImageTheme byId(String? id) =>
      all.firstWhere((t) => t.id == id, orElse: () => fallback);

  /// Thème suggéré pour un ton : clair et doux pour la paix ou l'amour,
  /// vif pour la joie, profond pour l'avertissement ou l'épreuve.
  static VerseImageTheme forTone(VerseTone tone) => switch (tone) {
    VerseTone.peace => cream,
    VerseTone.love => dawn,
    VerseTone.hope => honey,
    VerseTone.joy => sunset,
    VerseTone.zeal => sunset,
    VerseTone.majesty => navy,
    VerseTone.strength => terracotta,
    VerseTone.warning => burgundy,
    VerseTone.lament => cacao,
    VerseTone.wisdom => cacao,
  };

  String label(AppLocalizations l) => switch (id) {
    'cream' => l.imageThemeCream,
    'honey' => l.imageThemeHoney,
    'dawn' => l.imageThemeDawn,
    'sunset' => l.imageThemeSunset,
    'terracotta' => l.imageThemeTerracotta,
    'burgundy' => l.imageThemeBurgundy,
    'cacao' => l.imageThemeCacao,
    _ => l.imageThemeNavy,
  };
}

String verseToneLabel(VerseTone tone, AppLocalizations l) => switch (tone) {
  VerseTone.peace => l.tonePeace,
  VerseTone.love => l.toneLove,
  VerseTone.hope => l.toneHope,
  VerseTone.joy => l.toneJoy,
  VerseTone.majesty => l.toneMajesty,
  VerseTone.strength => l.toneStrength,
  VerseTone.warning => l.toneWarning,
  VerseTone.wisdom => l.toneWisdom,
  VerseTone.lament => l.toneLament,
  VerseTone.zeal => l.toneZeal,
};
