import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/core/config/app_links.dart';
import 'package:pulse/features/settings/presentation/support_pulse_panel.dart';

void main() {
  Future<void> pumpPanel(WidgetTester tester, {required bool showRate}) =>
      tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: SupportPulsePanel(showRate: showRate),
            ),
          ),
        ),
      );

  testWidgets('no Android mostra avaliar, indicar e sugestão', (tester) async {
    await pumpPanel(tester, showRate: true);
    expect(find.text('Avaliar o Pulse'), findsOneWidget);
    expect(find.text('Indicar para um amigo'), findsOneWidget);
    expect(find.text('Enviar sugestão ou problema'), findsOneWidget);
  });

  testWidgets('fora da Play esconde o avaliar', (tester) async {
    await pumpPanel(tester, showRate: false);
    expect(find.text('Avaliar o Pulse'), findsNothing);
    expect(find.text('Indicar para um amigo'), findsOneWidget);
  });

  test('o texto de indicação leva o link da Play', () {
    expect(SupportPulsePanel.shareText, contains(AppLinks.playStore));
  });

  test('o e-mail de sugestão não troca espaço por +', () {
    final uri = AppLinks.feedbackEmail(appVersion: '1.0.0 (3), android');
    expect(uri.scheme, 'mailto');
    expect(uri.path, AppLinks.contactEmail);
    expect(uri.query, isNot(contains('+')));
    expect(
      Uri.decodeComponent(uri.query),
      contains('Versão do app: 1.0.0 (3), android'),
    );
  });
}
