import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../../core/errors/error_handler.dart';
import '../../core/logger/app_logger.dart';

/// Generic Firestore abstraction service.
///
/// Provides typed CRUD and streaming operations over Firestore,
/// returning [Either<Failure, T>] for all mutation operations
/// and typed [Stream]s for real-time listeners.
///
/// All collection paths are passed by the caller — this service is
/// collection-agnostic and reused by every repository.
class FirestoreService {
  FirestoreService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;
  static const String _tag = 'FirestoreService';

  // ─── Write Operations ─────────────────────────────────────────────

  /// Create or overwrite a document at [collection]/[docId].
  /// Merges with [merge] = true (default) to avoid overwriting unset fields.
  Future<Either<FirestoreFailure, void>> setDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
    bool merge = true,
  }) async {
    AppLogger.debug('setDocument: $collection/$docId', tag: _tag);
    try {
      await _db
          .collection(collection)
          .doc(docId)
          .set(data, SetOptions(merge: merge));
      return const Right(null);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('setDocument failed: $collection/$docId',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (e, stack) {
      AppLogger.error('Unexpected error in setDocument',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  /// Update specific [fields] in an existing document.
  /// Fails if the document does not exist.
  Future<Either<FirestoreFailure, void>> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> fields,
  }) async {
    AppLogger.debug('updateDocument: $collection/$docId', tag: _tag);
    try {
      await _db.collection(collection).doc(docId).update(fields);
      return const Right(null);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('updateDocument failed: $collection/$docId',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (e, stack) {
      AppLogger.error('Unexpected error in updateDocument',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  /// Delete a document at [collection]/[docId].
  Future<Either<FirestoreFailure, void>> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    AppLogger.debug('deleteDocument: $collection/$docId', tag: _tag);
    try {
      await _db.collection(collection).doc(docId).delete();
      return const Right(null);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('deleteDocument failed: $collection/$docId',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (e, stack) {
      AppLogger.error('Unexpected error in deleteDocument',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  // ─── Read Operations ──────────────────────────────────────────────

  /// Fetch a document once. Returns null data if document does not exist.
  Future<Either<FirestoreFailure, Map<String, dynamic>?>> getDocument({
    required String collection,
    required String docId,
  }) async {
    AppLogger.debug('getDocument: $collection/$docId', tag: _tag);
    try {
      final snapshot = await _db.collection(collection).doc(docId).get();
      if (!snapshot.exists) {
        AppLogger.debug('Document not found: $collection/$docId', tag: _tag);
        return const Right(null);
      }
      return Right(snapshot.data());
    } on FirebaseException catch (e, stack) {
      AppLogger.error('getDocument failed: $collection/$docId',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (e, stack) {
      AppLogger.error('Unexpected error in getDocument',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  /// Fetch a collection query once.
  ///
  /// [queryBuilder] allows composing `.where()`, `.orderBy()`, `.limit()` etc.
  Future<Either<FirestoreFailure, List<Map<String, dynamic>>>> getCollection({
    required String collection,
    Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>> ref)?
        queryBuilder,
  }) async {
    AppLogger.debug('getCollection: $collection', tag: _tag);
    try {
      final ref = _db.collection(collection);
      final query = queryBuilder != null ? queryBuilder(ref) : ref;
      final snapshot = await query.get();
      final data = snapshot.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList();
      AppLogger.debug('getCollection: $collection → ${data.length} docs', tag: _tag);
      return Right(data);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('getCollection failed: $collection',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (e, stack) {
      AppLogger.error('Unexpected error in getCollection',
          tag: _tag, error: e, stackTrace: stack);
      return Left(FirestoreFailure.unknown());
    }
  }

  // ─── Real-time Streams ────────────────────────────────────────────

  /// Real-time stream of a single document.
  ///
  /// Emits [null] if the document does not exist.
  /// Never throws — errors are swallowed and logged.
  Stream<Map<String, dynamic>?> streamDocument({
    required String collection,
    required String docId,
  }) {
    AppLogger.debug('streamDocument: $collection/$docId', tag: _tag);
    return _db
        .collection(collection)
        .doc(docId)
        .snapshots()
        .map((snapshot) {
          if (!snapshot.exists) return null;
          return {'id': snapshot.id, ...snapshot.data()!};
        })
        .handleError((Object error, StackTrace stack) {
          AppLogger.error('streamDocument error: $collection/$docId',
              tag: _tag, error: error, stackTrace: stack);
          return null;
        });
  }

  /// Real-time stream of a collection query.
  ///
  /// [queryBuilder] allows composing `.where()`, `.orderBy()`, `.limit()` etc.
  Stream<List<Map<String, dynamic>>> streamCollection({
    required String collection,
    Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>> ref)?
        queryBuilder,
  }) {
    AppLogger.debug('streamCollection: $collection', tag: _tag);
    final ref = _db.collection(collection);
    final query = queryBuilder != null ? queryBuilder(ref) : ref;
    return query
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => {'id': doc.id, ...doc.data()})
            .toList())
        .handleError((Object error, StackTrace stack) {
          AppLogger.error('streamCollection error: $collection',
              tag: _tag, error: error, stackTrace: stack);
          return <Map<String, dynamic>>[];
        });
  }

  // ─── Sub-collection Helpers ───────────────────────────────────────

  /// Set a document in a sub-collection: [parentCollection]/[parentId]/[subCollection]/[docId]
  Future<Either<FirestoreFailure, void>> setSubDocument({
    required String parentCollection,
    required String parentId,
    required String subCollection,
    required String docId,
    required Map<String, dynamic> data,
    bool merge = true,
  }) async {
    AppLogger.debug(
        'setSubDocument: $parentCollection/$parentId/$subCollection/$docId',
        tag: _tag);
    try {
      await _db
          .collection(parentCollection)
          .doc(parentId)
          .collection(subCollection)
          .doc(docId)
          .set(data, SetOptions(merge: merge));
      return const Right(null);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('setSubDocument failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (_) {
      return Left(FirestoreFailure.unknown());
    }
  }

  /// Delete a document from a sub-collection.
  Future<Either<FirestoreFailure, void>> deleteSubDocument({
    required String parentCollection,
    required String parentId,
    required String subCollection,
    required String docId,
  }) async {
    try {
      await _db
          .collection(parentCollection)
          .doc(parentId)
          .collection(subCollection)
          .doc(docId)
          .delete();
      return const Right(null);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('deleteSubDocument failed',
          tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (_) {
      return Left(FirestoreFailure.unknown());
    }
  }

  /// Real-time stream of a sub-collection.
  Stream<List<Map<String, dynamic>>> streamSubCollection({
    required String parentCollection,
    required String parentId,
    required String subCollection,
    Query<Map<String, dynamic>> Function(CollectionReference<Map<String, dynamic>> ref)?
        queryBuilder,
  }) {
    final ref = _db
        .collection(parentCollection)
        .doc(parentId)
        .collection(subCollection);
    final query = queryBuilder != null ? queryBuilder(ref) : ref;
    return query
        .snapshots()
        .map((s) =>
            s.docs.map((doc) => {'id': doc.id, ...doc.data()}).toList())
        .handleError((Object error, StackTrace stack) {
          AppLogger.error('streamSubCollection error: $parentCollection/$parentId/$subCollection',
              tag: _tag, error: error, stackTrace: stack);
          return <Map<String, dynamic>>[];
        });
  }

  // ─── Batch & Transaction ──────────────────────────────────────────

  /// Execute multiple writes atomically via a [WriteBatch].
  ///
  /// [operations] receives the batch; caller adds set/update/delete calls.
  Future<Either<FirestoreFailure, void>> runBatch(
    void Function(WriteBatch batch) operations,
  ) async {
    try {
      final batch = _db.batch();
      operations(batch);
      await batch.commit();
      return const Right(null);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('runBatch failed', tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (_) {
      return Left(FirestoreFailure.unknown());
    }
  }

  /// Run a Firestore transaction with automatic retry.
  Future<Either<FirestoreFailure, T>> runTransaction<T>(
    Future<T> Function(Transaction transaction) handler,
  ) async {
    try {
      final result = await _db.runTransaction(handler);
      return Right(result);
    } on FirebaseException catch (e, stack) {
      AppLogger.error('runTransaction failed', tag: _tag, error: e, stackTrace: stack);
      return Left(ErrorHandler.handleFirebaseException(e) as FirestoreFailure);
    } catch (_) {
      return Left(FirestoreFailure.unknown());
    }
  }

  // ─── Utility ──────────────────────────────────────────────────────

  /// Generate a new unique document ID in [collection].
  String generateId(String collection) =>
      _db.collection(collection).doc().id;

  /// Server timestamp field value (for createdAt / updatedAt).
  static FieldValue get serverTimestamp => FieldValue.serverTimestamp();

  /// Array union helper.
  static FieldValue arrayUnion(List<dynamic> elements) =>
      FieldValue.arrayUnion(elements);

  /// Array remove helper.
  static FieldValue arrayRemove(List<dynamic> elements) =>
      FieldValue.arrayRemove(elements);

  /// Increment helper for numeric counters.
  static FieldValue increment(num value) => FieldValue.increment(value);

  /// Reference to the Firestore instance (for advanced queries).
  FirebaseFirestore get instance => _db;

  /// Reference to a collection
  CollectionReference<Map<String, dynamic>> collection(String path) =>
      _db.collection(path);

  /// Reference to a document
  DocumentReference<Map<String, dynamic>> document(
          String collection, String docId) =>
      _db.collection(collection).doc(docId);
}
