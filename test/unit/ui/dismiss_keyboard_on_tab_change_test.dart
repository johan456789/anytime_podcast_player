// Copyright 2020 Ben Hills and the project contributors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:anytime/ui/widgets/dismiss_keyboard_on_tab_change.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget harness() {
    return const MaterialApp(
      home: DefaultTabController(
        length: 3,
        initialIndex: 2,
        child: Scaffold(
          body: Column(
            children: [
              TabBar(tabs: [Text('UP NEXT'), Text('TRANSCRIPT'), Text('ASK AI')]),
              Expanded(
                child: DismissKeyboardOnTabChange(
                  child: TabBarView(
                    children: [
                      Center(child: Text('queue')),
                      Center(child: Text('transcript')),
                      Center(child: TextField(key: Key('ask'))),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool fieldHasFocus(WidgetTester tester) {
    final editable = tester.widget<EditableText>(find.byType(EditableText));
    return editable.focusNode.hasFocus;
  }

  testWidgets('swiping away from a focused text field dismisses the keyboard', (tester) async {
    await tester.pumpWidget(harness());
    await tester.tap(find.byKey(const Key('ask')));
    await tester.pump();
    expect(fieldHasFocus(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);

    final start = tester.getTopLeft(find.byType(TabBarView)) + const Offset(50, 50);
    await tester.flingFrom(start, const Offset(400, 0), 1000);
    await tester.pumpAndSettle();

    expect(find.text('transcript'), findsOneWidget);
    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('tapping another tab dismisses the keyboard', (tester) async {
    await tester.pumpWidget(harness());
    await tester.tap(find.byKey(const Key('ask')));
    await tester.pump();
    expect(fieldHasFocus(tester), isTrue);

    await tester.tap(find.text('TRANSCRIPT'));
    await tester.pumpAndSettle();

    expect(tester.testTextInput.isVisible, isFalse);
  });

  testWidgets('focusing the field without moving tabs keeps the keyboard', (tester) async {
    await tester.pumpWidget(harness());
    await tester.tap(find.byKey(const Key('ask')));
    await tester.pumpAndSettle();

    expect(fieldHasFocus(tester), isTrue);
    expect(tester.testTextInput.isVisible, isTrue);
  });

  testWidgets('a focused tab keeps focus when it changes tabs', (tester) async {
    await tester.pumpWidget(harness());

    final tabFocus = Focus.of(tester.element(find.text('TRANSCRIPT')));
    tabFocus.requestFocus();
    await tester.pump();
    expect(tabFocus.hasPrimaryFocus, isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();

    expect(find.text('transcript'), findsOneWidget);
    expect(tabFocus.hasPrimaryFocus, isTrue);
  });
}
