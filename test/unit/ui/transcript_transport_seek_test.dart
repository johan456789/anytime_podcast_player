// Copyright 2020 Ben Hills and the project contributors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:io';

import 'package:anytime/bloc/podcast/audio_bloc.dart';
import 'package:anytime/l10n/L.dart';
import 'package:anytime/repository/repository.dart';
import 'package:anytime/services/audio/default_audio_player_service.dart';
import 'package:anytime/services/podcast/podcast_service.dart';
import 'package:anytime/ui/podcast/transcript_view.dart';
import 'package:anytime/ui/themes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../mocks/fake_audio_handler.dart';
import '../mocks/mock_settings_service.dart';
import 'mini_player_test_harness.dart';

/// When set (--dart-define=RECORD_DIR=<dir>), every step is captured as PNG
/// frames in that directory, for stitching into a demo video.
const String recordDir = String.fromEnvironment('RECORD_DIR');

class _StubRepository implements Repository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubPodcastService implements PodcastService {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

/// The test harness service, except that position, seek and the transport
/// buttons go through the real [DefaultAudioPlayerService] (on top of a fake
/// platform audio handler), so the test exercises the production seek path.
class _RealSeekAudioPlayerService extends MiniPlayerTestAudioPlayerService {
  final DefaultAudioPlayerService real;

  _RealSeekAudioPlayerService(this.real) {
    playPosition = real.playPosition;
  }

  @override
  Future<void> rewind() => real.rewind();

  @override
  Future<void> fastForward() => real.fastForward();

  @override
  Future<void> seek({required int position}) => real.seek(position: position);
}

void main() {
  late FakeAudioHandler handler;
  late _RealSeekAudioPlayerService audioPlayerService;
  late AudioBloc audioBloc;

  final caption = ValueNotifier<String>('');
  final tap = ValueNotifier<Offset?>(null);
  var frame = 0;

  Future<void> capture(WidgetTester tester) async {
    if (recordDir.isEmpty) {
      return;
    }

    final bytes = await captureBoundaryPng(tester);
    final name = 'frame_${(frame++).toString().padLeft(4, '0')}.png';

    File('$recordDir/$name')
      ..createSync(recursive: true)
      ..writeAsBytesSync(bytes);
  }

  /// Advances [duration] in 50ms frames (20fps), capturing each one.
  Future<void> hold(WidgetTester tester, Duration duration) async {
    for (var t = 0; t < duration.inMilliseconds; t += 50) {
      await tester.pump(const Duration(milliseconds: 50));
      await capture(tester);
    }
  }

  ScrollPosition transcriptScroll(WidgetTester tester) => tester
      .state<ScrollableState>(
          find.descendant(of: find.byType(CustomScrollView), matching: find.byType(Scrollable)).first)
      .position;

  /// The caption body of the highlighted transcript row.
  String highlighted(WidgetTester tester) {
    final rows = tester.widgetList<SubtitleWidget>(find.byType(SubtitleWidget)).where((w) => w.highlight);

    expect(rows, hasLength(1), reason: 'exactly one highlighted row');

    return rows.single.subtitle.data ?? '';
  }

  Future<void> press(WidgetTester tester, String label, String what) async {
    final finder = find.bySemanticsLabel(label);
    tap.value = tester.getCenter(finder);
    caption.value = 'Paused · tap $what';
    await hold(tester, const Duration(milliseconds: 300));
    await tester.tap(finder);
    await hold(tester, const Duration(milliseconds: 200));
    tap.value = null;
    await hold(tester, const Duration(milliseconds: 1300));
  }

  testWidgets('paused rewind/fast-forward move the transcript highlight and scroll', (tester) async {
    // Built inside the test so their stream work runs in the fake-async zone.
    handler = FakeAudioHandler(position: Duration.zero, duration: fixtureLength);
    audioPlayerService = _RealSeekAudioPlayerService(DefaultAudioPlayerService.withAudioHandler(
      repository: _StubRepository(),
      settingsService: MockSettingsService(),
      podcastService: _StubPodcastService(),
      audioHandler: handler,
    ));
    audioBloc = AudioBloc(audioPlayerService: audioPlayerService);
    addTearDown(() {
      audioBloc.dispose();
      audioPlayerService.disposeService();
    });

    await loadAppFonts();

    await pumpScene(tester, audioBloc: audioBloc, theme: Themes.darkTheme().themeData, sceneBuilder: (context) {
      return Stack(
        children: [
          nowPlayingScene(context),
          ValueListenableBuilder<Offset?>(
            valueListenable: tap,
            builder: (context, p, _) => p == null
                ? const SizedBox.shrink()
                : Positioned(
                    left: p.dx - 30,
                    top: p.dy - 30,
                    child: IgnorePointer(
                      child: Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.35),
                          border: Border.all(color: Colors.orange, width: 3),
                        ),
                      ),
                    ),
                  ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 24,
            child: IgnorePointer(
              child: Center(
                child: ValueListenableBuilder<String>(
                  valueListenable: caption,
                  builder: (context, text, _) => text.isEmpty
                      ? const SizedBox.shrink()
                      : Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(color: Colors.orange, borderRadius: BorderRadius.circular(20)),
                          child: Text(text,
                              style: const TextStyle(
                                  fontFamily: 'MontserratMedium',
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  decoration: TextDecoration.none)),
                        ),
                ),
              ),
            ),
          ),
        ],
      );
    }, onMounted: () {
      audioPlayerService.emitPlayback(episode: fixtureEpisode());
    });

