// Copyright 2020 Ben Hills and the project contributors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:anytime/ui/podcast/mini_player.dart';
import 'package:anytime/ui/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'mini_player_test_harness.dart' show fixtureEpisode, loadAppFonts;
import 'podcast_details_test_harness.dart' show captureTo, fixtureEpisodes, fixturePodcast, pumpPodcastDetails;

/// Verifies the podcast details page keeps the app chrome in place.
///
/// The page must show the mini player (when something is playing) and the
/// app's bottom navigation bar beneath the episode list, and the podcast
/// title must fade into the toolbar once the compact header has scrolled
/// away. Captures review screenshots (no golden comparison) to
/// demo/screenshots/.
void main() {
  testWidgets('mini player and bottom navigation stay visible on the details page, dark theme (screenshot)',
      (tester) async {
    await loadAppFonts();

    final podcast = fixturePodcast(fixtureEpisodes(count: 10));

    await pumpPodcastDetails(
      tester,
      theme: Themes.darkTheme().themeData,
      podcast: podcast,
      onReady: (audioPlayerService) {
        audioPlayerService.emitPlayback(episode: fixtureEpisode());
      },
    );

    // With playback active, the mini player and the app's bottom navigation
    // bar are both rendered below the episode list, stacked without a gap.
    final playerRect = tester.getRect(find.byType(MiniPlayer));
    final navigationRect = tester.getRect(find.byType(BottomNavigationBar));

    expect(find.text('Complete Spanish 34'), findsOneWidget);
    expect(playerRect.height, greaterThan(0.0));
    expect(playerRect.bottom, navigationRect.top);
    expect(tester.takeException(), isNull);

    await captureTo(tester, 'demo/screenshots/details-player-bar-dark.png');

    // Scrolling collapses the compact header; the toolbar title fades in.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byType(BottomNavigationBar), findsOneWidget);
    expect(tester.getRect(find.byType(MiniPlayer)).bottom, navigationRect.top);

    await captureTo(tester, 'demo/screenshots/details-player-bar-scrolled-dark.png');
  });

  testWidgets('now playing opened from the details page mini player starts below the status bar', (tester) async {
    tester.view.padding = const FakeViewPadding(top: 141.0);
    addTearDown(tester.view.resetPadding);

    await pumpPodcastDetails(
      tester,
      theme: Themes.darkTheme().themeData,
      podcast: fixturePodcast(fixtureEpisodes(count: 3)),
      onReady: (audioPlayerService) {
        audioPlayerService.emitPlayback(episode: fixtureEpisode());
      },
    );

    // The mini player sits in the Scaffold's bottomNavigationBar slot, where
    // the top inset is removed; the sheet must still clear the status bar.
    await tester.tap(find.byKey(const Key('miniplayergesture')));
    // The tap handler awaits a real stream subscription cancel first.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    final sheetTop = tester.getTopLeft(find.byType(BottomSheet)).dy;

    expect(sheetTop, greaterThanOrEqualTo(141.0 / tester.view.devicePixelRatio));
  });

  testWidgets(
      'without playback the mini player collapses and only the navigation bar remains, light theme (screenshot)',
      (tester) async {
    await loadAppFonts();

    final podcast = fixturePodcast(fixtureEpisodes(count: 10));

    await pumpPodcastDetails(
      tester,
      theme: Themes.lightTheme().themeData,
      podcast: podcast,
    );

    final playerRect = tester.getRect(find.byType(MiniPlayer));
    final navigationRect = tester.getRect(find.byType(BottomNavigationBar));

    expect(playerRect.height, 0.0);
    expect(playerRect.bottom, navigationRect.top);
    expect(tester.takeException(), isNull);

    await captureTo(tester, 'demo/screenshots/details-player-bar-stopped-light.png');
  });
}
