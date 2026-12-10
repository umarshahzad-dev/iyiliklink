import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/task_model.dart';
import 'app_providers.dart';

class TaskFeedState {
  final List<TaskModel> tasks;
  final bool hasMore;
  final bool isLoading;
  final DocumentSnapshot? lastVisibleDocument;

  TaskFeedState({
    required this.tasks,
    required this.hasMore,
    required this.isLoading,
    this.lastVisibleDocument,
  });

  TaskFeedState copyWith({
    List<TaskModel>? tasks,
    bool? hasMore,
    bool? isLoading,
    DocumentSnapshot? lastVisibleDocument,
  }) {
    return TaskFeedState(
      tasks: tasks ?? this.tasks,
      hasMore: hasMore ?? this.hasMore,
      isLoading: isLoading ?? this.isLoading,
      lastVisibleDocument: lastVisibleDocument ?? this.lastVisibleDocument,
    );
  }
}

final taskFeedProvider = NotifierProvider<TaskFeedNotifier, TaskFeedState>(
  TaskFeedNotifier.new,
);

class TaskFeedNotifier extends Notifier<TaskFeedState> {
  static const int _pageSize = 10;

  @override
  TaskFeedState build() {
    return TaskFeedState(tasks: [], hasMore: true, isLoading: false);
  }

  Future<void> refreshFeed() async {
    state = state.copyWith(
      tasks: [],
      hasMore: true,
      isLoading: false,
      lastVisibleDocument: null,
    );
    await fetchNextBatch();
  }

  Future<void> fetchNextBatch() async {
    if (!state.hasMore || state.isLoading) return;

    state = state.copyWith(isLoading: true);

    try {
      final repo = ref.read(taskRepositoryProvider);
      final result = await repo.fetchPaginatedTasks(
        limit: _pageSize,
        startAfter: state.lastVisibleDocument,
      );

      final List<TaskModel> newTasks = result['tasks'];
      final DocumentSnapshot? lastDoc = result['lastDocument'];
      final bool hasMore = result['hasMore'];

      final updatedTasks = List<TaskModel>.from(state.tasks)..addAll(newTasks);

      state = state.copyWith(
        tasks: updatedTasks,
        lastVisibleDocument: lastDoc,
        hasMore: hasMore,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(hasMore: false, isLoading: false);
    }
  }
}
