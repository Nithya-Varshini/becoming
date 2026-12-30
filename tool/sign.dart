// Signs the file that GitHub built, with the upload key on this computer:
// dart tool/sign.dart path/to/app-unsigned.aab
//
// The result is app-release.aab, in the same folder. Upload that one.
import 'dart:io';

Future<void> main(List<String> arguments) async {
  final keyFile = File('android/key.properties');
  if (arguments.length != 1 || !File(arguments.single).existsSync()) {
    _stop('Give the file to sign: dart tool/sign.dart app-unsigned.aab');
  }
  if (!keyFile.existsSync()) _stop('android/key.properties is missing.');

  final key = {
    for (final line in keyFile.readAsLinesSync())
      if (line.contains('='))
        line.substring(0, line.indexOf('=')).trim():
            line.substring(line.indexOf('=') + 1).trim(),
  };
  final output = '${File(arguments.single).parent.path}/app-release.aab';

  // The passwords go through the environment, so no list of processes shows them.
  final result = await Process.run(
    'jarsigner',
    [
      '-keystore', key['storeFile']!,
      '-storepass:env', 'BECOMING_STORE',
      '-keypass:env', 'BECOMING_KEY',
      '-sigalg', 'SHA256withRSA',
      '-digestalg', 'SHA-256',
      '-signedjar', output,
      arguments.single,
      key['keyAlias']!,
    ],
    environment: {
      'BECOMING_STORE': key['storePassword']!,
      'BECOMING_KEY': key['keyPassword']!,
    },
  );
  if (result.exitCode != 0) _stop('${result.stdout}${result.stderr}');
  stdout.writeln('Signed: $output');
}

Never _stop(String message) {
  stderr.writeln(message);
  exit(1);
}
