import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_tool/object.dart';
import 'package:video_tool/security/paths.dart';

void main() {
  test('ffmpeg timestamps are zero-padded', () {
    expect(formatFfmpegTime(const Duration(seconds: 5)), '00:00:05.000');
    expect(
      formatFfmpegTime(const Duration(hours: 1, minutes: 2, seconds: 3, milliseconds: 4)),
      '01:02:03.004',
    );
    expect(
      formatFfmpegTime(const Duration(hours: 100, minutes: 0, seconds: 0)),
      '100:00:00.000',
    );
  });

  test('negative timestamps format as zero', () {
    expect(formatFfmpegTime(const Duration(seconds: -5)), '00:00:00.000');
  });

  test('clip range rejects inverted, zero, and negative durations', () {
    expect(validateClipRange(const Duration(seconds: 5), const Duration(seconds: 5)), 'invalid_range');
    expect(validateClipRange(const Duration(seconds: 8), const Duration(seconds: 3)), 'invalid_range');
    expect(validateClipRange(const Duration(seconds: -1), const Duration(seconds: 3)), 'invalid_range');
    expect(
      validateClipRange(const Duration(seconds: 1), const Duration(seconds: 4)),
      isNull,
    );
  });

  test('clip arguments use input seek plus duration, not mixed -to', () {
    final args = buildClipArguments(
      inputPath: '/tmp/My Video.mp4',
      outputPath: '/tmp/out.mp4',
      start: const Duration(seconds: 3),
      end: const Duration(seconds: 7),
    );
    expect(args, containsAllInOrder(['-ss', '00:00:03.000', '-copyts', '-i', '/tmp/My Video.mp4', '-t', '00:00:04.000']));
    expect(args.contains('-to'), isFalse);
    expect(args.contains('-y'), isFalse);
    expect(args.contains('-n'), isTrue);
  });

  test('output names stay inside the chosen folder', () {
    final name = safeOutputName('/tmp/My Video.mp4', '00:00:01.000', '00:00:05.000');
    expect(name.contains('/'), isFalse);
    expect(name.contains('..'), isFalse);
    expect(name.endsWith('.mp4'), isTrue);
  });

  test('special characters in file names are sanitized', () {
    final name = safeOutputName('/tmp/My Video & clip!.mkv', '00:00:01.000', '00:00:02.000');
    expect(name.contains('&'), isFalse);
    expect(name.contains('!'), isFalse);
    expect(name.contains(' '), isFalse);
  });

  test('relative paths are rejected', () {
    expect(isSafeExistingFile('video.mp4'), isFalse);
    expect(isSafeOutputDirectory('exports'), isFalse);
    expect(isSafeExistingFile('/tmp/video.mp4'), isTrue);
    expect(isSafeExistingFile('/tmp/video.mp4\x00.exe'), isFalse);
  });

  test('unique output path does not reuse an existing file', () {
    final dir = Directory.systemTemp.createTempSync('video-tool-unique');
    addTearDown(() => dir.deleteSync(recursive: true));
    final first = File('${dir.path}/clip.mp4')..writeAsStringSync('a');
    expect(first.existsSync(), isTrue);
    final next = uniqueOutputPath(dir.path, 'clip.mp4');
    expect(next.endsWith('clip-2.mp4'), isTrue);
    expect(File(next).existsSync(), isFalse);
  });

  test('section init clamps to media duration and stays exportable', () {
    final section = VideoSection.init(
      const Duration(seconds: 9),
      mediaDuration: const Duration(seconds: 10),
    );
    expect(section.end, const Duration(seconds: 10));
    expect(section.isValid, isTrue);
  });
}
