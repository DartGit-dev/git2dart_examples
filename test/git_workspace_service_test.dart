import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:git2dart_example/src/git_workspace_service.dart';

void main() {
  late Directory tempDir;
  late GitWorkspaceService service;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('git2dart_demo_test');
    service = GitWorkspaceService(baseDirectory: tempDir);
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  test(
    'resetAndSeed creates repository, feature branch, and local remote',
    () async {
      final result = await service.resetAndSeed();
      final snapshot = result.value;

      expect(snapshot.repoPath, isNotEmpty);
      expect(snapshot.bareRemotePath, isNotEmpty);
      expect(snapshot.headName, 'main');
      expect(snapshot.isClean, true);
      expect(snapshot.branches, contains('main'));
      expect(snapshot.branches, contains('feature/offline-scenarios'));
      expect(snapshot.remotes, contains('local'));
      expect(snapshot.commits, isNotEmpty);
      expect(Directory(snapshot.repoPath).existsSync(), true);
      expect(Directory(snapshot.bareRemotePath).existsSync(), true);
    },
  );

  test(
    'offline status, commit, merge, stash, and reset flows run locally',
    () async {
      await service.resetAndSeed();

      final changed = await service.makeWorkingChanges();
      expect(changed.value.statusEntries, isNotEmpty);

      final committed = await service.stageAndCommit();
      expect(committed.value.isClean, true);
      expect(
        committed.value.commits.first.summary,
        'Commit demo working changes',
      );

      final merged = await service.createBranchAndMerge();
      expect(merged.value.isClean, true);
      expect(
        merged.value.commits.first.summary,
        startsWith('Merge demo/merge-'),
      );

      final stashed = await service.stashChanges();
      expect(stashed.value.isClean, true);

      final reset = await service.hardReset();
      expect(reset.value.isClean, true);
    },
  );

  test('inspectObjects returns object ids and patch text', () async {
    await service.resetAndSeed();
    await service.makeWorkingChanges();

    final result = await service.inspectObjects();

    expect(result.value.fileHash, hasLength(40));
    expect(result.value.blobSha, hasLength(40));
    expect(result.value.headTreeSha, hasLength(40));
    expect(result.value.blobContent, contains('Objects tab'));
    expect(result.value.diffPatch, contains('Working tree edit'));
  });
}
