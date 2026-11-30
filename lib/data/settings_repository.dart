import 'dart:convert';

import 'database.dart';

class AppSettings {
  const AppSettings({
    this.localeCode,
    this.textScale = 1.0,
    this.parallel = false,
    this.lastPathId,
    this.readerBook = 43,
    this.readerChapter = 1,
    this.onboarded = false,
    this.themeMode = 'system',
    this.recentSearches = const [],
    this.keepScreenOn = true,
    this.notesLastBackup,
    this.notesReminderDismissed,
    this.verseImageTheme,
    this.verseImageFormat,
    this.verseImageFont,
    this.verseImageFollowTone = false,
    this.aiQuestions = false,
    this.aiToneAuto = true,
  });

  /// Questions de compréhension rédigées par IA : l'application interroge alors
  /// le serveur (chapitres choisis + identifiant anonyme). Désactivé par défaut.
  final bool aiQuestions;

  /// Avec [aiQuestions] : l'avis de l'IA sur le ton d'un passage est demandé
  /// tout seul à l'ouverture de l'image à partager. Activé par défaut.
  final bool aiToneAuto;

  /// Couleurs de l'image à partager (identifiant d'un `VerseImageTheme`) ;
  /// null : couleurs par défaut. Un identifiant inconnu (version future) est
  /// ignoré à l'affichage.
  final String? verseImageTheme;

  /// Format de l'image à partager (`VerseImageFormat`) ; null : portrait 4:5.
  final String? verseImageFormat;

  /// Écriture du verset sur l'image (`VerseImageFont`) ; null : classique.
  final String? verseImageFont;

  /// Toujours suivre la suggestion : chaque passage s'ouvre dans les couleurs
  /// suggérées pour son ton ; [verseImageTheme] sert quand il n'y en a pas.
  final bool verseImageFollowTone;

  /// Ancien réglage (jusqu'à 1.13) : `verseImageLight` = « 1 » → crème.
  static String? _imageTheme(Map<String, String> m) {
    final id = m['verseImageTheme']?.trim();
    if (id != null && id.isNotEmpty) return id;
    return m['verseImageLight'] == '1' ? 'cream' : null;
  }

  /// Garder l'écran allumé tant qu'une note de prédication est ouverte.
  final bool keepScreenOn;

  /// Dernière sauvegarde des notes (millisecondes), null = jamais.
  final int? notesLastBackup;

  /// Dernier « Plus tard » sur le rappel de sauvegarde (millisecondes).
  final int? notesReminderDismissed;

  /// null : langue du téléphone.
  final String? localeCode;

  /// Taille du texte biblique (0.85 à 1.6).
  final double textScale;

  /// Afficher aussi l'autre traduction sous chaque verset.
  final bool parallel;
  final String? lastPathId;
  final int readerBook;
  final int readerChapter;
  final bool onboarded;

  /// « system » (celui du téléphone), « light » ou « dark ».
  final String themeMode;

  /// Recherches récentes, la plus récente d'abord (au plus [maxRecentSearches]).
  final List<String> recentSearches;

  static const maxRecentSearches = 10;

  static const minScale = 0.85, maxScale = 1.6;

  /// Une valeur illisible (version future, fichier abîmé) donne une liste vide plutôt qu'une erreur.
  static List<String> _decodeList(String? raw) {
    if (raw == null) return const [];
    try {
      final v = jsonDecode(raw);
      return v is List ? v.whereType<String>().take(maxRecentSearches).toList() : const [];
    } on FormatException {
      return const [];
    }
  }

