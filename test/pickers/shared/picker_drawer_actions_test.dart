import 'package:flutter/widgets.dart';
import 'package:flutter_material_design_icons/flutter_material_design_icons.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:layrz_ui/layrz_ui.dart';
import 'package:layrz_ui/src/pickers/src/shared/picker_drawer_actions.dart';

import '../../helpers/no_overflow.dart';
import '../../helpers/pump_themed_app.dart';

const _longHint =
    'Tap the start or end, then a day inside the range to move it there. '
    'This sentence is padded on purpose so it never fits on a single line.';

Future<void> _pumpActions(
  WidgetTester tester, {
  required double width,
  required bool canSave,
  String? hint = _longHint,
}) async {
  tester.view.physicalSize = const Size(1600, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  final state = ValueNotifier((canSave: canSave, hasSelection: true));
  addTearDown(state.dispose);

  await pumpThemedApp(
    tester,
    Center(
      child: SizedBox(
        width: width,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Flexible(
              child: LayrzPickerDrawerActions(
                draftState: state,
                onCancel: (_) {},
                onClear: (_) {},
                onSave: (_) {},
                completeHint: hint,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void main() {
  group('LayrzPickerDrawerActions — completeHint', () {
    guardedTestWidgets('wraps a long hint at a narrow width without overflow or ellipsis', (tester) async {
      await _pumpActions(tester, width: 280, canSave: true);

      final hint = find.text(_longHint);
      expect(hint, findsOneWidget);

      final text = tester.widget<Text>(hint);
      expect(text.maxLines, isNull);
      expect(text.overflow, isNull);
      expect(tester.getSize(hint).width, lessThanOrEqualTo(280));

      final lineHeight = tester.getSize(find.byIcon(MdiIcons.alertCircleOutline)).height;
      expect(tester.getSize(hint).height, greaterThan(lineHeight * 2));
    });

    guardedTestWidgets('paints the icon in the info color and the text in fg2', (tester) async {
      await _pumpActions(tester, width: 600, canSave: true);

      final tokens = LayrzTokens.light();
      expect(tester.widget<Icon>(find.byIcon(MdiIcons.alertCircleOutline)).color, tokens.colors.info);
      expect(tester.widget<Text>(find.text(_longHint)).style?.color, tokens.colors.fg2);
    });

    guardedTestWidgets('keeps the hint on one line when there is room', (tester) async {
      await _pumpActions(tester, width: 1200, canSave: true, hint: 'Short hint');

      final hint = find.text('Short hint');
      expect(hint, findsOneWidget);
      expect(tester.getSize(hint).height, lessThan(tester.getSize(hint).width));
    });

    guardedTestWidgets('hides the hint and icon while the draft cannot be saved', (tester) async {
      await _pumpActions(tester, width: 600, canSave: false);

      expect(find.text(_longHint), findsNothing);
      expect(find.byIcon(MdiIcons.alertCircleOutline), findsNothing);
    });

    guardedTestWidgets('renders no hint when completeHint is null', (tester) async {
      await _pumpActions(tester, width: 600, canSave: true, hint: null);

      expect(find.byIcon(MdiIcons.alertCircleOutline), findsNothing);
    });
  });
}
