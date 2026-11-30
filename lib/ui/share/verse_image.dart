import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ai/verse_tone_ai.dart';
import '../../bible/bible.dart';
import '../../core/books.dart';
import '../../core/file_save.dart';
import '../../core/verse_ref.dart';
import '../../domain/verse_tone.dart';
import '../../online/api.dart';
import '../../providers.dart';
import '../common.dart';
import 'verse_image_options.dart';
import 'verse_image_themes.dart';

export 'verse_image_options.dart';
export 'verse_image_themes.dart';

/// Texte d'un passage pour l'image : versets à la suite, coupé proprement
/// (« … ») au-delà de [maxChars]. Renvoie aussi s'il a fallu couper.
@visibleForTesting
(String, bool) verseImageText(List<Verse> verses, {int maxChars = 480}) {
  final full = verses.map((v) => v.text.trim()).join(' ');
  if (full.length <= maxChars) return (full, false);
  var cut = full.substring(0, maxChars);
  final space = cut.lastIndexOf(' ');
  if (space > maxChars * 0.6) cut = cut.substring(0, space);
  return ('${cut.replaceAll(RegExp(r'[\s,;:.!?]+$'), '')} …', true);
}

/// Taille de départ du texte selon sa longueur : un verset court s'affiche en
/// grand. La carte la réduit ensuite si le texte ne tient pas ([fitVerseFontSize]).
@visibleForTesting
double verseImageFontSize(int length) => switch (length) {
  <= 110 => 27,
  <= 200 => 23,
  <= 300 => 20,
  <= 400 => 17.5,
  _ => 15.5,
};

/// Plus grande taille (entre [min] et [max]) pour laquelle [text] tient dans
/// [box] : le verset n'est jamais tronqué, quels que soient format et écriture.
@visibleForTesting
double fitVerseFontSize(
  String text,
  TextStyle Function(double size) styleFor,
  Size box, {
  required double max,
  double min = 10,
}) {
  bool fits(double size) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: styleFor(size)),
      textDirection: TextDirection.ltr,
      textScaler: TextScaler.noScaling,
    )..layout(maxWidth: box.width);
    final ok = painter.height <= box.height;
    painter.dispose();
    return ok;
  }

  if (max <= min || fits(max)) return max;
  var (lo, hi) = (min, max);
  for (var i = 0; i < 12; i++) {
    final mid = (lo + hi) / 2;
    if (fits(mid)) {
      lo = mid;
    } else {
      hi = mid;
    }
  }
  return lo;
}

/// Image PNG de la carte affichée sous [boundary] : 1080 pixels de large
/// (1080 × 1350, 1080 × 1080 ou 1080 × 1920 selon le format).
Future<Uint8List> captureVerseCard(GlobalKey boundary) async {
  final render =
      boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  final image = await render.toImage(pixelRatio: VerseImageFormat.pixelRatio);
  try {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) throw StateError('png');
    return data.buffer.asUint8List();
  } finally {
    image.dispose();
  }
}

/// Carte à partager : 360 points logiques de large, hauteur selon [format].
class VerseCard extends StatelessWidget {
  const VerseCard({
    super.key,
    required this.text,
    required this.reference,
    this.title,
    this.theme = VerseImageTheme.fallback,
    this.format = VerseImageFormat.portrait,
    this.font = VerseImageFont.classic,
  });

  static const width = VerseImageFormat.width;

  /// Couleurs de la carte.
  final VerseImageTheme theme;
  final VerseImageFormat format;

  /// Écriture du verset (le reste de la carte garde la police de l'application).
  final VerseImageFont font;

  final String text;

  /// « Psaumes 51:10 · LSG »
  final String reference;

