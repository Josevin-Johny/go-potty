import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class Child extends Equatable {
  const Child({
    required this.id,
    required this.name,
    required this.dateOfBirth,
    required this.dateJoined,
    required this.createdAt,
    required this.createdBy,
  });

  final String id;
  final String name;
  final DateTime dateOfBirth;
  final DateTime dateJoined;
  final DateTime createdAt;
  final String createdBy;

  factory Child.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Child(
      id: doc.id,
      name: data['name'] as String,
      dateOfBirth: (data['dateOfBirth'] as Timestamp).toDate(),
      dateJoined: (data['dateJoined'] as Timestamp).toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      createdBy: data['createdBy'] as String,
    );
  }

  Map<String, dynamic> toFirestore() => {
        'name': name,
        'dateOfBirth': Timestamp.fromDate(dateOfBirth),
        'dateJoined': Timestamp.fromDate(dateJoined),
        'createdAt': Timestamp.fromDate(createdAt),
        'createdBy': createdBy,
      };

  @override
  List<Object?> get props => [id, name, dateOfBirth, dateJoined, createdAt, createdBy];
}
