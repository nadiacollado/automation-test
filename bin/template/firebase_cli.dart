import 'dart:io';
import 'dart:math';
import '../utils/terminal_utils.dart';

class FirebaseCli {
  Future<bool> _isFirebaseCliAuthenticated() async {
    final ProcessResult result = await Process.run('firebase', <String>['login:list']);

    return result.exitCode == 0 && result.stdout.toString().contains('@');
  }

  Future<void> setupFirebaseProjects(String repoName, TermUtils term) async {
    final List<String> environments = <String>['dev', 'qa', 'prod'];
    final Random random = Random();

    if (!(await _isFirebaseCliAuthenticated())) {
      term.exitWithError('Firebase CLI is not authenticated. Run `firebase login` and try again.');
    }

    for (final String env in environments) {
      String projectName = '$repoName-$env';
      bool created = false;
      int attempt = 0;

      while (!created && attempt < 5) {
        if (attempt > 0) {
          projectName = '$repoName-$env-${random.nextInt(10000)}';
        }
        term.tPrint(FontCodes.normal, 'Attempting to create Firebase project: $projectName');
        final ProcessResult result = await Process.run(
          'firebase',
          <String>['projects:create', projectName],
        );
        if (result.exitCode == 0) {
          term.tPrint(FontCodes.green, 'Successfully created Firebase project: $projectName');
          created = true;
        } else {
          if (result.stderr.toString().contains('Creating Google Cloud Platform project')) {
            term.tPrint(
              FontCodes.red,
              'Firebase project ID already exists. Generating a new one...',
            );
            attempt++;
          } else {
            term.exitWithError('Failed to create Firebase project $projectName: ${result.stderr}');
          }
        }
      }
      if (!created) {
        term.exitWithError(
          'Failed to create a unique Firebase project ID for $repoName-$env after multiple attempts.',
        );
      }
    }
  }
}
