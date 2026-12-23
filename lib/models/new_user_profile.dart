/// The `users/{uid}` document for someone's first Google login. Same shape as
/// the POS writes, so a store owner can find the person there and add them.
/// Grants no store access. The timestamps are added on write.
Map<String, dynamic> newUserProfile({
  required String uid,
  String? email,
  String? displayName,
  String? photoUrl,
}) {
  return {
    'id': uid,
    'email': email ?? '',
    'displayName': displayName ?? '',
    'imageUrl': photoUrl ?? '',
    'imageThumbnail': photoUrl ?? '',
    'countryCode': '',
    'phone': '',
    'status': true,
    'storeId': '',
    'storeRole': null,
    'storeUserRole': null,
    'searchIndex': userSearchTokens([displayName, email]),
  };
}

/// Search tokens for [texts]: each full text, plus every prefix of each word.
/// Keep in sync with `generateUserSearchTokens` in the POS
/// (`src/app/user/user-search.util.ts`), which searches them.
List<String> userSearchTokens(Iterable<String?> texts) {
  const int maxPrefixLength = 20;
  final Set<String> tokens = {};
  for (final String? text in texts) {
    final String clean = (text ?? '').toLowerCase().trim();
    if (clean.isEmpty) continue;
    tokens.add(clean);
    for (final String word in clean.split(RegExp(r'[\s@._+-]+'))) {
      for (int i = 1; i <= word.length && i <= maxPrefixLength; i++) {
        tokens.add(word.substring(0, i));
      }
    }
  }
  return tokens.toList();
}
