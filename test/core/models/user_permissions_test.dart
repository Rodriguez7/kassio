import 'package:flutter_test/flutter_test.dart';
import 'package:kay_pos/core/models/user_permissions.dart';

void main() {
  group('UserPermissions.fromRole', () {
    test('cashier defaults all false', () {
      final p = UserPermissions.fromRole('cashier');
      expect(p.canApplyDiscount, false);
      expect(p.canVoidSale, false);
      expect(p.canViewCostPrice, false);
      expect(p.canManageCategories, false);
      expect(p.canViewReports, false);
      expect(p.canManageStaff, false);
    });

    test('manager defaults mid-level', () {
      final p = UserPermissions.fromRole('manager');
      expect(p.canApplyDiscount, true);
      expect(p.canVoidSale, true);
      expect(p.canViewCostPrice, true);
      expect(p.canManageCategories, true);
      expect(p.canViewReports, false);
      expect(p.canManageStaff, false);
    });

    test('owner always full', () {
      final p = UserPermissions.forOwner();
      expect(p.canViewReports, true);
      expect(p.canManageStaff, true);
    });
  });

  group('JSON round-trip', () {
    test('encodes and decodes correctly', () {
      final original = UserPermissions.fromRole('cashier')
          .copyWith(canApplyDiscount: true);
      final decoded = UserPermissions.fromJson(original.toJson());
      expect(decoded.canApplyDiscount, true);
      expect(decoded.canVoidSale, false);
    });

    test('fromJson with null/empty returns cashier defaults', () {
      final p = UserPermissions.fromJson(null);
      expect(p.canManageStaff, false);
    });
  });
}
