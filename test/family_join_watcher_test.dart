import 'package:flutter_test/flutter_test.dart';
import 'package:med_remind_app/core/members/family_join_watcher.dart';

void main() {
  test('a new person in a known profile is reported', () {
    expect(
      FamilyJoinWatcher.joined(
        known: {
          'p': ['a'],
        },
        now: {
          'p': ['a', 'b'],
        },
      ),
      {
        'p': ['b'],
      },
    );
  });

  test('a profile seen for the first time reports nobody', () {
    expect(
      FamilyJoinWatcher.joined(
        known: {},
        now: {
          'p': ['a', 'b'],
        },
      ),
      isEmpty,
    );
  });

  test('someone who left is not a join', () {
    expect(
      FamilyJoinWatcher.joined(
        known: {
          'p': ['a', 'b'],
        },
        now: {
          'p': ['a'],
        },
      ),
      isEmpty,
    );
  });
}
