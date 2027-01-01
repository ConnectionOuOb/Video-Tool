import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:video_tool/security/paths.dart';

void main() {
  test('exported clip duration matches end minus start', () async {
    final ffmpeg = _which('ffmpeg');
    final ffprobe = _which('ffprobe');
    if (ffmpeg == null || ffprobe == null) {
      markTestSkipped('ffmpeg/ffprobe not on PATH');
      return;
    }

    final dir = Directory.systemTemp.createTempSync('video-tool-ffmpeg');
    addTearDown(() => dir.deleteSync(recursive: true));
    final source = '${dir.path}/source.mp4';
    final output = '${dir.path}/clip.mp4';

    final created = await Process.run(ffmpeg, [
      '-y',
      '-f',
      'lavfi',
      '-i',
      'testsrc=duration=12:size=320x240:rate=25',
      '-c:v',
      'libx264',
      '-pix_fmt',
      'yuv420p',
      source,
    ]);
    expect(created.exitCode, 0, reason: created.stderr.toString());

    final args = buildClipArguments(
      inputPath: source,
      outputPath: output,
      start: const Duration(seconds: 3),
      end: const Duration(seconds: 7),
    );
    final clipped = await Process.run(ffmpeg, args);
    expect(clipped.exitCode, 0, reason: clipped.stderr.toString());

    final probed = await Process.run(ffprobe, [
      '-v',
      'error',
      '-show_entries',
      'format=duration',
      '-of',
      'default=nw=1:nk=1',
      output,
    ]);
    final duration = double.parse(probed.stdout.toString().trim());
    expect(duration, greaterThan(3.5));
    expect(duration, lessThan(5.0));
  });
}

String? _which(String name) {
  final pathEnv = Platform.environment['PATH'] ?? '';
  for (final dir in pathEnv.split(':')) {
    final candidate = '$dir/$name';
    if (File(candidate).existsSync()) {
      return candidate;
    }
  }
  return null;
}
