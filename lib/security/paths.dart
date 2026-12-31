import 'package:path/path.dart' as path;

bool isSafeExistingFile(String filePath) {
  if (filePath.trim().isEmpty || filePath.contains('\x00')) {
    return false;
  }
  return path.isAbsolute(filePath);
}

bool isSafeOutputDirectory(String directory) {
  if (directory.trim().isEmpty || directory.contains('\x00')) {
    return false;
  }
  return path.isAbsolute(directory);
}

String safeOutputName(String inputPath, String start, String end) {
  final base = path.basenameWithoutExtension(inputPath).replaceAll(RegExp(r'[^\w.\-]+'), '_');
  final ext = path.extension(inputPath).replaceAll(RegExp(r'[^\w.]'), '');
  final safeStart = start.replaceAll(':', '-');
  final safeEnd = end.replaceAll(':', '-');
  final name = '${base.isEmpty ? 'clip' : base}.$safeStart-$safeEnd$ext';
  return path.basename(name);
}

String formatFfmpegTime(Duration value) {
  final hours = value.inHours.toString().padLeft(2, '0');
  final minutes = value.inMinutes.remainder(60).toString().padLeft(2, '0');
  final seconds = value.inSeconds.remainder(60).toString().padLeft(2, '0');
  final millis = value.inMilliseconds.remainder(1000).toString().padLeft(3, '0');
  return '$hours:$minutes:$seconds.$millis';
}
