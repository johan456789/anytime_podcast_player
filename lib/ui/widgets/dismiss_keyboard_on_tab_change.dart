// Copyright 2020 Ben Hills and the project contributors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';

/// Dismisses the keyboard as soon as the user starts moving between tabs,
/// whether by swiping the [TabBarView] or tapping a tab.
///
/// Without this, a text field in one tab (such as the Ask AI input or the
/// transcript search box) keeps focus after its tab is swiped away, leaving
/// the keyboard covering the newly selected tab.
class DismissKeyboardOnTabChange extends StatefulWidget {
  final Widget child;

  const DismissKeyboardOnTabChange({super.key, required this.child});

  @override
  State<DismissKeyboardOnTabChange> createState() => _DismissKeyboardOnTabChangeState();
}

class _DismissKeyboardOnTabChangeState extends State<DismissKeyboardOnTabChange> {
  TabController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    final controller = DefaultTabController.of(context);

    if (controller != _controller) {
      _controller?.animation?.removeListener(_onTabAnimation);
      _controller = controller;
      _controller?.animation?.addListener(_onTabAnimation);
    }
  }

  @override
  void dispose() {
    _controller?.animation?.removeListener(_onTabAnimation);
    super.dispose();
  }

  void _onTabAnimation() {
    final controller = _controller;

    if (controller == null) {
      return;
    }

    final moving = controller.indexIsChanging || controller.animation!.value != controller.index.toDouble();

    if (moving) {
      final focus = FocusManager.instance.primaryFocus;

      if (focus != null && focus.hasPrimaryFocus && focus.context != null) {
        focus.unfocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
