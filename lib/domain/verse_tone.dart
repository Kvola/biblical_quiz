/// Ton dominant d'un passage, pour suggérer les couleurs d'une image à partager.
///
/// Les identifiants sont aussi ceux du serveur (route `/ai/tone`) : ne jamais
/// les renommer.
enum VerseTone {
  peace,
  love,
  hope,
  joy,
  majesty,
  strength,
  warning,
  wisdom,
  lament,
  zeal;

  /// Ton envoyé par le serveur ; null si inconnu (serveur plus récent, réponse abîmée).
  static VerseTone? parse(Object? raw) {
    for (final t in values) {
      if (t.name == raw) return t;
    }
    return null;
  }
}

/// Suggestion hors ligne : repère les mots porteurs de chaque ton (Segond 1910
/// et King James 1769) et garde le ton le plus présent.
///
/// C'est une aide, pas une analyse : null quand aucun mot n'est repéré, et à
/// égalité le premier ton de [VerseTone.values] l'emporte (ordre stable).
VerseTone? guessVerseTone(String text) {
  final words = _words(text);
  if (words.isEmpty) return null;
  final scores = <VerseTone, int>{};
  for (final (i, w) in words.indexed) {
    for (final MapEntry(key: tone, value: stems) in _lexicon.entries) {
      for (final stem in stems) {
        final match = stem.contains(' ')
            ? _phraseAt(words, i, stem)
            : (stem.endsWith('=') ? w == stem.substring(0, stem.length - 1) : w.startsWith(stem));
        if (match) {
          scores[tone] = (scores[tone] ?? 0) + 1;
          break;
        }
      }
    }
  }
  VerseTone? best;
  var bestScore = 0;
  for (final t in VerseTone.values) {
    final s = scores[t] ?? 0;
    if (s > bestScore) (best, bestScore) = (t, s);
  }
  return best;
}

bool _phraseAt(List<String> words, int i, String phrase) {
  final parts = phrase.split(' ');
  if (i + parts.length > words.length) return false;
  for (var k = 0; k < parts.length; k++) {
    final p = parts[k];
    final w = words[i + k];
    if (p.endsWith('=') ? w != p.substring(0, p.length - 1) : !w.startsWith(p)) return false;
  }
  return true;
}

/// Mots en minuscules, sans accents ni apostrophes (« l’Éternel » → l, eternel).
List<String> _words(String text) {
  final folded = StringBuffer();
  for (final r in text.toLowerCase().runes) {
    final c = String.fromCharCode(r);
    folded.write(_fold[c] ?? c);
  }
  final words = folded.toString().split(RegExp(r'[^a-z]+')).where((w) => w.isNotEmpty).toList();
  // « Saint-Esprit », « Holy Ghost / Spirit » : un nom, pas un mot de majesté.
  for (var i = 0; i + 1 < words.length; i++) {
    if ((words[i] == 'saint' && words[i + 1] == 'esprit') ||
        (words[i] == 'holy' && (words[i + 1] == 'ghost' || words[i + 1] == 'spirit'))) {
      words[i] = 'esprit';
    }
  }
  return words;
}

const _fold = {
  'à': 'a', 'â': 'a', 'ä': 'a', 'á': 'a', 'ç': 'c', 'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e', //
  'î': 'i', 'ï': 'i', 'í': 'i', 'ô': 'o', 'ö': 'o', 'ó': 'o', 'ù': 'u', 'û': 'u', 'ü': 'u', 'ú': 'u', //
  'ÿ': 'y', 'œ': 'oe', 'æ': 'ae',
};