    // Start paused at 04:10, i.e. in the 04:00 - 04:15 caption.
    await audioPlayerService.seek(position: 250);
    await tester.pump(const Duration(seconds: 1));

    caption.value = 'Paused at 04:10';
    await hold(tester, const Duration(milliseconds: 1500));

    expect(highlighted(tester), contains('04:00 - 04:15'));
    var offset = transcriptScroll(tester).pixels;

    final l = AudioBlocLabels.of(tester);

    // +30s: 04:40, in the 04:30 - 04:45 caption.
    await press(tester, l.fastForward, '+30s');
    expect(highlighted(tester), contains('04:30 - 04:45'));
    expect(transcriptScroll(tester).pixels, greaterThan(offset));
    offset = transcriptScroll(tester).pixels;

    // +30s: 05:10, in the 05:00 - 05:15 caption.
    await press(tester, l.fastForward, '+30s');
    expect(highlighted(tester), contains('05:00 - 05:15'));
    expect(transcriptScroll(tester).pixels, greaterThan(offset));
    offset = transcriptScroll(tester).pixels;

    // -10s: just under 05:00, in the 04:45 - 05:00 caption.
    await press(tester, l.rewind, '-10s');
    expect(highlighted(tester), contains('04:45 - 05:00'));
    expect(transcriptScroll(tester).pixels, lessThan(offset));
    offset = transcriptScroll(tester).pixels;

    // -10s twice more: 04:40 then 04:30, both in the 04:30 - 04:45 caption.
    await press(tester, l.rewind, '-10s');
    await press(tester, l.rewind, '-10s');
    expect(highlighted(tester), contains('04:30 - 04:45'));
    expect(transcriptScroll(tester).pixels, lessThan(offset));

    caption.value = '';
    await hold(tester, const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
  });
}

/// The transport buttons' semantic labels from the app's localisations.
class AudioBlocLabels {
  final String rewind;
  final String fastForward;

  AudioBlocLabels._(this.rewind, this.fastForward);

  static AudioBlocLabels of(WidgetTester tester) {
    final l = L.of(tester.element(find.byType(TranscriptView)))!;

    return AudioBlocLabels._(l.rewind_button_label, l.fast_forward_button_label);
  }
}
