import 'package:flutter_test/flutter_test.dart';
import 'package:babybuddy_mobile/features/care/journal_field_rules.dart';

void main() {
  test(
    'switching from formula to nursing clears the previous quantity immediately',
    () {
      final values = <String, dynamic>{
        'type': 'breast milk',
        'method': 'bottle',
        'amount': '60',
        'amount_kind': 'volume',
      };
      reconcileJournalType(values, []);
      expect(values['amount'], '');
      expect(values['amount_kind'], '');
      expect(values['method'], '');
    },
  );
  test('switching from solid food to formula reconciles method and units', () {
    final values = <String, dynamic>{
      'type': 'solid food',
      'food_entries': '[]',
      'method': 'parent fed',
      'amount': '20',
      'amount_unit': 'g',
      'last_breast': 'left',
    };
    expect(journalFieldVisible('food_entries', values), isTrue);
    expect(journalFieldVisible('last_breast', values), isFalse);
    expect(journalFieldVisible('amount', values), isFalse);
    values['type'] = 'formula';
    reconcileJournalType(values, [
      {'value': 'ml'},
      {'value': 'g'},
    ]);
    expect(values['method'], 'bottle');
    expect(values['amount_unit'], 'ml');
    expect(values['amount'], '');
    expect(journalFieldVisible('food_entries', values), isFalse);
  });
  test('both breasts allow last side without quantity', () {
    final values = <String, dynamic>{
      'type': 'breast milk',
      'method': 'both breasts',
      'amount': '25',
      'amount_unit': 'ml',
      'last_breast': 'left',
    };
    expect(journalFieldVisible('last_breast', values), isTrue);
    normalizeJournalValues(values);
    expect(values['amount'], '');
    expect(values['last_breast'], 'left');
    values['method'] = 'left breast';
    normalizeJournalValues(values);
    expect(values['last_breast'], '');
  });
  test(
    'pumping by sides uses both amounts and total mode discards side amounts',
    () {
      final values = <String, dynamic>{
        'amount_mode': 'sides',
        'left_amount': '12,5',
        'right_amount': '10',
      };
      normalizeJournalValues(values);
      expect(values['amount'], '22.5');
      values['right_amount'] = '';
      normalizeJournalValues(values);
      expect(values['amount'], '');
      values['amount_mode'] = 'total';
      values['amount'] = '20';
      normalizeJournalValues(values);
      expect(values['amount'], '20');
      expect(values['left_amount'], '');
    },
  );
}
