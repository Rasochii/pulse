import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pulse/core/presentation/widgets/glass_panel.dart';

void main() {
  testWidgets('ListTile dentro do painel desenha o toque acima do fundo', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GlassPanel(
            child: ListTile(title: const Text('Item'), onTap: () {}),
          ),
        ),
      ),
    );
    // Sem Material próprio, o ListTile reclama que o fundo do painel cobre o ripple.
    expect(tester.takeException(), isNull);

    // O ripple é pintado no Material mais próximo: tem que ser o do painel,
    // não o do Scaffold (que fica atrás do fundo).
    final nearest = tester.widget<Material>(
      find
          .ancestor(of: find.byType(ListTile), matching: find.byType(Material))
          .first,
    );
    expect(nearest.type, MaterialType.transparency);
    expect(
      find.ancestor(
        of: find.byWidget(nearest),
        matching: find.byType(GlassPanel),
      ),
      findsOneWidget,
    );
  });
}
