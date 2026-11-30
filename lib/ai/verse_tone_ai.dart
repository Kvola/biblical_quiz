import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/verse_ref.dart';
import '../domain/verse_tone.dart';
import '../online/api.dart';
import '../online/online_providers.dart' show serverUrlProvider;
import 'ai_bank.dart' show AiQuota, aiDeviceIdProvider;

/// Réponse du serveur pour le ton d'un passage.
class AiToneResult {
  const AiToneResult(this.tone, this.quota);

  final VerseTone tone;

  /// Suggestions nouvelles encore possibles aujourd'hui (un passage déjà
  /// classé par le serveur ne coûte rien).
  final AiQuota quota;
}

/// Demande au serveur le ton d'un passage (route `/ai/tone`).
///
/// Le serveur lit lui-même le texte dans ses Bibles : seule la référence part,
/// avec l'identifiant d'installation anonyme. Un passage n'est classé qu'une
/// fois pour tous les lecteurs ; le quota ne compte que les passages nouveaux.
class AiToneService {
  AiToneService({required this.api, required this.deviceId});

  final ApiClient api;
  final Future<String?> Function() deviceId;

  /// Réponses déjà reçues pendant cette session (aucune nouvelle requête).
  final _known = <String, VerseTone>{};

  VerseTone? known(VerseRef ref) => _known[ref.code];

  /// Lève [ApiException] : réseau (`isNetwork`), refus (`AI_QUOTA`,
  /// `AI_NOT_CONFIGURED`…), ou réponse illisible (`AI_UNAVAILABLE`).
  Future<AiToneResult> ask(VerseRef ref) async {
    final device = await deviceId();
    if (device == null) throw ApiException('AI_BAD_DEVICE', '');
    final result = await api.write('/ai/tone', {
      'device': device,
      'ref': ref.code,
    });
    final tone = VerseTone.parse(result['tone']);
    if (tone == null) throw ApiException('AI_UNAVAILABLE', '');
    _known[ref.code] = tone;
    return AiToneResult(tone, AiQuota.parse(result['quota']));
  }
}

final aiToneServiceProvider = Provider<AiToneService>((ref) {
  return AiToneService(
    api: ApiClient(
      baseUrl: ref.watch(serverUrlProvider),
      timeout: const Duration(seconds: 40),
    ),
    deviceId: ref.watch(aiDeviceIdProvider),
  );
});
