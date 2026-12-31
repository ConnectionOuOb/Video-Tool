import 'package:flutter_test/flutter_test.dart';
import 'package:video_tool/security/paths.dart';

void main() {
  test('ffmpeg timestamps are zero-padded', () {
    expect(formatFfmpegTime(const Duration(seconds: 5)), '00:00:05.000');
    expect(
      formatFfmpegTime(const Duration(hours: 1, minutes: 2, seconds: 3, milliseconds: 4)),
      '01:02:03.004',
    );
  });

  test('output names stay inside the chosen folder', () {
    final name = safeOutputName('/tmp/My Video.mp4', '00:00:01.000', '00:00:05.000');
    expect(name.contains('/'), isFalse);
    expect(name.contains('..'), isFalse);
    expect(name.endsWith('.mp4'), isTrue);
  });

  test('relative paths are rejected', () {
    expect(isSafeExistingFile('video.mp4'), isFalse);
    expect(isSafeOutputDirectory('exports'), isFalse);
    expect(isSafeExistingFile('/tmp/video.mp4'), isTrue);
  });
}
