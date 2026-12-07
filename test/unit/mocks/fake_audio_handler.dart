// Copyright 2020 Ben Hills and the project contributors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:audio_service/audio_service.dart';

/// Stands in for the platform audio handler: holds a paused (or playing)
/// position and applies seeks to it, reporting them through [playbackState]
/// the way the real handler does once the player lands a seek.
class FakeAudioHandler extends BaseAudioHandler with SeekHandler {
  final List<Duration> seeks = [];

  FakeAudioHandler({
    required Duration position,
    required Duration duration,
    bool playing = false,
  }) {
    mediaItem.add(MediaItem(id: 'episode', title: 'Episode', duration: duration));
    playbackState.add(PlaybackState(
      processingState: AudioProcessingState.ready,
      playing: playing,
      updatePosition: position,
    ));
  }

  Duration get position => playbackState.value.position;

  @override
  Future<void> seek(Duration position) async {
    seeks.add(position);
    playbackState.add(playbackState.value.copyWith(updatePosition: position));
  }
}
