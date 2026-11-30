import 'package:flutter/material.dart';

import '../../l10n/gen/app_localizations.dart';

/// Format de l'image à partager. Largeur logique fixe (360) : l'image fait
/// toujours 1080 pixels de large, seule la hauteur change.
enum VerseImageFormat {
  /// 4:5 (1080 × 1350) : fil d'actualité, WhatsApp. Le format historique.
  portrait(
    height: 450,
    maxChars: 480,
    padding: EdgeInsets.fromLTRB(30, 30, 30, 22),
    sizeFactor: 1,
  ),

  /// 1:1 (1080 × 1080) : publications carrées.
  square(
    height: 360,
    maxChars: 380,
    padding: EdgeInsets.fromLTRB(28, 26, 28, 20),
    sizeFactor: 0.95,
  ),

  /// 9:16 (1080 × 1920) : statuts WhatsApp, stories. Marges hautes et basses
  /// larges : les applications y superposent nom, barre de progression et réponse.
  story(
    height: 640,
    maxChars: 700,
    padding: EdgeInsets.fromLTRB(34, 96, 34, 104),
    sizeFactor: 1.2,
  );

  const VerseImageFormat({
    required this.height,
    required this.maxChars,
    required this.padding,
    required this.sizeFactor,
  });

  static const width = 360.0;

  /// Rapport pixels / points logiques : 1080 pixels de large.
  static const pixelRatio = 1080 / width;

  final double height;

  /// Texte gardé avant de couper proprement (« … »).
  final int maxChars;
  final EdgeInsets padding;

  /// Agrandit (ou réduit) la taille de départ du texte.
  final double sizeFactor;

  double get aspectRatio => width / height;

  /// Pixels de l'image finale.
  (int, int) get pixels =>
      ((width * pixelRatio).round(), (height * pixelRatio).round());

  /// Identifiant des réglages : le nom de la valeur (ne jamais renommer).
  String get id => name;

  static VerseImageFormat byId(String? id) =>
      values.firstWhere((f) => f.name == id, orElse: () => portrait);

  String label(AppLocalizations l) => switch (this) {
    portrait => l.imageFormatPortrait,
    square => l.imageFormatSquare,
    story => l.imageFormatStory,
  };

  IconData get icon => switch (this) {
    portrait => Icons.crop_portrait,
    square => Icons.crop_square,
    story => Icons.smartphone_outlined,
  };
}

/// Style du texte du verset.
enum VerseImageFont {
  /// Avec empattements, comme une Bible imprimée (le style historique).
  classic(
    family: 'serif',
    weight: FontWeight.w400,
    height: 1.42,
    sizeFactor: 1,
  ),

  /// Sans empattements, plus graphique.
  modern(family: null, weight: FontWeight.w500, height: 1.36, sizeFactor: 0.96),

  /// Écriture manuscrite (police Caveat, embarquée).
  script(
    family: 'Caveat',
    weight: FontWeight.w500,
    height: 1.18,
    sizeFactor: 1.32,
  ),

  /// Calligraphie à la plume (police Great Vibes, embarquée) : élégante, pour
  /// les versets courts surtout (le texte est réduit s'il le faut).
  calligraphy(
    family: 'GreatVibes',
    weight: FontWeight.w400,
    height: 1.22,
    sizeFactor: 1.38,
  );

  const VerseImageFont({
    required this.family,
    required this.weight,
    required this.height,
    required this.sizeFactor,
  });

  /// null : police de l'application.
  final String? family;
  final FontWeight weight;
  final double height;

  /// La police manuscrite dessine plus petit à taille égale.
  final double sizeFactor;

  String get id => name;

  static VerseImageFont byId(String? id) =>
      values.firstWhere((f) => f.name == id, orElse: () => classic);

  String label(AppLocalizations l) => switch (this) {
    classic => l.imageFontClassic,
    modern => l.imageFontModern,
    script => l.imageFontScript,
    calligraphy => l.imageFontCalligraphy,
  };

  /// Taille du nom de l'écriture sur son bouton (les polices embarquées
  /// dessinent plus petit).
  double? get labelSize => switch (this) {
    script => 18,
    calligraphy => 20,
    _ => null,
  };

  TextStyle style({required Color color, required double size}) => TextStyle(
    color: color,
    fontFamily: family,
    fontWeight: weight,
    fontSize: size,
    height: height,
  );
}
