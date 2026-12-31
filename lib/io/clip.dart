import 'dart:io';
import 'package:path/path.dart' as path;

import '../security/paths.dart';
import 'bins.dart';

Future<String> clipVideo(
  String inputPath,
  String dirOutput,
  Duration start,
  Duration end,
) async {
  if (!isSafeExistingFile(inputPath) || !File(inputPath).existsSync()) {
    return 'invalid_input';
  }
  if (!isSafeOutputDirectory(dirOutput) || !Directory(dirOutput).existsSync()) {
    return 'invalid_output';
  }
  if (end <= start) {
    return 'invalid_range';
  }

  final ffmpeg = await resolveFfmpeg();
  if (ffmpeg == null) {
    return 'missing_ffmpeg';
  }

  final startText = formatFfmpegTime(start);
  final endText = formatFfmpegTime(end);
  final outputName = safeOutputName(inputPath, startText, endText);
  final outputPath = path.join(dirOutput, outputName);
  if (!path.isWithin(dirOutput, outputPath)) {
    return 'invalid_output';
  }

  final args = <String>[
    '-y',
    '-ss',
    startText,
    '-to',
    endText,
    '-i',
    inputPath,
    '-c',
    'copy',
    outputPath,
  ];

  try {
    final result = await Process.run(ffmpeg, args);
    if (result.exitCode != 0) {
      return result.stderr.toString();
    }
    return '';
  } catch (e) {
    return e.toString();
  }
}
