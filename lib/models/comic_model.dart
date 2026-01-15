import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:equatable/equatable.dart';

class ComicModel extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String? coverUrl;
  final String? synopsis;
  final String category;
  final String? genre;
  final String? authorId;
  final String? authorName;
  final String? readingUrl;
  final int currentChapter;
  final int totalReadChapters;
  final DateTime createdAt;
  final DateTime? lastReadAt;
  final int? latestChapter;
  final DateTime? latestChapterUpdatedAt;
  final String status;
  final double? rating;

  const ComicModel({
    required this.id,
    required this.userId,
    required this.title,
    this.coverUrl,
    this.synopsis,
    required this.category,
    this.genre,
    this.authorId,
    this.authorName,
    this.readingUrl,
    this.currentChapter = 0,
    this.totalReadChapters = 0,
    required this.createdAt,
    this.lastReadAt,
    this.latestChapter,
    this.latestChapterUpdatedAt,
    this.status = 'ongoing',
    this.rating,
  });

  factory ComicModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ComicModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      title: data['title'] ?? '',
      coverUrl: data['coverUrl'],
      synopsis: data['synopsis'],
      category: data['category'] ?? 'manga',
      genre: data['genre'],
      authorId: data['authorId'],
      authorName: data['authorName'],
      readingUrl: data['readingUrl'],
      currentChapter: data['currentChapter'] ?? 0,
      totalReadChapters: data['totalReadChapters'] ?? 0,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      lastReadAt: (data['lastReadAt'] as Timestamp?)?.toDate(),
      latestChapter: data['latestChapter'],
      latestChapterUpdatedAt: (data['latestChapterUpdatedAt'] as Timestamp?)
          ?.toDate(),
      status: data['status'] ?? 'ongoing',
      rating: (data['rating'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'title': title,
      'coverUrl': coverUrl,
      'synopsis': synopsis,
      'category': category,
      'genre': genre,
      'authorId': authorId,
      'authorName': authorName,
      'readingUrl': readingUrl,
      'currentChapter': currentChapter,
      'totalReadChapters': totalReadChapters,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastReadAt': lastReadAt != null ? Timestamp.fromDate(lastReadAt!) : null,
      'latestChapter': latestChapter,
      'latestChapterUpdatedAt': latestChapterUpdatedAt != null
          ? Timestamp.fromDate(latestChapterUpdatedAt!)
          : null,
      'status': status,
      'rating': rating,
    };
  }

  ComicModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? coverUrl,
    String? synopsis,
    String? category,
    String? genre,
    String? authorId,
    String? authorName,
    String? readingUrl,
    int? currentChapter,
    int? totalReadChapters,
    DateTime? createdAt,
    DateTime? lastReadAt,
    int? latestChapter,
    DateTime? latestChapterUpdatedAt,
    String? status,
    double? rating,
  }) {
    return ComicModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      coverUrl: coverUrl ?? this.coverUrl,
      synopsis: synopsis ?? this.synopsis,
      category: category ?? this.category,
      genre: genre ?? this.genre,
      authorId: authorId ?? this.authorId,
      authorName: authorName ?? this.authorName,
      readingUrl: readingUrl ?? this.readingUrl,
      currentChapter: currentChapter ?? this.currentChapter,
      totalReadChapters: totalReadChapters ?? this.totalReadChapters,
      createdAt: createdAt ?? this.createdAt,
      lastReadAt: lastReadAt ?? this.lastReadAt,
      latestChapter: latestChapter ?? this.latestChapter,
      latestChapterUpdatedAt:
          latestChapterUpdatedAt ?? this.latestChapterUpdatedAt,
      status: status ?? this.status,
      rating: rating ?? this.rating,
    );
  }

  int get readingProgress {
    if (latestChapter == null || latestChapter == 0) return 0;
    return ((currentChapter / latestChapter!) * 100).round();
  }

  bool get isCompleted => status == 'finish' || status == 'finished';

  @override
  List<Object?> get props => [
    id,
    userId,
    title,
    coverUrl,
    synopsis,
    category,
    genre,
    authorId,
    authorName,
    readingUrl,
    currentChapter,
    totalReadChapters,
    createdAt,
    lastReadAt,
    latestChapter,
    latestChapterUpdatedAt,
    status,
    rating,
  ];
}
