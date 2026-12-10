import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import '../models/application_model.dart';

class TaskRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- REAL-TIME STREAMS ---
  Stream<List<TaskModel>> streamOrganizationTasks(String orgId) {
    return _firestore
        .collection('tasks')
        .where('orgId', isEqualTo: orgId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
        );
  }

  Stream<List<ApplicationModel>> streamTaskApplications(String taskId) {
    return _firestore
        .collection('applications')
        .where('taskId', isEqualTo: taskId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ApplicationModel.fromFirestore(doc))
              .toList(),
        );
  }

  Stream<List<ApplicationModel>> streamVolunteerApplications(
    String volunteerId,
  ) {
    return _firestore
        .collection('applications')
        .where('volunteerId', isEqualTo: volunteerId)
        .orderBy('appliedAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => ApplicationModel.fromFirestore(doc))
              .toList(),
        );
  }

  // --- WRITE ACTIONS ---
  Future<void> createNewTask(TaskModel task) async {
    await _firestore.collection('tasks').add(task.toFirestore());
  }

  Future<void> updateExistingTask(
    String id,
    Map<String, dynamic> updateData,
  ) async {
    await _firestore.collection('tasks').doc(id).update(updateData);
  }

  Future<void> executeCascadeTaskDeletion(String taskId) async {
    final WriteBatch batch = _firestore.batch();
    batch.delete(_firestore.collection('tasks').doc(taskId));

    final appMatches = await _firestore
        .collection('applications')
        .where('taskId', isEqualTo: taskId)
        .get();
    for (var doc in appMatches.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  Future<void> submitApplication(ApplicationModel application) async {
    final explicitCheck = await _firestore
        .collection('applications')
        .where('taskId', isEqualTo: application.taskId)
        .where('volunteerId', isEqualTo: application.volunteerId)
        .get();

    if (explicitCheck.docs.isNotEmpty) {
      throw Exception(
        "You have already placed an active application for this deployment task.",
      );
    }
    await _firestore.collection('applications').add(application.toFirestore());
  }

  Future<void> mutateApplicationStatus(String id, String ultimateStatus) async {
    await _firestore.collection('applications').doc(id).update({
      'status': ultimateStatus,
    });
  }

  Future<TaskModel> fetchSingleTask(String taskId) async {
    final doc = await _firestore.collection('tasks').doc(taskId).get();
    return TaskModel.fromFirestore(doc);
  }

  Future<Map<String, dynamic>> fetchPaginatedTasks({
    required int limit,
    DocumentSnapshot? startAfter,
  }) async {
    try {
      Query query = _firestore
          .collection('tasks')
          .orderBy('createdAt', descending: true)
          .limit(limit);

      if (startAfter != null) {
        query = query.startAfterDocument(startAfter);
      }

      final snapshot = await query.get();

      final List<TaskModel> tasks = snapshot.docs
          .map((doc) => TaskModel.fromFirestore(doc))
          .toList();

      return {
        'tasks': tasks,
        'lastDocument': snapshot.docs.isNotEmpty ? snapshot.docs.last : null,
        'hasMore': snapshot.docs.length == limit,
      };
    } catch (e) {
      throw Exception("Failed to fetch tasks: $e");
    }
  }
}