/// Débuts de mots par ton (français et anglais mêlés : un passage n'est que
/// dans une langue). « mot= » : le mot exact ; « a b » : deux mots qui se suivent.
/// Évités exprès : « eternel » (nom de Dieu dans la Segond), « vain » (vanité),
/// « juge » (les Juges), « fear » (crainte ou peur ?).
const _lexicon = <VerseTone, List<String>>{
  VerseTone.peace: [
    'paix', 'repos', 'tranquill', 'consol', 'apais', 'calme', 'berger', 'paturage', 'refuge', 'abri', //
    'soulag', 'peace', 'rest=', 'rested', 'comfort', 'still=', 'quiet', 'shepherd', 'pasture', 'calm',
  ],
  VerseTone.love: [
    'amour', 'aime', 'aimer', 'aimez', 'aimons', 'aimait', 'aimes', 'charite', 'tendre', 'compassion', //
    'miseric', 'bonte', 'grace', 'pardon', 'love', 'charity', 'mercy', 'merciful', 'kindness', 'forgive', //
    'beloved',
  ],
  VerseTone.hope: [
    'esper', 'promes', 'lumiere', 'light=', 'redempt', 'redeem', 'promis', 'avenir', 'renouvel', 'heritage', 'resurrect', 'couronne', 'attends', //
    'hope', 'promise', 'future', 'renew', 'inherit', 'resurrection', 'crown', 'wait',
  ],
  VerseTone.joy: [
    'joie', 'rejou', 'allegress', 'chant=', 'chants=', 'chante', 'chanson', 'cantique', 'louez', 'louange', 'celebr', 'heureux', 'danse', //
    'joy', 'rejoice', 'glad', 'sing', 'song', 'praise', 'happy', 'blessed', 'dance', 'merry',
  ],
  VerseTone.majesty: [
    'gloire', 'glorif', 'majest', 'saint=', 'sainte=', 'saintete', 'trone', 'ador', 'magnif', 'cieux', //
    'souverain', 'tout puissant', 'crea', 'cree=', 'created', 'creator', 'heaven', 'glory', 'glorious', 'glorify', 'majesty', 'holy', 'throne', //
    'worship', 'almighty', 'magnify', 'sovereign', 'hosts',
  ],
  VerseTone.strength: [
    'force', 'fort=', 'forts=', 'fortifi', 'courage', 'combat', 'vainc', 'vainqu', 'victoire', 'rocher', //
    'bouclier', 'armure', 'puissan', 'delivr', 'secours', 'appui', 'strength', 'strong', 'courage', 'fight', 'overcome', //
    'victory', 'rock', 'shield', 'armour', 'armor', 'mighty', 'deliver', 'help=',
  ],
  VerseTone.warning: [
    'malheur', 'colere', 'jugement', 'chati', 'peche', 'iniquit', 'transgress', 'repent', 'convertis', //
    'mechant', 'condamn', 'perdition', 'abomination', 'idole', 'woe', 'wrath', 'judgment', 'punish', //
    'sin=', 'sins=', 'sinner', 'iniquity', 'repent', 'wicked', 'condemn', 'idol',
  ],
  VerseTone.wisdom: [
    'sagesse', 'sage=', 'sages=', 'intelligen', 'instruction', 'instrui', 'conseil', 'enseign', 'discern', //
    'connaissance', 'prudence', 'prudent', 'crainte de', 'lampe', 'lamp=', 'wisdom', 'wise', 'understanding', 'instruct', //
    'counsel', 'teach', 'knowledge', 'prudent', 'fear of',
  ],
  VerseTone.lament: [
    'larme', 'pleur', 'detresse', 'affliction', 'afflig', 'souffr', 'gemi', 'angoisse', 'tristesse', //
    'triste', 'douleur', 'abandonn', 'epreuve', 'tribulation', 'lamentation', 'soupir', 'tears', 'weep', //
    'wept', 'distress', 'afflict', 'suffer', 'groan', 'anguish', 'sorrow', 'grief', 'mourn', 'forsake', //
    'tribulation', 'lament',
  ],
  VerseTone.zeal: [
    'zele', 'feu=', 'allez', 'preche', 'annonce', 'envoy', 'ardent', 'temoin', 'temoins', 'evangile', //
    'moisson', 'baptis', 'zeal', 'baptiz', 'fire', 'go ye', 'preach', 'gospel', 'witness', 'harvest', 'arise',
  ],
};
