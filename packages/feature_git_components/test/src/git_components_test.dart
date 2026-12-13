import 'package:error_handler_with_result/error_handler_with_result.dart';
import 'package:feature_git/feature_git.dart';
import 'package:feature_git_components/feature_git_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_git_operations_repository.dart';
import '../fakes/fake_git_texts.dart';

const _app = GitRepositoryEntity(name: 'app', path: '/code/app');
const _lib = GitRepositoryEntity(name: 'lib', path: '/code/lib');

const _unpushedApp = UnpushedCommitsEntity(
  repository: _app,
  workingTree: WorkingTreeEntity(branch: 'main', hasUpstream: true, ahead: 2),
  remoteName: 'origin',
  commitCount: 2,
  commits: [CommitEntity(hash: 'abc1234', subject: 'Fix the tuner')],
);
const _unpushedLib = UnpushedCommitsEntity(
  repository: _lib,
  workingTree: WorkingTreeEntity(branch: 'next'),
  remoteName: 'origin',
  commitCount: 1,
  commits: [CommitEntity(hash: 'def5678', subject: 'Add the metronome')],
);

void main() {
  late FakeGitOperationsRepository repository;

  setUp(() {
    repository = FakeGitOperationsRepository()
      ..statuses = const [
        RepositoryStatusEntity(
          repository: _app,
          workingTree: WorkingTreeEntity(branch: 'main', ahead: 2),
        ),
        RepositoryStatusEntity(repository: _lib),
      ]
      ..unpushed = const [_unpushedApp, _unpushedLib];
  });

  Future<void> pump(WidgetTester tester, Widget child) async {
    tester.view
      ..physicalSize = const Size(1000, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: child)));
    await tester.pumpAndSettle();
  }

  GitRepositoriesController createPageController(
    List<GitRepositoryEntity> repositories,
  ) => GitRepositoriesController(
    repository,
    repositories: repositories,
    store: GitRepositoriesStore(),
    commitReviewController: CommitReviewController(
      repository,
      store: CommitReviewStore(),
    ),
    quickCommitController: QuickCommitController(
      repository,
      store: QuickCommitStore(),
    ),
    pushReviewController: PushReviewController(
      repository,
      store: PushReviewStore(),
    ),
  );

  testWidgets(
    'given the ready page when pushing the selection then only what is still checked is pushed',
    (tester) async {
      await pump(
        tester,
        GitRepositoriesView(
          controller: createPageController(const [_app, _lib]),
          texts: fakeGitTexts,
        ),
      );
      await tester.tap(find.text('select all'));
      await tester.pump();
      await tester.tap(find.byTooltip('push'));
      await tester.pumpAndSettle();

      expect(find.text('Fix the tuner'), findsOneWidget);
      expect(find.text('1 more commits'), findsOneWidget);
      expect(find.textContaining('publishes to origin'), findsOneWidget);
      expect(find.text('push 2 repositories'), findsOneWidget);

      await tester.tap(find.text('lib · next'));
      await tester.pump();
      repository.unpushed = const [
        UnpushedCommitsEntity(repository: _app),
        _unpushedLib,
      ];
      await tester.tap(find.text('push 1 repositories'));
      await tester.pumpAndSettle();

      expect(repository.pushed, [_app]);
      expect(find.byType(GitActionResultTile), findsOneWidget);
    },
  );

  testWidgets(
    'given the ready page without repositories when opened then it says so',
    (tester) async {
      await pump(
        tester,
        GitRepositoriesView(
          controller: createPageController(const []),
          texts: fakeGitTexts,
        ),
      );

      expect(find.text('no repositories'), findsOneWidget);
    },
  );

  testWidgets(
    'given one message when committing then every repository gets it',
    (tester) async {
      final store = QuickCommitStore();
      final controller = QuickCommitController(repository, store: store);

      controller.start(const [_app, _lib]);
      await pump(
        tester,
        QuickCommitDialog(
          store: store,
          texts: fakeGitTexts,
          onCommit: controller.commit,
        ),
      );
      await tester.tap(find.text('commit'));
      await tester.pump();

      expect(find.text('message cannot be empty'), findsOneWidget);
      expect(repository.commits, isEmpty);

      await tester.enterText(find.byType(TextFormField), 'Bump deps');
      await tester.tap(find.text('commit'));
      await tester.pumpAndSettle();

      expect(
        [
          for (final commit in repository.commits)
            '${commit.repository.name}: ${commit.message}',
        ],
        ['app: Bump deps', 'lib: Bump deps'],
      );
      expect(find.byType(GitActionResultTile), findsNWidgets(2));
    },
  );

  testWidgets(
    'given a review on its own when one commit fails then its message is kept',
    (tester) async {
      const tree = WorkingTreeEntity(
        branch: 'main',
        files: [WorkingTreeFileEntity(path: 'a.txt', status: '??')],
      );

      repository
        ..failingPaths = {_lib.path}
        ..changes = const [
          RepositoryChangesEntity(repository: _app, workingTree: tree),
          RepositoryChangesEntity(repository: _lib, workingTree: tree),
        ];

      final store = CommitReviewStore();
      final controller = CommitReviewController(repository, store: store);

      await controller.start(const [_app, _lib]);
      await pump(
        tester,
        CommitReviewComponent(
          store: store,
          texts: fakeGitTexts,
          onToggleFile: controller.toggleFile,
          onCommit: controller.commit,
          onRetry: controller.load,
        ),
      );

      expect(find.text('a.txt'), findsNWidgets(2));

      await tester.enterText(find.byType(TextField).first, 'One');
      await tester.enterText(find.byType(TextField).last, 'Two');
      await tester.tap(find.text('commit with a message'));
      await tester.pumpAndSettle();

      expect(store.messageControllerOf(_app).text, isEmpty);
      expect(store.messageControllerOf(_lib).text, 'Two');
    },
  );

  test(
    'given a failure when loading what to push then the store keeps it and it is thrown',
    () async {
      repository.failure = const UnknownFailure('no git', StackTrace.empty);

      final store = PushReviewStore();
      final controller = PushReviewController(repository, store: store);

      await expectLater(
        controller.start(const [_app]),
        throwsA(isA<UnknownFailure>()),
      );
      expect(store.state, isA<PushReviewStoreFailureState>());
      expect(store.repositoriesToPush, isEmpty);
    },
  );
}
