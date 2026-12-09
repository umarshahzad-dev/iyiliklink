import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/task_model.dart';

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
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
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
    if (!state.hasMore || state.isLoading) {
      return;
    }

    state = state.copyWith(isLoading: true);

    try {
      Query executionQuery = _firestore
          .collection('tasks')
          .orderBy('createdAt', descending: true)
          .limit(_pageSize);

      if (state.lastVisibleDocument != null) {
        executionQuery = executionQuery.startAfterDocument(
          state.lastVisibleDocument!,
        );
      }

      final snapshot = await executionQuery.get();

      if (snapshot.docs.isNotEmpty) {
        final parsed = snapshot.docs
            .map((doc) => TaskModel.fromFirestore(doc))
            .toList();
        final newTasks = List<TaskModel>.from(state.tasks)..addAll(parsed);

        state = state.copyWith(
          tasks: newTasks,
          lastVisibleDocument: snapshot.docs.last,
          hasMore: snapshot.docs.length == _pageSize,
          isLoading: false,
        );
      } else {
        state = state.copyWith(hasMore: false, isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(hasMore: false, isLoading: false);
    }
  }
}
