## 1.4.12

- Skipping forward or back while paused now updates the transcript
  position and progress bar right away.
- Skipping past the end of an episode no longer seeks beyond its
  length.

## 1.4.11

- Long questions in Ask AI now wrap onto several lines instead of
  scrolling sideways out of view.
- Switching away from the Ask AI tab in the player now hides the
  keyboard.

## 1.4.10

- Fix the player screen opened from a podcast page being drawn under
  the status bar, which hid the playback controls.

## 1.4.9

- Ask AI no longer answers with canned demo replies when no AI provider
  is set up. It now shows a prompt with a button to add an API key, and
  the chat appears once a key is set.

## 1.4.8

- Redesign the podcast page: the artwork is now a compact header beside
  the title and publisher, so the episode list starts much higher up
  the screen.
- Keep the mini player and the bottom navigation bar visible while
  browsing a podcast; tapping a bottom tab from a podcast switches to
  it and closes the page.
- The podcast title fades into the toolbar once the header scrolls out
  of view, and the bulk selection action bar sits above the player and
  bottom bar.

## 1.4.7

- Keep the status bar visible on the podcast page. On Android 15+ the
  artwork was drawn behind the status bar icons and hid them; the
  status bar is now an opaque band above the artwork.
- Show the full podcast poster in the details header instead of
  cropping the top and bottom; the banner is sized to the screen width
  so square artwork fits exactly.

## 1.4.6

- Long-press an episode on the podcast page to enter multi-select; tap
  episodes to grow the selection, or select all from the app bar.
- Bulk actions for the selected episodes: mark played/unplayed (with
  undo), download, add to the Up Next queue and delete downloads.
- Entering selection keeps the page layout stable - only the app bar
  controls, tile check badges and the bottom action bar change.
- Cancel the delayed artwork placeholder timer when it is disposed.

## 1.4.5

- Ask AI now answers questions the episode transcript does not cover,
  briefly noting that the episode does not cover them.

## 1.4.4

- Add a draggable playhead with a timecode bubble to both mini players.
- The transcript now highlights the caption at the dragged timecode and
  follows the drag live, centred in the viewport with natural clamps at the
  start and end of the transcript.
- Releasing the playhead applies the seek without any extra movement; normal
  playback keeps the gentle animated transcript follow.
- Long transcripts measure their row layout incrementally so opening a very
  long episode does not stall the UI.

## 1.4.3

- Add Ask AI tab for the playing episode with markdown replies and tappable timecodes.
- Add OpenAI compatible provider settings for AI chat.

## 1.4.2

- Add support for ID3 text chapters.
- Fix auto display now playing option when using a screen reader.
- Hide podcast description expand/collapse button from semantic tree.

## 1.4.1

- Support for Turkish language (thank you @sipahi63).
- Fix lag issue on position slider when dragging position.
- Fix incorrect chapter being highlighted in chapter selector when timestamp not within a defined chapter.

## 1.4.0

- Support for automatic background updating of the library.
- Unplayed and new episode indicators and library sorting available via Layout panel.
- Play latest/play next unplayed episode shortcuts in the library view.
- Up Next queue available from menu bar.
- Accessibility fixes & improvements.
- Bug fixes.

## 1.3.14

- Support for Russian language (thank you @yurtpage).
- Support for Vietnamese language (thank you @daoductrung).
- Support for Galicia language (thank you @xmgz).
- Improve RSS checking efficiency by checking modified-date in header where possible.
- Bug fixes.
- Accessibility fixes & improvements.

## 1.3.13

- Add support for Dutch language (thank you Raphael Gout).
- Fix layout issues with edge-to-edge on Android 15+.

## 1.3.12

- Add continuous play option.
- HTML within notes now selectable for copy/pasting.
- Add support for Spanish language (thank you Paco).
- Add support for VTT transcripts.
- Add support for podcast and episode sharing.

## 1.3.11

- Fix double read issue with some buttons when using VoiceOver.
- Add visual indicator to sleep timer control to show if it is currently running.
- Improve semantic labels for sleep timer and speed controls to read out current value.
- Added option to delete downloaded episode once played (@mrkrash).

## 1.3.10

- Episode search

## 1.3.9

- Improved accessibility
- Better support for AirPods and Bluetooth earphones/headphones
- Speed selector max speed now uses 0.1 increments
- Bug Fixes
- Fixed episode sort issue

## 1.3.8

- Added episode sort option.
- Added link to podcast website in episodes page.
- Added manual podcast refresh option in episodes page.
- Translated into Italian (thank you [@mrkrash](https://github.com/mrkrash)).
- Added TRANSLATION.md guide.
- Fixed iOS swipe to go back transition.
- Improved speed of 'mark all episodes played' option.
- Fixed accessibility issues with settings page and layout selector.

## 1.3.7

- Added episode filter.
- Improve transcript responsiveness & speaker matching.

## 1.3.0

- Add support for PC2.0 Transcripts (where available).
- Add support for PC2.0 Person tag.
- Add categories to Discovery tab.
- Update dependencies.
- Bug fixes & UI improvements.

## 1.2.3

- Migrate to Flutter v3.3.7.
- Default to dark theme.

## 1.2.2

- Improve Let's Encrypt fix for Android 7.1.1 and below.
- Podcast description is now fixed to a few lines. Longer descriptions are expandable.
- Update dependencies.
- Bug fixes.

## 1.2.1

- Improve position slider on iOS.
- Update dependencies.
- Bug fixes.

## 1.2.0

- Add queue support.
- Add grid layout view to podcast, discovery and search pages.
- Bug fixes.

## 1.1.0+62

- Re-work the speed selector control to make it easier to use and add additional audio effects (
  Android only).
- Fix Let's Encrypt CA certificate issue on Android versions 7 and below.
- Upgrade Gradle to 7.0.3.

## 0.5.0

- Upgrade dependencies for Flutter 2.
- Re-work the image routines to improve caching, reduce the number of cached images and improve
  performance.
- Add option to manually add RSS feed.
- Refreshing a podcast will now update existing podcast and episode details as appropriate.
- Change pull-to-refresh; now simpler, faster and the 'standard implementation'. Fixed issue with
  pull to refresh where it wasn't possible to 'pull' if the window did not need to scroll.
- Combined episode and chapter events into single event and improved chapter widget.
- Charts are now cached only for 30 mins rather than indefinitely.

## 0.4.2

- State bug fixes

## 0.4.1

- Dynamically size text on NowPlaying screen.

## 0.4.0

- Add support for searching via PodcastIndex (Beta).
- Add support for podcast funding tag.
- Add support for podcast chapters.

## 0.1.4

- Add playback speed control.
- Add show notes page.

## 0.1.3

- Add dark mode support.
- Improve animations.

## 0.1.2

- Improve accuracy of rewind and fast-forward.

## 0.1.1

- Breaking change: New settings page. User can switch between using internal storage or SD card. If
  you have episodes already downloaded to an SD Card, you must go in to setting and switch on SD
  Card storage.
- iTunes season and epiosde tags will be used as part of the filename when available. This fixes an
  issue whereby the episode filename is always the same. By using season and/or episode the filename
  can be made unique.
