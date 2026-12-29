import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import 'review_comment.dart';

abstract class ReviewRepository {
  /// Saving the same [ReviewComment.id] twice keeps one comment.
  Future<void> save(ReviewComment comment);

  /// Newest first.
  Future<List<ReviewComment>> list();

  Future<void> setDone(String id, bool done);
}

/// Stores comments in their own Firestore database, apart from business data.
class FirestoreReviewRepository implements ReviewRepository {
  static const databaseId = 'review-comments';
  static const _timeout = Duration(seconds: 15);

  CollectionReference<Map<String, dynamic>> get _comments =>
      FirebaseFirestore.instanceFor(
        app: Firebase.app(),
        databaseId: databaseId,
      ).collection('comments');

  @override
  Future<void> save(ReviewComment c) => _comments
      .doc(c.id)
      .set({
        'text': c.text,
        'reviewer': c.reviewer,
        'createdAt': Timestamp.fromDate(c.createdAt),
        'widgetPath': c.widgetPath,
        'visibleText': c.visibleText,
        'platform': c.platform,
        'screenSize': c.screenSize,
        'screenshot': c.screenshot == null ? null : Blob(c.screenshot!),
        'done': c.done,
      })
      .timeout(_timeout);

  @override
  Future<List<ReviewComment>> list() async {
    final snapshot = await _comments
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get(const GetOptions(source: Source.server))
        .timeout(_timeout);
    return [
      for (final doc in snapshot.docs)
        ReviewComment(
          id: doc.id,
          text: doc['text'] as String,
          reviewer: doc['reviewer'] as String,
          createdAt: (doc['createdAt'] as Timestamp).toDate(),
          widgetPath: doc['widgetPath'] as String,
          visibleText: doc['visibleText'] as String,
          platform: doc['platform'] as String,
          screenSize: doc['screenSize'] as String,
          screenshot: (doc['screenshot'] as Blob?)?.bytes,
          done: doc['done'] as bool,
        ),
    ];
  }

  @override
  Future<void> setDone(String id, bool done) =>
      _comments.doc(id).update({'done': done}).timeout(_timeout);
}
