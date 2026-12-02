// TEST BRANCH ONLY. Reads test switches from the process environment and from
// <app tmp>/lang_test.txt (KEY=VALUE lines) that the CI script writes into the
// simulator app container before each launch.
import 'dart:io';

Map<String, String> testConfig() {
  final m = <String, String>{...Platform.environment};
  try {
    final f = File('${Directory.systemTemp.path}/lang_test.txt');
    if (f.existsSync()) {
      for (final line in f.readAsLinesSync()) {
        final i = line.indexOf('=');
        if (i > 0) m[line.substring(0, i).trim()] = line.substring(i + 1).trim();
      }
    }
  } catch (_) {}
  return m;
}
