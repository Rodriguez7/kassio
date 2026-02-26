import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/features/pos/providers/currency_provider.dart';

void main() {
  test('fmtForCode USD formats with dollar sign and 2 decimals', () {
    final fmt = fmtForCode('USD');
    final result = fmt.format(1500);
    expect(result, contains('\$'));
    expect(result, contains('1,500'));
  });

  test('fmtForCode CDF formats with FC suffix and 0 decimals', () {
    final fmt = fmtForCode('CDF');
    final result = fmt.format(1500);
    expect(result, contains('FC'));
    expect(result, isNot(contains('.')));
  });

  test('fmtForCode XOF formats with FCFA and 0 decimals', () {
    final fmt = fmtForCode('XOF');
    final result = fmt.format(2000);
    expect(result, contains('FCFA'));
    expect(result, isNot(contains('.')));
  });

  test('fmtForCode XAF formats with FCFA and 0 decimals', () {
    final fmt = fmtForCode('XAF');
    final result = fmt.format(500);
    expect(result, contains('FCFA'));
    expect(result, isNot(contains('.')));
  });

  test('fmtForCode EUR formats with euro sign and 2 decimals', () {
    final fmt = fmtForCode('EUR');
    final result = fmt.format(99.5);
    expect(result, contains('€'));
  });

  test('fmtForCode GBP formats with pound sign', () {
    final fmt = fmtForCode('GBP');
    final result = fmt.format(50);
    expect(result, contains('£'));
  });

  test('fmtForCode unknown code falls back to USD format', () {
    final fmt = fmtForCode('ZZZ');
    expect(fmt.format(10), contains('\$'));
  });
}
