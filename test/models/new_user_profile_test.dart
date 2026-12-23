import 'package:flutter_test/flutter_test.dart';
import 'package:kottra_app/models/new_user_profile.dart';

void main() {
  test('a new profile gives no store access', () {
    final profile = newUserProfile(
      uid: 'u1',
      email: 'dara@example.com',
      displayName: 'Dara Sok',
      photoUrl: 'https://example.com/p.jpg',
    );
    expect(profile['id'], 'u1');
    expect(profile['email'], 'dara@example.com');
    expect(profile['displayName'], 'Dara Sok');
    expect(profile['imageUrl'], 'https://example.com/p.jpg');
    expect(profile['status'], isTrue);
    expect(profile['storeId'], '');
    expect(profile['storeRole'], isNull);
    expect(profile['storeUserRole'], isNull);
  });

  test('missing Google details become empty text', () {
    final profile = newUserProfile(uid: 'u1');
    expect(profile['email'], '');
    expect(profile['displayName'], '');
    expect(profile['imageUrl'], '');
    expect(profile['searchIndex'], isEmpty);
  });

  test('indexes full texts and the prefixes of each word', () {
    expect(userSearchTokens(['Al Bo', 'al.x@io.co', null, ' ']), [
      'al bo', 'a', 'al', 'b', 'bo', //
      'al.x@io.co', 'x', 'i', 'io', 'c', 'co',
    ]);
  });

  test('caps prefixes at 20 characters', () {
    final word = 'a' * 30;
    final tokens = userSearchTokens([word]);
    expect(tokens, contains(word));
    expect(tokens, contains('a' * 20));
    expect(tokens, isNot(contains('a' * 21)));
  });
}
