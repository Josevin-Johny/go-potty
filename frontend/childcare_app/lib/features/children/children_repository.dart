import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'child.dart';

class ChildrenRepository {
  ChildrenRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> _childrenRef(String orgId) =>
      _firestore.collection('organisations').doc(orgId).collection('children');

  Stream<List<Child>> watchChildren(String orgId) {
    return _childrenRef(orgId).snapshots().map(
          (snapshot) => snapshot.docs.map(Child.fromFirestore).toList(),
        );
  }

  Future<void> addChild({
    required String orgId,
    required String name,
    required DateTime dateOfBirth,
    required DateTime dateJoined,
  }) {
    final uid = _auth.currentUser!.uid;
    final child = Child(
      id: '',
      name: name,
      dateOfBirth: dateOfBirth,
      dateJoined: dateJoined,
      createdAt: DateTime.now(),
      createdBy: uid,
    );
    return _childrenRef(orgId).add(child.toFirestore());
  }

  Future<void> updateChild({
    required String orgId,
    required Child child,
    required String name,
    required DateTime dateOfBirth,
    required DateTime dateJoined,
  }) {
    return _childrenRef(orgId).doc(child.id).update({
      'name': name,
      'dateOfBirth': Timestamp.fromDate(dateOfBirth),
      'dateJoined': Timestamp.fromDate(dateJoined),
      // createdAt and createdBy are intentionally not updated — immutable
    });
  }

  Future<void> deleteChild({required String orgId, required String childId}) {
    return _childrenRef(orgId).doc(childId).delete();
  }
}
