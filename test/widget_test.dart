import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:git2dart_example/main.dart';
import 'package:git2dart_example/src/git_workspace_service.dart';

void main() {
  late Directory tempDir;

  setUp(() {
    tempDir = Directory.systemTemp.createTempSync('git2dart_demo_widget_test');
  });

  tearDown(() {
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  testWidgets('shows git2dart demo console dashboard', (tester) async {
    await tester.pumpWidget(
      Git2DartDemoApp(
        workspaceService: GitWorkspaceService(baseDirectory: tempDir),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('git2dart demo console'), findsOneWidget);
    expect(find.text('Local Git'), findsOneWidget);
    expect(find.text('Objects'), findsOneWidget);
    expect(find.text('Remotes'), findsOneWidget);
    expect(find.text('Reset + seed'), findsOneWidget);
    expect(find.byIcon(Icons.memory_outlined), findsOneWidget);
  });

  testWidgets('shows session-only remote auth controls', (tester) async {
    await tester.pumpWidget(
      Git2DartDemoApp(
        workspaceService: GitWorkspaceService(baseDirectory: tempDir),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remotes'));
    await tester.pumpAndSettle();

    expect(find.text('Remote URL'), findsOneWidget);
    expect(find.text('Auth mode'), findsOneWidget);
    expect(find.text('List refs'), findsOneWidget);
    expect(find.text('Clear secrets'), findsOneWidget);
    expect(
      find.text(
        'Secrets stay in memory only and are cleared after remote operations.',
      ),
      findsOneWidget,
    );
  });
}
