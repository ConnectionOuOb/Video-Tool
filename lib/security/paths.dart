import 'dart:io';

import 'package:path/path.dart' as path;

bool isSafeExistingFile(String filePath) {
  if (filePath.trim().isEmpty || filePath.contains('\x00')) {
    return false;
  }
  if (!path.isAbsolute(filePath)) {
    return false;
  }
  final normalized = path.normalize(filePath);
  return path.isAbsolute(normalized);
}

bool isSafeOutputDirectory(String directory) {
  if (directory.trim().isEmpty || directory.contains('\x00')) {
    return false;
  }
  if (!path.isAbsolute(directory)) {
    return false;
  }
  final normalized = path.normalize(directory);
  return path.isAbsolute(normalized);
}

String safeOutputName(String inputPath, String start, String end) {
  final base = path.basenameWithoutExtension(inputPath).replaceAll(RegExp(r'[^\w.\-]+'), '_');
  final ext = path.extension(inputPath).replaceAll(RegExp(r'[^\w.]'), '');
  final safeStart = start.replaceAll(':', '-');
  final safeEnd = end.replaceAll(':', '-');
  final name = '${base.isEmpty ? 'clip' : base}.$safeStart-$safeEnd$ext';
  return path.basename(name);
}

String uniqueOutputPath(String directory, String fileName) {
  final safeName = path.basename(fileName);
  var candidate = path.join(directory, safeName);
  if (!File(candidate).existsSync()) {
    return candidate;
  }
  final stem = path.basenameWithoutExtension(safeName);
  final ext = path.extension(safeName);
  var index = 2;
  while (true) {
    candidate = path.join(directory, '$stem-$index$ext');
    if (!File(candidate).existsSync()) {
      return candidate;
    }
    index += 1;
  }
}

String formatFfmpegTime(Duration value) {
  final safe = value.isNegative ? Duration.zero : value;
  final hours = safe.inHours.toString().padLeft(2, '0');
  final minutes = safe.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
  final millis = safe.inMilliseconds.remainder(1000).toString().padLeft(3, '0');
  return '$hours:$minutes:$seconds.$millis';
}

String? validateClipRange(Duration start, Duration end, {Duration? mediaDuration}) {
  if (start.isNegative || end.isNegative) {
    return 'invalid_range';
  }
  if (end <= start) {
    return 'invalid_range';
  }
  if (end - start < const Duration(milliseconds: 1)) {
    return 'invalid_range';
  }
  if (mediaDuration != null && mediaDuration > Duration.zero && start >= mediaDuration) {
    return 'invalid_range';
  }
  return null;
}

List<String> buildClipArguments({
  required String inputPath,
  required String outputPath,
  required Duration start,
  required Duration end,
}) {
  final duration = end - start;
  return <String>[
    '-n',
    '-ss',
    formatFfmpegTime(start),
    '-copyts',
    '-i',
    inputPath,
    '-t',
    formatFfmpegTime(duration),
    '-c',
    'copy',
    outputPath,
  ];
}
