import 'dart:convert';

import 'package:biblical_quiz/ai/verse_tone_ai.dart';
import 'package:biblical_quiz/core/verse_ref.dart';
import 'package:biblical_quiz/domain/verse_tone.dart';
import 'package:biblical_quiz/online/api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late List<Map<String, dynamic>> sent;

  AiToneService service(Map<String, dynamic> Function() reply, {String? device = 'appareil-de-test-0001'}) {
    sent = [];
    final client = MockClient((req) async {
      expect(req.url.path, '/quiz-biblique/api/v1/ai/tone');
      sent.add((jsonDecode(req.body) as Map<String, dynamic>)['params'] as Map<String, dynamic>);
      return http.Response.bytes(utf8.encode(jsonEncode({'jsonrpc': '2.0', 'id': 1, 'result': reply()})), 200);
    });
    return AiToneService(api: ApiClient(baseUrl: 'https://serveur.test', httpClient: client), deviceId: () async => device);
  }

  test('envoie la référence et l’appareil, jamais le texte ; garde la réponse', () async {
    final s = service(() => {
      'success': true,
      'tone': 'hope',
      'cached': false,
      'quota': {'enabled': true, 'daily': 20, 'remaining': 19, 'limited': ''},
    });
    final ref = VerseRef.parse('24:29:11');
    expect(s.known(ref), isNull);
    final r = await s.ask(ref);
    expect((r.tone, r.quota.remaining), (VerseTone.hope, 19));
    expect(sent.single, {'device': 'appareil-de-test-0001', 'ref': '24:29:11'});
    expect(s.known(ref), VerseTone.hope);
  });

  test('ton inconnu (serveur plus récent) → indisponible, rien gardé', () async {
    final s = service(() => {'success': true, 'tone': 'melancholy', 'quota': {}});
    final ref = VerseRef.parse('43:3:16');
    await expectLater(s.ask(ref), throwsA(isA<ApiException>().having((e) => e.code, 'code', 'AI_UNAVAILABLE')));
    expect(s.known(ref), isNull);
  });

  test('refus du serveur transmis tel quel (quota)', () async {
    final s = service(() => {
      'success': false,
      'error': {'code': 'AI_QUOTA', 'message': '…', 'details': {'reason': 'quota'}},
    });
    await expectLater(
      s.ask(VerseRef.parse('43:3:16')),
      throwsA(isA<ApiException>().having((e) => e.code, 'code', 'AI_QUOTA')),
    );
  });

  test('sans identifiant d’appareil : aucune requête', () async {
    final s = service(() => {'success': true, 'tone': 'joy'}, device: null);
    await expectLater(s.ask(VerseRef.parse('43:3:16')), throwsA(isA<ApiException>()));
    expect(sent, isEmpty);
  });
}
