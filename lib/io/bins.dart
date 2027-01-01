import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

Future<String?> resolveFfmpeg() async {
  if (Platform.isWindows) {
    final cache = await getApplicationCacheDirectory();
    final bundled = path.join(cache.path, 'ffmpeg.exe');
    if (File(bundled).existsSync()) {
      return bundled;
    }
  }

  final command = Platform.isWindows ? 'where' : 'which';
  final name = Platform.isWindows ? 'ffmpeg.exe' : 'ffmpeg';
  try {
    final result = await Process.run(command, [name], runInShell: false);
    if (result.exitCode != 0) {
      return null;
    }
    final line = result.stdout.toString().split(RegExp(r'\r?\n')).first.trim();
    if (line.isEmpty || !path.isAbsolute(line) || !File(line).existsSync()) {
      return null;
    }
    return line;
  } catch (_) {
    return null;
  }
}