  /// Titre de la note (facultatif), en haut de la carte.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final ink = theme.ink;
    final accent = theme.accent;
    // Espaces insécables : « et » ne restent jamais seuls en bout de ligne.
    final quoted = context.lang == 'fr' ? '« $text »' : '“$text”';
    final story = format == VerseImageFormat.story;
    // L'image est la même pour tous : la taille de texte choisie dans les
    // réglages d'accessibilité du téléphone ne la déforme pas.
    return MediaQuery.withNoTextScaling(
      child: SizedBox(
        width: width,
        height: format.height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: theme.background,
            ),
          ),
          child: Padding(
            padding: format.padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && title!.trim().isNotEmpty) ...[
                  Text(
                    title!.trim().toUpperCase(),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: accent,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: 10),
                ],
                Container(width: 44, height: 3, color: theme.rule),
                SizedBox(height: story ? 24 : 18),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final base = DefaultTextStyle.of(context).style;
                      TextStyle styleFor(double size) =>
                          base.merge(font.style(color: ink, size: size));
                      final size = fitVerseFontSize(
                        quoted,
                        styleFor,
                        box.biggest,
                        max:
                            verseImageFontSize(text.length) *
                            format.sizeFactor *
                            font.sizeFactor,
                      );
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          quoted,
                          overflow: TextOverflow.clip,
                          style: styleFor(size),
                        ),
                      );
                    },
                  ),
                ),
                SizedBox(height: story ? 20 : 14),
                Text(
                  reference,
                  style: TextStyle(
                    color: accent,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: story ? 22 : 16),
                Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: Image.asset(
                        'assets/branding/logo.png',
                        width: 22,
                        height: 22,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      context.l10n.appTitle,
                      style: TextStyle(
                        color: theme.footer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Aperçu de l'image, choix du passage (s'il y en a plusieurs), des couleurs,
/// du format et de l'écriture, partage.
class VerseImageScreen extends ConsumerStatefulWidget {
  const VerseImageScreen({super.key, required this.refs, this.title});

  final List<VerseRef> refs;
  final String? title;

  static Future<void> open(
    BuildContext context,
    List<VerseRef> refs, {
    String? title,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => VerseImageScreen(refs: refs, title: title),
    ),
  );

  @override
  ConsumerState<VerseImageScreen> createState() => _VerseImageScreenState();
}

class _VerseImageScreenState extends ConsumerState<VerseImageScreen> {
  final _boundary = GlobalKey();
  int _selected = 0;
  bool _busy = false;

  /// Passage dont la suggestion de l'IA est en cours de demande.
  String? _asking;

  /// Suggestions IA restantes aujourd'hui (connu après une première demande).
  int? _aiLeft;

  /// « Toujours suivre la suggestion » : couleurs choisies à la main pour un
  /// passage précis (elles l'emportent sur la suggestion, pour cet écran).
  final _manual = <String, VerseImageTheme>{};

  /// Passages déjà soumis automatiquement à l'IA (une seule fois chacun).
  final _autoAsked = <String>{};

  Future<void> _share(String filename) async {
    final l = context.l10n;
    setState(() => _busy = true);
    try {
      await saveBytesFile(
        filename,
        await captureVerseCard(_boundary),
        mimeType: 'image/png',
      );
    } catch (_) {
      if (mounted) context.toast(l.shareImageFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// [quiet] : demande automatique, sans message en cas d'échec (le bouton
  /// « Demander à l'IA » reste là pour réessayer).
  Future<void> _askAi(VerseRef verseRef, {bool quiet = false}) async {
    final l = context.l10n;
    setState(() => _asking = verseRef.code);
    try {
      final result = await ref.read(aiToneServiceProvider).ask(verseRef);
      if (!mounted) return;
      setState(
        () => _aiLeft = result.quota.enabled ? result.quota.remaining : null,
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      if (!quiet) {
        context.toast(switch (e.code) {
          _ when e.isNetwork => l.toneAiOffline,
          'AI_QUOTA' || 'AI_NETWORK_QUOTA' || 'AI_SERVER_QUOTA' => l.toneAiQuota,
          _ => l.toneAiUnavailable,
        });
      }
      if (e.code == 'AI_QUOTA') setState(() => _aiLeft = 0);
    } catch (_) {
      if (mounted && !quiet) context.toast(l.toneAiUnavailable);
    } finally {
      if (mounted) setState(() => _asking = null);
    }
  }

  /// Couleurs choisies à la main : retenues (elles servent aussi quand un
  /// passage n'a pas de suggestion) et, si l'on suit la suggestion, gardées
  /// pour ce passage.
  void _pickTheme(VerseImageTheme t, VerseRef verseRef, {required bool follow}) {
    if (follow) setState(() => _manual[verseRef.code] = t);
    ref
        .read(settingsRepoProvider)
        .setVerseImageTheme(t == VerseImageTheme.fallback ? null : t.id);
  }

  void _applySuggestion(VerseImageTheme t, VerseRef verseRef, {required bool follow}) {
    if (follow) {
      setState(() => _manual.remove(verseRef.code));
    } else {
      _pickTheme(t, verseRef, follow: false);
    }
  }

  void _setFollow(bool v) {
    setState(_manual.clear);
    ref.read(settingsRepoProvider).setVerseImageFollowTone(v);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lang = context.lang;
    final t = Translation.forLang(lang);
    final bible = ref.watch(bibleProvider(t)).value;
    final settings = ref.watch(settingsProvider).value;
    // Choix retenus d'une fois sur l'autre.
    final saved = VerseImageTheme.byId(settings?.verseImageTheme);
    final follow = settings?.verseImageFollowTone ?? false;
    final autoAi = (settings?.aiQuestions ?? false) && (settings?.aiToneAuto ?? true);
    final format = VerseImageFormat.byId(settings?.verseImageFormat);
    final font = VerseImageFont.byId(settings?.verseImageFont);
    final verseRef = widget.refs[_selected.clamp(0, widget.refs.length - 1)];
    final passage = bible?.passage(verseRef) ?? const <Verse>[];
    final (text, cut) = verseImageText(passage, maxChars: format.maxChars);
    final label = refLabel(verseRef, lang);
    final filename =
        'verset-${label.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-')}.png';
    final aiTone = ref.read(aiToneServiceProvider).known(verseRef);
    final tone = aiTone ?? guessVerseTone(passage.map((v) => v.text).join(' '));
    final suggested = tone == null ? null : VerseImageTheme.forTone(tone);
    final theme = _manual[verseRef.code] ?? (follow ? suggested ?? saved : saved);
    // Questions rédigées par IA activées : l'envoi de références au serveur est
    // déjà accepté, l'avis de l'IA est donc demandé sans attendre (une fois par
    // passage ; un passage déjà classé ne coûte rien).
    if (autoAi &&
        passage.isNotEmpty &&
        aiTone == null &&
        _asking == null &&
        _aiLeft != 0 &&
        _autoAsked.add(verseRef.code)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _askAi(verseRef, quiet: true);
      });
    }
    final (width, height) = format.pixels;
    return Scaffold(
      appBar: AppBar(title: Text(l.shareImageTitle)),
      bottomNavigationBar: bible == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  key: const ValueKey('share-image'),
                  icon: _busy
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.image_outlined),
                  label: Text(l.shareImageAction),
                  onPressed: _busy ? null : () => _share(filename),
                ),
              ),
            ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: bible == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (widget.refs.length > 1) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (i, r) in widget.refs.indexed)
                          ChoiceChip(
                            label: Text(refLabel(r, lang, abbreviated: true)),
                            selected: i == _selected,
                            onSelected: (_) => setState(() => _selected = i),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  LayoutBuilder(
                    builder: (context, box) {
                      // Une story reste visible en entier, sans faire défiler.
                      final maxHeight =
                          MediaQuery.sizeOf(context).height * 0.55;
                      final w = math.min(
                        math.min(box.maxWidth, 420.0),
                        maxHeight * format.aspectRatio,
                      );
                      return Center(
                        child: SizedBox(
                          width: w,
                          height: w / format.aspectRatio,
                          // Ombre autour de l'aperçu seulement (hors de l'image) : les
                          // cartes claires se détachent ainsi du fond de l'écran.
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.18),
                                  blurRadius: 12,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: FittedBox(
                              child: RepaintBoundary(
                                key: _boundary,
                                child: VerseCard(
                                  text: text,
                                  reference: '$label · ${t.shortName}',
                                  title: widget.title,
                                  theme: theme,
                                  format: format,
                                  font: font,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  if (cut) ...[
                    const SizedBox(height: 8),
                    Text(
                      l.shareImageLong,
                      style: Theme.of(context).textTheme.bodySmall,
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 16),
                  VerseThemePicker(
                    selected: theme,
                    suggested: suggested,
                    onSelected: (t) => _pickTheme(t, verseRef, follow: follow),
                  ),
                  const SizedBox(height: 8),
                  _ToneSuggestion(
                    tone: tone,
                    fromAi: aiTone != null,
                    current: theme,
                    asking: _asking == verseRef.code,
                    aiLeft: _aiLeft,
                    follow: follow,
                    autoAi: autoAi,
                    onFollow: _setFollow,
                    onApply: (t) => _applySuggestion(t, verseRef, follow: follow),
                    onAskAi: _asking != null ? null : () => _askAi(verseRef),
                  ),
                  const SizedBox(height: 16),
                  _OptionTitle(l.imageFormat),
                  Center(
                    child: SegmentedButton<VerseImageFormat>(
                      key: const ValueKey('image-format'),
                      showSelectedIcon: false,
                      segments: [
                        for (final f in VerseImageFormat.values)
                          ButtonSegment(
                            value: f,
                            icon: Icon(f.icon),
                            label: Text(f.label(l)),
                          ),
                      ],
                      selected: {format},
                      onSelectionChanged: (v) => ref
                          .read(settingsRepoProvider)
                          .setVerseImageFormat(
                            v.first == VerseImageFormat.portrait
                                ? null
                                : v.first.id,
                          ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l.imageFormatHint('$width', '$height'),
                    style: Theme.of(context).textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  _OptionTitle(l.imageFont),
                  // Quatre écritures : des puces qui passent à la ligne au besoin
                  // (un bouton segmenté déborderait sur un petit écran).
                  Wrap(
                    key: const ValueKey('image-font'),
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final f in VerseImageFont.values)
                        ChoiceChip(
                          key: ValueKey('image-font-${f.id}'),
                          showCheckmark: false,
                          // Chaque choix s'écrit dans sa propre écriture.
                          label: Text(
                            f.label(l),
                            style: TextStyle(
                              fontFamily: f.family,
                              fontSize: f.labelSize,
                            ),
                          ),
                          selected: f == font,
                          onSelected: (_) => ref
                              .read(settingsRepoProvider)
                              .setVerseImageFont(
                                f == VerseImageFont.classic ? null : f.id,
                              ),
                        ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _OptionTitle extends StatelessWidget {
  const _OptionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge,
      textAlign: TextAlign.center,
    ),
  );
}

/// Thème suggéré selon le ton du passage (hors ligne, ou par l'IA sur demande).
class _ToneSuggestion extends StatelessWidget {
  const _ToneSuggestion({
    required this.tone,
    required this.fromAi,
    required this.current,
    required this.asking,
    required this.aiLeft,
    required this.follow,
    required this.autoAi,
    required this.onFollow,
    required this.onApply,
    required this.onAskAi,
  });

  final VerseTone? tone;
  final bool fromAi;
  final VerseImageTheme current;
  final bool asking;
  final int? aiLeft;

  /// « Toujours suivre la suggestion » activé.
  final bool follow;

  /// L'IA est consultée automatiquement (questions rédigées par IA activées).
  final bool autoAi;
  final ValueChanged<bool> onFollow;
  final ValueChanged<VerseImageTheme> onApply;
  final VoidCallback? onAskAi;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final tone = this.tone;
    final suggested = tone == null ? null : VerseImageTheme.forTone(tone);
    final applied = suggested != null && suggested.id == current.id;
    return Card(
      key: const ValueKey('tone-suggestion'),
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(
                  fromAi ? Icons.auto_awesome : Icons.lightbulb_outline,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    tone == null
                        ? l.toneNone
                        : (fromAi ? l.toneSuggestionAi : l.toneSuggestion)(
                            verseToneLabel(tone, l),
                            suggested!.label(l),
                          ),
                    style: textTheme.bodyMedium,
                  ),
                ),
                if (suggested != null)
                  TextButton(
                    key: const ValueKey('tone-apply'),
                    onPressed: applied ? null : () => onApply(suggested),
                    child: Text(applied ? l.toneApplied : l.toneApply),
                  ),
              ],
            ),
            if (!fromAi) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  key: const ValueKey('tone-ask-ai'),
                  icon: asking
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.auto_awesome, size: 18),
                  label: Text(l.toneAskAi),
                  onPressed: asking || aiLeft == 0 ? null : onAskAi,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 4),
                child: Text(
                  autoAi ? l.toneAutoAi : l.toneAskAiPrivacy,
                  style: textTheme.bodySmall,
                ),
              ),
            ],
            if (aiLeft != null) ...[
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(left: 4, right: 4),
                child: Text(l.toneAiLeft(aiLeft!), style: textTheme.bodySmall),
              ),
            ],
            const Divider(height: 16),
            SwitchListTile(
              key: const ValueKey('tone-follow'),
              dense: true,
              contentPadding: const EdgeInsets.only(left: 4),
              title: Text(l.toneFollow, style: textTheme.bodyMedium),
              subtitle: follow ? Text(l.toneFollowHint) : null,
              value: follow,
              onChanged: onFollow,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pastilles de couleur pour choisir le thème de l'image, avec son nom.
class VerseThemePicker extends StatelessWidget {
  const VerseThemePicker({
    super.key,
    required this.selected,
    required this.onSelected,
    this.suggested,
  });

  final VerseImageTheme selected;
  final ValueChanged<VerseImageTheme> onSelected;

  /// Thème suggéré pour le passage : une petite étoile sur sa pastille.
  final VerseImageTheme? suggested;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Column(
      children: [
        Text(
          '${l.imageColors} · ${selected.label(l)}',
          style: Theme.of(context).textTheme.labelLarge,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Wrap(
          alignment: WrapAlignment.center,
          // Pastilles jointives (zones tactiles de 48) : 8 tiennent sur une
          // ligne dès 384 points de large ; au-delà, passage à la ligne.
          runSpacing: 4,
          children: [
            for (final t in VerseImageTheme.all)
              _Swatch(
                key: ValueKey('image-theme-${t.id}'),
                theme: t,
                label: t.label(l),
                selected: t.id == selected.id,
                suggested: t.id == suggested?.id,
                ring: scheme.primary,
                onTap: () => onSelected(t),
              ),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    super.key,
    required this.theme,
    required this.label,
    required this.selected,
    required this.ring,
    required this.onTap,
    this.suggested = false,
  });

  final VerseImageTheme theme;
  final String label;
  final bool selected;
  final bool suggested;
  final Color ring;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkResponse(
          onTap: onTap,
          radius: 26,
          // Zone tactile de 48 × 48 (recommandation Android).
          child: SizedBox.square(
            dimension: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                _circle(),
                if (suggested)
                  Positioned(
                    top: 1,
                    right: 1,
                    child: Container(
                      key: const ValueKey('swatch-suggested'),
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        color: ring,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        size: 11,
                        color: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _circle() => AnimatedContainer(
    duration: const Duration(milliseconds: 150),
    width: 40,
    height: 40,
    padding: const EdgeInsets.all(3),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(
        color: selected ? ring : Colors.black.withValues(alpha: 0.12),
        width: selected ? 2.5 : 1,
      ),
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: theme.background,
        ),
      ),
      child: Center(
        child: selected
            ? Icon(Icons.check, size: 18, color: theme.ink)
            : Container(width: 12, height: 3, color: theme.accent),
      ),
    ),
  );
}
