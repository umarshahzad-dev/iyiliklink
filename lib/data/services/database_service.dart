import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';
import '../models/application_model.dart';

class DatabaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // --- Real-time Streams Section ---

  /// Emits real-time lists of applications generated strictly by an individual volunteer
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

  /// Emits real-time streams of all tasks matching an organization ID sorted by creation date
  Stream<List<TaskModel>> streamOrganizationTasks(String orgId) {
    return _firestore
        .collection('tasks')
        .where(
          'orgId',
          isEqualTo: orgId,
        ) // Standardized field key matching index constraints
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => TaskModel.fromFirestore(doc)).toList(),
        );
  }

  /// Emits real-time lists tracking incoming applications targeting a designated organizational task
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

  /// Single-pass execution to fetch a specific targeted task configuration
  Future<TaskModel> fetchSingleTask(String taskId) async {
    final doc = await _firestore.collection('tasks').doc(taskId).get();
    return TaskModel.fromFirestore(doc);
  }

  // --- Write Actions Management (Futures) ---

  Future<void> createNewTask(TaskModel task) async {
    await _firestore.collection('tasks').add(task.toFirestore());
  }

  Future<void> updateExistingTask(
    String id,
    Map<String, dynamic> updateData,
  ) async {
    await _firestore.collection('tasks').doc(id).update(updateData);
  }

  /// Atomic Batch deletion routine cleanly wiping out targeted tasks alongside all sub-referenced applications
  Future<void> executeCascadeTaskDeletion(String taskId) async {
    final WriteBatch batch = _firestore.batch();

    final taskRef = _firestore.collection('tasks').doc(taskId);
    batch.delete(taskRef);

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
}
