import 'dart:io';
import 'dart:math';

import 'package:args/args.dart';

import '../utils/general_utils.dart';
import '../utils/terminal_utils.dart';
import 'firebase_cli.dart';
import 'folder_mover.dart';
import 'github_cli.dart';
import 'github_cli_api.dart';
import 'string_replacer.dart';

void main(List<String> args) async {
  exitCode = 0;
  final TermUtils term = TermUtils();
  final ArgParser argParser = ArgParser()..addOption('app-name', abbr: 'n');
  final ArgResults argResults = argParser.parse(args);
  final GithubCli githubCli = GithubCli();
  final FirebaseCli firebaseCli = FirebaseCli();

  _setupIntroduction(term);

  await githubCli.confirmGitHubUser();
  await githubCli.confirmOrganization();

  String appName = argResults['app-name'] as String? ?? '';
  if (appName == '') {
    appName = term.tPrintInputUntilNotEmpty(
      'Enter your new app name in title case (e.g. Flutter Starter Kit): ',
    );
  }
  githubCli.repoName = toKebabCase(appName);

  if (await githubCli.doesRepositoryExist(Repo.frontEnd)) {
    term.exitWithError('Frontend repository name already exists.');
  }

  if (await githubCli.doesRepositoryExist(Repo.backEnd)) {
    term.exitWithError('Backend repository name already exists.');
  }

  await firebaseCli.setupFirebaseProjects(githubCli.repoName, term);

  final StringReplacer replacer = StringReplacer();
  await replacer.updateAppName(appName);

  final FolderMover folderMover = FolderMover();
  await folderMover.move('workflows', '../../.github/workflows');

  await githubCli.createRepository(Repo.frontEnd);

  final GithubCliApi githubApi = GithubCliApi();
  await githubApi.createDevQaProdEnvironments(
    githubCli.validatedFrontEndRepoFullName,
  );

  String backendRootDir;

  try {
    backendRootDir = await githubCli.cloneBackendRepo();
  } catch (e) {
    term.exitWithError('Failed to clone backend repository.');
  }

  await githubCli.createRepository(Repo.backEnd, rootDir: backendRootDir);
}

void _setupIntroduction(TermUtils term) {
  term.tNewLine();

  term.tPrint(
    FontCodes.green,
    'Welcome to the Flutter Starter Kit setup script!',
  );
  term.tNewLine();

  term.tPrint(
    FontCodes.normal,
    'This script will help you setup your new Flutter project with the Flutter Starter Kit template.',
  );
  term.tNewLine();

  term.tPrint(
    FontCodes.normal,
    'You must have the Github CLI and the Firebase CLI installed to use this script.',
  );

  term.tNewLine();
}
