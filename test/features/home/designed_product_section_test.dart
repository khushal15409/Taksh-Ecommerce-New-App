import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:taksh_e_commerce/features/home/data/models/dashboard_section_model.dart';
import 'package:taksh_e_commerce/features/home/presentation/widgets/designed_product_section.dart';
import 'package:taksh_e_commerce/l10n/app_localizations.dart';

Map<String, dynamic> _product(int id) => {
      'id': id,
      'name': 'A fairly long product name number $id',
      'price': 100 + id,
      'original_price': 150 + id * 3,
    };

DashboardSectionModel _section(String design, {int count = 6, int? rows, int? perRow}) =>
    DashboardSectionModel.fromJson({
      'key': 'Section with a long title for $design',
      'content_type': 'products',
      'design': design,
      if (rows != null) 'rows': rows,
      if (perRow != null) 'items_per_row': perRow,
      'data': [for (var i = 1; i <= count; i++) _product(i)],
    });

Future<void> _pump(WidgetTester tester, DashboardSectionModel section, double width) async {
  tester.view.physicalSize = Size(width, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: SingleChildScrollView(
        child: DesignedProductSection(
          section: section,
          compactCards: true,
          onProductTap: (_) {},
          onViewAllTap: () {},
          cardBuilder: (p) => _StubCard(key: ValueKey(p.id)),
        ),
      ),
    ),
  ));
  await tester.pump();
}

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  for (final design in SectionDesign.all) {
    for (final width in [320.0, 360.0, 412.0]) {
      testWidgets('$design shows 3 cards per row without overflow at $width', (tester) async {
        await _pump(tester, _section(design, rows: 2, perRow: 3), width);
        expect(tester.takeException(), isNull);

        final cards = find.byType(_StubCard);
        expect(cards, findsNWidgets(6));
        // Three cards side by side in the first row, all the same width.
        final first = tester.getRect(cards.at(0));
        final third = tester.getRect(cards.at(2));
        final fourth = tester.getRect(cards.at(3));
        expect(third.top, first.top);
        expect(third.width, closeTo(first.width, 0.01));
        expect(fourth.top, greaterThan(first.bottom));
        expect(third.right, lessThanOrEqualTo(width));
      });
    }

    testWidgets('$design long row scrolls with 3 cards visible', (tester) async {
      await _pump(tester, _section(design, count: 8, rows: 1, perRow: 8), 360);
      expect(tester.takeException(), isNull);
      final cards = find.byType(_StubCard);
      final first = tester.getRect(cards.at(0));
      final third = tester.getRect(cards.at(2));
      expect(third.right, lessThanOrEqualTo(360));
      expect(third.width, closeTo(first.width, 0.01));
    });
  }

  testWidgets('a section with fewer than 3 products still renders', (tester) async {
    await _pump(tester, _section(SectionDesign.spotlight, count: 1), 360);
    expect(tester.takeException(), isNull);
    expect(find.byType(_StubCard), findsOneWidget);
  });
}

/// Stands in for the real card (which needs Cart / Wishlist from the app DI)
/// and fills the whole slot the section gives a card.
class _StubCard extends StatelessWidget {
  const _StubCard({super.key});

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.white, child: SizedBox.expand());
}
