import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:kottra_app/models/store.dart';
import 'package:kottra_app/models/store_user_role.dart';

/// A user's active role within a specific store, resolved from that store's
/// `userRoles` array.
class StoreMembership {
  const StoreMembership({
    required this.storeId,
    required this.storeName,
    required this.userRole,
    this.storeLogo,
  });

  final String storeId;
  final String? storeName;
  final StoreUserRole userRole;

  /// Store logo as an http(s) or base64 `data:` URL. Null when none is set.
  final String? storeLogo;
}

/// The server couldn't be reached and this device has no saved copy of the
/// user's stores, so whether they have any is unknown.
class StoresUnavailableException implements Exception {
  const StoresUnavailableException();

  @override
  String toString() => 'Stores unavailable: offline with nothing cached';
}

class StoreService {
  StoreService({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  /// Fetches the store document (e.g. for its configured timezone).
  Future<Store?> getStore(String storeId) async {
    final doc = await _firestore.collection('stores').doc(storeId).get();
    if (!doc.exists || doc.data() == null) return null;
    return Store.fromMap(doc.id, doc.data()!);
  }

  /// Finds every store where [uid] has an active role. Used to classify and
  /// scope email/password users, who (unlike employee-token users) don't carry
  /// their store/role in their UID and may belong to more than one store.
  ///
  /// Returns an empty list when the user isn't an active member of any store.
  /// Throws [StoresUnavailableException] when offline with none saved.
  Future<List<StoreMembership>> findMembershipsForUid(String uid) async {
    final snapshot = await _firestore
        .collection('stores')
        .where('userIDs', arrayContains: uid)
        .get();
    return membershipsFrom(uid, {
      for (final doc in snapshot.docs) doc.id: doc.data(),
    }, fromCache: snapshot.metadata.isFromCache);
  }

  /// Picks [uid]'s active memberships out of [stores] (data by store id).
  ///
  /// When Firestore can't connect it answers from its cache instead of
  /// failing, so finding none there ([fromCache]) doesn't mean there are none.
  @visibleForTesting
  static List<StoreMembership> membershipsFrom(
    String uid,
    Map<String, Map<String, dynamic>> stores, {
    required bool fromCache,
  }) {
    final memberships = <StoreMembership>[];
    for (final MapEntry(key: storeId, value: data) in stores.entries) {
      final rawRoles = data['userRoles'];
      if (rawRoles is! List) continue;

      for (final raw in rawRoles) {
        if (raw is! Map) continue;
        final userRole = StoreUserRole.fromMap(Map<String, dynamic>.from(raw));
        if (userRole.uid == uid && userRole.isActive) {
          memberships.add(StoreMembership(
            storeId: storeId,
            storeName: data['storeName'] as String?,
            userRole: userRole,
            storeLogo: _logoFrom(data),
          ));
          break; // one active role per store is enough
        }
      }
    }

    if (memberships.isEmpty && fromCache) {
      throw const StoresUnavailableException();
    }

    memberships.sort((a, b) =>
        (a.storeName ?? a.storeId).compareTo(b.storeName ?? b.storeId));
    return memberships;
  }

  /// Prefers the small thumbnail, falling back to the full-size logo.
  static String? _logoFrom(Map<String, dynamic> data) {
    for (final key in const ['storeLogoThumbnail', 'storeLogo']) {
      final value = data[key];
      if (value is String && value.trim().isNotEmpty) return value.trim();
    }
    return null;
  }

  /// Convenience: the user's first active store membership, or null when they
  /// aren't an active member of any store.
  Future<StoreMembership?> findMembershipForUid(String uid) async {
    final memberships = await findMembershipsForUid(uid);
    return memberships.isEmpty ? null : memberships.first;
  }
}
