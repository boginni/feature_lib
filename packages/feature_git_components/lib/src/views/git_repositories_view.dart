import 'dart:async';

import 'package:flutter/material.dart';

import '../components/git_bulk_actions_bar.dart';
import '../components/git_failure_component.dart';
import '../components/git_results_banner_widget.dart';
import '../components/repository_list_component.dart';
import '../components/repository_list_header_component.dart';
import '../controllers/git_repositories_controller.dart';
import '../controllers/git_repositories_store.dart';
import '../entities/commit_option_entity.dart';
import '../entities/git_texts_entity.dart';
import 'git_dialogs_extension.dart';

/// The whole feature as one page: put it in a `Scaffold`, a tab or a panel.
class GitRepositoriesView extends StatefulWidget {
  const GitRepositoriesView({
    super.key,
    required this.controller,
    required this.texts,
    this.extraCommitOptions = const [],
    this.trailingActions = const [],
  });

  final GitRepositoriesController controller;
  final GitTextsEntity texts;
  final List<CommitOptionEntity> extraCommitOptions;
  final List<Widget> trailingActions;

  @override
  State<GitRepositoriesView> createState() => _GitRepositoriesViewState();
}

class _GitRepositoriesViewState extends State<GitRepositoriesView> {
  GitRepositoriesController get controller => widget.controller;

  GitRepositoriesStore get store => controller.store;

  GitTextsEntity get texts => widget.texts;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(controller.init());
    });
  }

  Future<void> onReviewCommits() async {
    final reviewController = controller.commitReviewController;

    unawaited(reviewController.start(store.selectedRepositories));
    await context.showCommitReview(reviewController, texts: texts);
    await controller.refresh();
  }

  Future<void> onCommitWithOneMessage() async {
    final commitController = controller.quickCommitController;

    commitController.start(store.selectedRepositories);
    await context.showQuickCommit(commitController, texts: texts);
    await controller.refresh();
  }

  Future<void> onPush() async {
    final reviewController = controller.pushReviewController;

    unawaited(reviewController.start(store.selectedRepositories));
    await context.showPushReview(reviewController, texts: texts);
    await controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: store,
      builder: (context, child) {
        return switch (store.state) {
          GitRepositoriesStoreInitialState() => const Offstage(),
          GitRepositoriesStoreLoadingState() => const Center(
            child: CircularProgressIndicator(),
          ),
          GitRepositoriesStoreEmptyState() => Center(
            child: Text(texts.noRepositories),
          ),
          GitRepositoriesStoreFailureState(:final failure) =>
            GitFailureComponent(
              failure: failure,
              texts: texts,
              onRetry: controller.reload,
            ),
          GitRepositoriesStoreSuccessState(:final statuses) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (store.selectedPaths.isEmpty)
                RepositoryListHeaderComponent(
                  texts: texts,
                  onSelectAll: controller.selectAll,
                  onRefresh: controller.refresh,
                )
              else
                GitBulkActionsBar(
                  count: store.selectedPaths.length,
                  isBusy: store.isBusy,
                  texts: texts,
                  onClear: controller.clearSelection,
                  onFetch: controller.fetchSelected,
                  onReviewCommits: onReviewCommits,
                  onCommitWithOneMessage: onCommitWithOneMessage,
                  onPush: onPush,
                  extraCommitOptions: widget.extraCommitOptions,
                  trailing: widget.trailingActions,
                ),
              if (store.results.isNotEmpty)
                GitResultsBannerWidget(
                  results: store.results,
                  texts: texts,
                  onDismiss: controller.dismissResults,
                ),
              Expanded(
                child: RepositoryListComponent(
                  statuses: statuses,
                  selectedPaths: store.selectedPaths,
                  texts: texts,
                  onToggleRepository: controller.toggleRepository,
                ),
              ),
            ],
          ),
        };
      },
    );
  }
}
