import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../data/models/task_model.dart';

class TaskFeedProvider extends ChangeNotifier {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final List<TaskModel> _globalTasks = [];
  bool _hasMore = true;
  bool _isLoadingNextPage = false;
  DocumentSnapshot? _lastVisibleDocument;
  static const int _pageSize = 10;

  List<TaskModel> get globalTasks => _globalTasks;
  bool get hasMore => _hasMore;
  bool get isLoadingNextPage => _isLoadingNextPage;

  /// Clear task cache and safely fetch initial data layout structures
  Future<void> initialRefreshFeed() async {
    _globalTasks.clear();
    _hasMore = true;
    _lastVisibleDocument = null;
    notifyListeners();
    await fetchNextTaskBatchSegment();
  }

  /// Fetches a sliding data stream segment from Firestore without resetting local states
  Future<void> fetchNextTaskBatchSegment() async {
    if (!_hasMore || _isLoadingNextPage) return;

    _isLoadingNextPage = true;
    notifyListeners();

    try {
      Query executionQuery = _firestore
          .collection('tasks')
          .orderBy('createdAt', descending: true)
          .limit(_pageSize);

      if (_lastVisibleDocument != null) {
        executionQuery = executionQuery.startAfterDocument(
          _lastVisibleDocument!,
        );
      }

      final snapshot = await executionQuery.get();

      if (snapshot.docs.isNotEmpty) {
        _lastVisibleDocument = snapshot.docs.last;

        final parsed = snapshot.docs
            .map((doc) => TaskModel.fromFirestore(doc))
            .toList();

        _globalTasks.addAll(parsed);

        if (snapshot.docs.length < _pageSize) {
          _hasMore = false;
        }
      } else {
        _hasMore = false;
      }
    } catch (e) {
      _hasMore = false;
    } finally {
      _isLoadingNextPage = false;
      notifyListeners();
    }
  }
}
