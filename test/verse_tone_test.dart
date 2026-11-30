import 'package:biblical_quiz/bible/bible.dart';
import 'package:biblical_quiz/core/verse_ref.dart';
import 'package:biblical_quiz/domain/verse_tone.dart';
import 'package:flutter_test/flutter_test.dart';

import 'content_test.dart' show loadBible;

void main() {
  test('ton deviné hors ligne, en Segond comme en King James', () {
    final lsg = loadBible(Translation.lsg), kjv = loadBible(Translation.kjv);
    const expected = {
      '43:3:16': VerseTone.love, // Dieu a tant aimé le monde
      '46:13:4-7': VerseTone.love,
      '19:23:1-3': VerseTone.peace, // L'Éternel est mon berger
      '40:11:28': VerseTone.peace,
      '43:14:27': VerseTone.peace,
      '50:4:13': VerseTone.strength, // Je puis tout par celui qui me fortifie
      '19:46:1': VerseTone.strength, // « chef des chantres » n'est pas un chant de joie
      '20:1:7': VerseTone.wisdom,
      '19:150:6': VerseTone.joy,
      '50:4:4': VerseTone.joy,
      '19:100:1-2': VerseTone.joy,
      '23:6:3': VerseTone.majesty,
      '35:2:20': VerseTone.majesty,
      '1:1:1': VerseTone.majesty,
      '43:11:35': VerseTone.lament, // Jésus pleura
      '45:6:23': VerseTone.warning,
      '26:18:30': VerseTone.warning,
      '58:11:1': VerseTone.hope,
      '18:19:25': VerseTone.hope, // mon rédempteur est vivant
      '40:28:19': VerseTone.zeal, // le Saint-Esprit n'en fait pas un verset de majesté
    };
    for (final MapEntry(key: code, value: tone) in expected.entries) {
      String text(Bible b) => b.passage(VerseRef.parse(code)).map((v) => v.text).join(' ');
      expect(guessVerseTone(text(lsg)), tone, reason: '$code (Segond)');
      expect(guessVerseTone(text(kjv)), tone, reason: '$code (King James)');
    }
  });

  test('aucun mot repéré → pas de suggestion ; égalité → ordre stable', () {
    expect(guessVerseTone(''), isNull);
    expect(guessVerseTone('Et il arriva que'), isNull);
    expect(guessVerseTone('la paix et la joie'), VerseTone.peace);
    expect(guessVerseTone('la joie, la joie et la paix'), VerseTone.joy);
    // Mots exacts : « vain », « juge », « rest » de « restored » ne comptent pas.
    expect(guessVerseTone('Il fut restauré'), isNull);
  });

  test('identifiants du serveur', () {
    expect(VerseTone.parse('lament'), VerseTone.lament);
    expect(VerseTone.parse('inconnu'), isNull);
    expect(VerseTone.parse(null), isNull);
    expect(VerseTone.values.map((t) => t.name), [
      'peace', 'love', 'hope', 'joy', 'majesty', 'strength', 'warning', 'wisdom', 'lament', 'zeal', //
    ]);
  });
}
