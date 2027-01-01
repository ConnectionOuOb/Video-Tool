import 'dart:io';
import 'package:path/path.dart' as path;

import '../security/paths.dart';
import 'bins.dart';
import 'process_job.dart';

bool _clipBusy = false;
ProcessJob? _activeJob;

bool get clipInProgress => _clipBusy;

void cancelActiveClip() {
  _activeJob?.cancel();
}

Future<String> clipVideo(
  String inputPath,
  String dirOutput,
  Duration start,
  Duration end, {
  Duration? mediaDuration,
}) async {
  if (_clipBusy) {
    return 'busy';
  }
  if (!isSafeExistingFile(inputPath) || !File(inputPath).existsSync()) {
    return 'invalid_input';
  }
  if (!isSafeOutputDirectory(dirOutput) || !Directory(dirOutput).existsSync()) {
    return 'invalid_output';
  }
  final rangeError = validateClipRange(start, end, mediaDuration: mediaDuration);
  if (rangeError != null) {
    return rangeError;
  }

  final ffmpeg = await resolveFfmpeg();
  if (ffmpeg == null) {
    return 'missing_ffmpeg';
  }

  final startText = formatFfmpegTime(start);
  final endText = formatFfmpegTime(end);
  final outputName = safeOutputName(inputPath, startText, endText);
  final outputPath = uniqueOutputPath(dirOutput, outputName);
  if (!path.isWithin(path.normalize(dirOutput), path.normalize(outputPath))) {
    return 'invalid_output';
  }

  final args = buildClipArguments(
    inputPath: inputPath,
    outputPath: outputPath,
    start: start,
    end: end,
  );

  _clipBusy = true;
  _activeJob = ProcessJob();
  try {
    final timeout = Duration(
      seconds: (end - start).inSeconds * 4 + 30,
    );
    final result = await _activeJob!.run(ffmpeg, args, timeout: timeout);
    if (result.exitCode != 0) {
      if (File(outputPath).existsSync() && File(outputPath).lengthSync() == 0) {
        File(outputPath).deleteSync();
      }
      return result.exitCode == -1 ? 'timeout' : 'export_failed';
    }
    if (!File(outputPath).existsSync() || File(outputPath).lengthSync() == 0) {
      return 'export_failed';
    }
    return '';
  } catch (_) {
    return 'export_failed';
  } finally {
    _clipBusy = false;
    _activeJob = null;
  }
}
