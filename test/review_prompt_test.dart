import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/core/rating/review_prompt.dart';
import 'package:pulse/features/gamification/domain/achievement_defs.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('shouldAskForReview', () {
    test('pede numa conquista-marco', () {
      expect(shouldAskForReview([kAchStreak7], alreadyAsked: false), isTrue);
      expect(
        shouldAskForReview([
          kAchFirstStep,
          kAchPerfectDays3,
        ], alreadyAsked: false),
        isTrue,
      );
    });

    test('não pede em conquista comum', () {
      expect(shouldAskForReview([kAchFirstStep], alreadyAsked: false), isFalse);
      expect(shouldAskForReview(const [], alreadyAsked: false), isFalse);
    });

    test('não pede de novo', () {
      expect(shouldAskForReview([kAchStreak7], alreadyAsked: true), isFalse);
    });
  });

  group('ReviewPrompter', () {
    late int requests;
    var available = true;

    ReviewPrompter prompter({bool supported = true}) => ReviewPrompter(
      supported: supported,
      isAvailable: () async => available,
      requestReview: () async => requests++,
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      requests = 0;
      available = true;
    });

    test('pede uma vez só por instalação', () async {
      final p = prompter();
      await p.maybeAskAfterUnlocks([kAchStreak7]);
      await p.maybeAskAfterUnlocks([kAchCompletions30]);
      expect(requests, 1);
    });

    test(
      'fora da Play não marca como pedido e tenta no próximo marco',
      () async {
        final p = prompter();
        available = false;
        await p.maybeAskAfterUnlocks([kAchStreak7]);
        expect(requests, 0);

        available = true;
        await p.maybeAskAfterUnlocks([kAchCompletions30]);
        expect(requests, 1);
      },
    );

    test('fora do Android não pede', () async {
      await prompter(supported: false).maybeAskAfterUnlocks([kAchStreak7]);
      expect(requests, 0);
    });

    test('falha da Play não sobe para a tela', () async {
      final p = ReviewPrompter(
        supported: true,
        isAvailable: () async => true,
        requestReview: () async => throw Exception('Play indisponível'),
      );
      await expectLater(p.maybeAskAfterUnlocks([kAchStreak7]), completes);
    });
  });
}
