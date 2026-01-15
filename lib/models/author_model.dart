import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class AuthorModel extends Equatable {
  final String id;
  final String userId;
  final String name;
  final String? photoUrl;
  final String? country;
  final String? siteUrl;
  final String? bio;
  final DateTime createdAt;

  const AuthorModel({
    required this.id,
    required this.userId,
    required this.name,
    this.photoUrl,
    this.country,
    this.siteUrl,
    this.bio,
    required this.createdAt,
  });

  factory AuthorModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AuthorModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      photoUrl: data['photoUrl'],
      country: data['country'],
      siteUrl: data['siteUrl'],
      bio: data['bio'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'name': name,
      'photoUrl': photoUrl,
      'country': country,
      'siteUrl': siteUrl,
      'bio': bio,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  AuthorModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? photoUrl,
    String? country,
    String? siteUrl,
    String? bio,
    DateTime? createdAt,
  }) {
    return AuthorModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      photoUrl: photoUrl ?? this.photoUrl,
      country: country ?? this.country,
      siteUrl: siteUrl ?? this.siteUrl,
      bio: bio ?? this.bio,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    name,
    photoUrl,
    country,
    siteUrl,
    bio,
    createdAt,
  ];
}
