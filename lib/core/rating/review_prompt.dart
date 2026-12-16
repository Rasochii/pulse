import 'package:flutter/foundation.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/gamification/domain/achievement_defs.dart';

/// Conquistas que mostram uso de verdade (uma semana, alguns dias completos ou
/// 30 marcações): o momento de pedir avaliação.
const kReviewMilestones = {kAchStreak7, kAchPerfectDays3, kAchCompletions30};

/// O pedido aparece uma vez por instalação, na primeira conquista-marco.
bool shouldAskForReview(
  Iterable<String> unlocked, {
  required bool alreadyAsked,
}) => !alreadyAsked && unlocked.any(kReviewMilestones.contains);

/// A avaliação pela Play só existe no Android (no iOS o app não está na App Store).
bool get kInAppReviewSupported =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

/// Pede a avaliação pela janela da própria Play (In-App Review API), sem sair do app.
///
/// A Play tem cota própria e pode não mostrar nada, sem avisar; por isso o pedido
/// é marcado como feito antes de chamar, e não depois de uma resposta que não vem.
class ReviewPrompter {
  ReviewPrompter({
    Future<bool> Function()? isAvailable,
    Future<void> Function()? requestReview,
    bool? supported,
  }) : _isAvailable = isAvailable ?? InAppReview.instance.isAvailable,
       _requestReview = requestReview ?? InAppReview.instance.requestReview,
       _supported = supported ?? kInAppReviewSupported;

  static const askedKey = 'pulse_review_asked';

  final Future<bool> Function() _isAvailable;
  final Future<void> Function() _requestReview;
  final bool _supported;

  /// Chamado depois do aviso de conquista desbloqueada.
  Future<void> maybeAskAfterUnlocks(List<String> unlocked) async {
    if (!_supported) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final asked = prefs.getBool(askedKey) ?? false;
      if (!shouldAskForReview(unlocked, alreadyAsked: asked)) return;
      // Instalado fora da Play (ex.: build de debug): tenta de novo no próximo marco.
      if (!await _isAvailable()) return;
      await prefs.setBool(askedKey, true);
      await _requestReview();
    } catch (_) {
      // Sem Play Services ou falha da Play: avaliar fica para o item do Perfil.
    }
  }
}
