import 'dart:async';
import 'dart:convert';
import 'dart:io';

class ProcessJob {
  Process? _process;

  Future<ProcessResult> run(
    String executable,
    List<String> arguments, {
    Duration timeout = const Duration(minutes: 10),
  }) async {
    _process = await Process.start(executable, arguments, runInShell: false);
    final stdoutFuture = _process!.stdout.transform(utf8.decoder).join();
    final stderrFuture = _process!.stderr.transform(utf8.decoder).join();
    try {
      final code = await _process!.exitCode.timeout(
        timeout,
        onTimeout: () {
          _process?.kill(ProcessSignal.sigkill);
          return -1;
        },
      );
      return ProcessResult(_process!.pid, code, await stdoutFuture, await stderrFuture);
    } finally {
      _process = null;
    }
  }

  void cancel() {
    _process?.kill(ProcessSignal.sigkill);
  }
}
