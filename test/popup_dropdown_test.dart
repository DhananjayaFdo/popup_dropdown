import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:popup_dropdown/popup_dropdown.dart';

void main() {
  // ── Helper to wrap widget in MaterialApp ──────────────────────────────────
  Widget buildTestable(Widget child) {
    return MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );
  }

  group('PopupDropdown – rendering', () {
    testWidgets('renders hint when no item is selected', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['A', 'B', 'C'],
            labelExtractor: (i) => i,
            hint: 'Choose one',
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.text('Choose one'), findsOneWidget);
    });

    testWidgets('renders selected item label', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['Apple', 'Banana'],
            labelExtractor: (i) => i,
            selectedItem: 'Banana',
            hint: 'Pick',
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text('Pick'), findsNothing);
    });

    testWidgets('renders title when provided', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['X'],
            labelExtractor: (i) => i,
            title: 'My Label',
            hint: 'Pick',
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.text('My Label'), findsOneWidget);
    });

    testWidgets('renders required asterisk when isRequired is true',
        (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['X'],
            labelExtractor: (i) => i,
            title: 'Field',
            isRequired: true,
            hint: 'Pick',
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.text(' *'), findsOneWidget);
    });

    testWidgets('does NOT render asterisk when isRequired is false',
        (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['X'],
            labelExtractor: (i) => i,
            title: 'Field',
            hint: 'Pick',
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.text(' *'), findsNothing);
    });

    testWidgets('renders suffix icon', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['X'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            suffixIcon: Icons.arrow_drop_down,
            onSelected: (_) {},
          ),
        ),
      );
      expect(find.byIcon(Icons.arrow_drop_down), findsOneWidget);
    });

    testWidgets('applies disabled opacity when not enabled', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['X'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            enabled: false,
            disabledOpacity: 0.4,
            onSelected: (_) {},
          ),
        ),
      );
      final opacity = tester.widget<Opacity>(find.byType(Opacity).first);
      expect(opacity.opacity, 0.4);
    });
  });

  group('PopupDropdown – interaction', () {
    testWidgets('opens menu on tap and lists all items', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['Alpha', 'Beta', 'Gamma'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            onSelected: (_) {},
          ),
        ),
      );

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Beta'), findsOneWidget);
      expect(find.text('Gamma'), findsOneWidget);
    });

    testWidgets('calls onSelected with correct value when item tapped',
        (tester) async {
      String? result;

      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['One', 'Two', 'Three'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            onSelected: (v) => result = v,
          ),
        ),
      );

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();

      expect(result, 'Two');
    });

    testWidgets('check icon shown for selected item in menu', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['X', 'Y', 'Z'],
            labelExtractor: (i) => i,
            selectedItem: 'Y',
            hint: 'Pick',
            onSelected: (_) {},
          ),
        ),
      );

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
    });

    testWidgets('does not open when enabled is false', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['A', 'B'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            enabled: false,
            onSelected: (_) {},
          ),
        ),
      );

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      // Menu items should not appear
      expect(find.text('A'), findsNothing);
    });
  });

  group('PopupDropdown – validation', () {
    testWidgets('shows error when validator returns a message', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: PopupDropdown<String>(
                items: const ['A', 'B'],
                labelExtractor: (i) => i,
                hint: 'Pick',
                validator: (v) => v == null ? 'Required!' : null,
                autovalidateMode: AutovalidateMode.disabled,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      formKey.currentState!.validate();
      await tester.pump();

      expect(find.text('Required!'), findsOneWidget);
    });

    testWidgets('no error when valid item selected', (tester) async {
      final formKey = GlobalKey<FormState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Form(
              key: formKey,
              child: PopupDropdown<String>(
                items: const ['A', 'B'],
                labelExtractor: (i) => i,
                hint: 'Pick',
                selectedItem: 'A',
                validator: (v) => v == null ? 'Required!' : null,
                autovalidateMode: AutovalidateMode.disabled,
                onSelected: (_) {},
              ),
            ),
          ),
        ),
      );

      final isValid = formKey.currentState!.validate();
      await tester.pump();

      expect(isValid, isTrue);
      expect(find.text('Required!'), findsNothing);
    });
  });

  group('PopupDropdown – customisation', () {
    testWidgets('renders leading widget for each item', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['P', 'Q'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            onSelected: (_) {},
            itemLeadingBuilder: (item) =>
                Icon(Icons.circle, key: ValueKey('lead-$item')),
          ),
        ),
      );

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.circle), findsWidgets);
    });

    testWidgets('renders custom trailing widget per item', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['X'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            onSelected: (_) {},
            itemTrailingBuilder: (item, isSelected) =>
                const Text('CUSTOM', key: Key('trailing')),
          ),
        ),
      );

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(find.text('CUSTOM'), findsOneWidget);
    });

    testWidgets('uses customChild instead of default trigger', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['A'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            onSelected: (_) {},
            customChild: const Text('MY CHILD', key: Key('custom')),
          ),
        ),
      );

      expect(find.text('MY CHILD'), findsOneWidget);
      // Default container should not exist
      expect(find.byType(FormField<String>), findsNothing);
    });

    testWidgets('hides dividers when showDividers is false', (tester) async {
      await tester.pumpWidget(
        buildTestable(
          PopupDropdown<String>(
            items: const ['A', 'B', 'C'],
            labelExtractor: (i) => i,
            hint: 'Pick',
            showDividers: false,
            onSelected: (_) {},
          ),
        ),
      );

      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();

      expect(find.byType(Divider), findsNothing);
    });
  });

  group('PopupDropdown – object type', () {
    testWidgets('works with complex object types', (tester) async {
      final items = [
        _TestItem(1, 'First'),
        _TestItem(2, 'Second'),
        _TestItem(3, 'Third'),
      ];
      _TestItem? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => PopupDropdown<_TestItem>(
                items: items,
                labelExtractor: (i) => i.label,
                hint: 'Pick',
                selectedItem: selected,
                onSelected: (v) => setState(() => selected = v),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(PopupMenuButton<_TestItem>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Second'));
      await tester.pumpAndSettle();

      expect(selected?.id, 2);
    });
  });
}

class _TestItem {
  final int id;
  final String label;
  _TestItem(this.id, this.label);
}