  static AppSettings fromMap(Map<String, String> m) {
    final scale = double.tryParse(m['textScale'] ?? '') ?? 1.0;
    final book = int.tryParse(m['readerBook'] ?? '') ?? 43;
    final chapter = int.tryParse(m['readerChapter'] ?? '') ?? 1;
    return AppSettings(
      localeCode: switch (m['locale']) {
        'fr' => 'fr',
        'en' => 'en',
        _ => null,
      },
      textScale: scale.clamp(minScale, maxScale),
      parallel: m['parallel'] == '1',
      lastPathId: m['lastPathId'],
      readerBook: book >= 1 && book <= 66 ? book : 43,
      readerChapter: chapter >= 1 ? chapter : 1,
      onboarded: m['onboarded'] == '1',
      recentSearches: _decodeList(m['recentSearches']),
      keepScreenOn: m['keepScreenOn'] != '0',
      notesLastBackup: int.tryParse(m['notesLastBackup'] ?? ''),
      notesReminderDismissed: int.tryParse(m['notesReminderDismissed'] ?? ''),
      verseImageTheme: _imageTheme(m),
      verseImageFormat: m['verseImageFormat'],
      verseImageFont: m['verseImageFont'],
      verseImageFollowTone: m['verseImageFollowTone'] == '1',
      aiQuestions: m['aiQuestions'] == '1',
      aiToneAuto: m['aiToneAuto'] != '0',
      themeMode: switch (m['theme']) {
        'light' => 'light',
        'dark' => 'dark',
        _ => 'system',
      },
    );
  }
}

class SettingsRepository {
  SettingsRepository(this.db);

  final AppDatabase db;

  Stream<AppSettings> watch() =>
      db.select(db.settingsEntries).watch().map((rows) => AppSettings.fromMap({for (final r in rows) r.key: r.value}));

  Future<void> _set(String key, String? value) async {
    if (value == null) {
      await (db.delete(db.settingsEntries)..where((t) => t.key.equals(key))).go();
    } else {
      await db.into(db.settingsEntries).insertOnConflictUpdate(SettingsEntriesCompanion.insert(key: key, value: value));
    }
  }

  Future<void> setLocale(String? code) => _set('locale', code);
  Future<void> setTextScale(double v) =>
      _set('textScale', v.clamp(AppSettings.minScale, AppSettings.maxScale).toStringAsFixed(2));
  Future<void> setParallel(bool v) => _set('parallel', v ? '1' : '0');
  Future<void> setLastPath(String id) => _set('lastPathId', id);
  Future<void> setOnboarded() => _set('onboarded', '1');
  Future<void> setThemeMode(String mode) => _set('theme', mode == 'system' ? null : mode);
  /// [id] null : couleurs par défaut. Efface aussi l'ancien réglage clair/sombre.
  Future<void> setVerseImageTheme(String? id) => db.transaction(() async {
    await _set('verseImageTheme', id == null || id.trim().isEmpty ? null : id.trim());
    await _set('verseImageLight', null);
  });
  /// [id] null : valeur par défaut (la clé est effacée).
  Future<void> setVerseImageFormat(String? id) => _set('verseImageFormat', id);
  Future<void> setVerseImageFont(String? id) => _set('verseImageFont', id);
  Future<void> setVerseImageFollowTone(bool v) => _set('verseImageFollowTone', v ? '1' : null);
  Future<void> setAiQuestions(bool v) => _set('aiQuestions', v ? '1' : null);
  Future<void> setAiToneAuto(bool v) => _set('aiToneAuto', v ? null : '0');
  Future<void> setKeepScreenOn(bool v) => _set('keepScreenOn', v ? null : '0');
  Future<void> setNotesLastBackup(DateTime when) => _set('notesLastBackup', '${when.millisecondsSinceEpoch}');
  Future<void> setNotesReminderDismissed(DateTime when) => _set('notesReminderDismissed', '${when.millisecondsSinceEpoch}');

  /// Place [query] en tête des recherches récentes (sans doublon, casse ignorée).
  Future<void> addRecentSearch(String query) => db.transaction(() async {
    final q = query.trim();
    if (q.isEmpty) return;
    final current = AppSettings.fromMap(await raw()).recentSearches;
    final next = [
      q,
      ...current.where((x) => x.toLowerCase() != q.toLowerCase()),
    ].take(AppSettings.maxRecentSearches).toList();
    await _set('recentSearches', jsonEncode(next));
  });

  Future<void> removeRecentSearch(String query) async {
    final current = AppSettings.fromMap(await raw()).recentSearches;
    await _set('recentSearches', jsonEncode([...current.where((x) => x != query)]));
  }

  Future<void> clearRecentSearches() => _set('recentSearches', null);

  Future<void> setReaderPosition(int book, int chapter) => db.transaction(() async {
    await _set('readerBook', '$book');
    await _set('readerChapter', '$chapter');
  });

  /// Pour les tests.
  Future<Map<String, String>> raw() async => {
    for (final r in await db.select(db.settingsEntries).get()) r.key: r.value,
  };
}
