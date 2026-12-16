import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/features/habits/presentation/app_shell_screen.dart';

void main() {
  Future<List<int>> pressBackOnTab(WidgetTester tester, int index) async {
    final selected = <int>[];
    await tester.pumpWidget(
      MaterialApp(
        home: BackToFirstTab(
          index: index,
          onSelectTab: selected.add,
          child: const Scaffold(body: Text('abas')),
        ),
      ),
    );
    // Mesmo caminho do botão voltar do Android.
    await tester.binding.handlePopRoute();
    await tester.pump();
    return selected;
  }

  testWidgets('voltar numa aba que não é a inicial leva à inicial', (
    tester,
  ) async {
    expect(await pressBackOnTab(tester, 3), [0]);
  });

  testWidgets('voltar na aba inicial deixa o sistema fechar o app', (
    tester,
  ) async {
    expect(await pressBackOnTab(tester, 0), isEmpty);
  });
}
