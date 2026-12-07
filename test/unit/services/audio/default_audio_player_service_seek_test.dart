// Copyright 2020 Ben Hills and the project contributors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:anytime/repository/repository.dart';
import 'package:anytime/services/audio/default_audio_player_service.dart';
import 'package:anytime/services/podcast/podcast_service.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../mocks/fake_audio_handler.dart';
import '../../mocks/mock_settings_service.dart';

class _StubRepository implements Repository {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

class _StubPodcastService implements PodcastService {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

void main() {
  late FakeAudioHandler handler;
  late DefaultAudioPlayerService service;

  setUp(() {
    handler = FakeAudioHandler(
      position: const Duration(minutes: 4, seconds: 10),
      duration: const Duration(minutes: 30),
    );
    service = DefaultAudioPlayerService.withAudioHandler(
      repository: _StubRepository(),
      settingsService: MockSettingsService(),
      podcastService: _StubPodcastService(),
      audioHandler: handler,
    );
  });

  Future<Duration> nextPosition(Future<void> Function() action) async {
    final next = service.playPosition.skip(service.playPosition.hasValue ? 1 : 0).first;
    await action();
    return (await next).position;
  }

  group('while paused, transport buttons broadcast the new position', () {
    test('rewind', () async {
      final position = await nextPosition(service.rewind);

      expect(handler.seeks, [const Duration(minutes: 4, seconds: 10) - const Duration(milliseconds: 10001)]);
      expect(position, handler.seeks.single);
      expect(service.playPosition.value.position, handler.position);
      // Once the seek lands, the paused position is settled (not buffering).
      expect(service.playPosition.value.buffering, isFalse);
    });

    test('fast forward', () async {
      final position = await nextPosition(service.fastForward);

      expect(handler.seeks, [const Duration(minutes: 4, seconds: 40)]);
      expect(position, const Duration(minutes: 4, seconds: 40));
    });

    test('fast forward clamps to the end', () async {
      await handler.seek(const Duration(minutes: 29, seconds: 50));
      handler.seeks.clear();

      final position = await nextPosition(service.fastForward);

      expect(handler.seeks, [const Duration(minutes: 30)]);
      expect(position, const Duration(minutes: 30));
      expect(service.playPosition.value.position, const Duration(minutes: 30));
    });

    test('an unknown (zero) duration does not clamp seeks', () async {
      handler.mediaItem.add(handler.mediaItem.value!.copyWith(duration: Duration.zero));

      final position = await nextPosition(service.fastForward);

      expect(handler.seeks, [const Duration(minutes: 4, seconds: 40)]);
      expect(position, const Duration(minutes: 4, seconds: 40));
    });

    test('rewind clamps to the start', () async {
      await handler.seek(const Duration(seconds: 4));
      handler.seeks.clear();

      final position = await nextPosition(service.rewind);

      expect(handler.seeks, [Duration.zero]);
      expect(position, Duration.zero);
    });

    test('rewind at the start does nothing', () async {
      await handler.seek(Duration.zero);
      handler.seeks.clear();

      await service.rewind();

      expect(handler.seeks, isEmpty);
      expect(service.playPosition.hasValue, isFalse);
    });

    test('seek (scrub) still broadcasts the new position', () async {
      final position = await nextPosition(() => service.seek(position: 600));

      expect(handler.seeks, [const Duration(minutes: 10)]);
      expect(position, const Duration(minutes: 10));
    });
  });
}
