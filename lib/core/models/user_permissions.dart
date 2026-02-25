import 'dart:convert';

class UserPermissions {
  final bool canApplyDiscount;
  final bool canVoidSale;
  final bool canViewCostPrice;
  final bool canManageCategories;
  final bool canViewReports;
  final bool canManageStaff;

  const UserPermissions({
    required this.canApplyDiscount,
    required this.canVoidSale,
    required this.canViewCostPrice,
    required this.canManageCategories,
    required this.canViewReports,
    required this.canManageStaff,
  });

  static const _cashierDefaults = UserPermissions(
    canApplyDiscount: false,
    canVoidSale: false,
    canViewCostPrice: false,
    canManageCategories: false,
    canViewReports: false,
    canManageStaff: false,
  );

  static const _managerDefaults = UserPermissions(
    canApplyDiscount: true,
    canVoidSale: true,
    canViewCostPrice: true,
    canManageCategories: true,
    canViewReports: false,
    canManageStaff: false,
  );

  static const _ownerFull = UserPermissions(
    canApplyDiscount: true,
    canVoidSale: true,
    canViewCostPrice: true,
    canManageCategories: true,
    canViewReports: true,
    canManageStaff: true,
  );

  static UserPermissions fromRole(String role) {
    switch (role) {
      case 'owner':
        return _ownerFull;
      case 'manager':
        return _managerDefaults;
      default:
        return _cashierDefaults;
    }
  }

  static UserPermissions forOwner() => _ownerFull;

  static UserPermissions fromJson(String? json) {
    if (json == null || json.isEmpty) return _cashierDefaults;
    try {
      final map = jsonDecode(json) as Map<String, dynamic>;
      return UserPermissions(
        canApplyDiscount: map['canApplyDiscount'] as bool? ?? false,
        canVoidSale: map['canVoidSale'] as bool? ?? false,
        canViewCostPrice: map['canViewCostPrice'] as bool? ?? false,
        canManageCategories: map['canManageCategories'] as bool? ?? false,
        canViewReports: map['canViewReports'] as bool? ?? false,
        canManageStaff: map['canManageStaff'] as bool? ?? false,
      );
    } catch (_) {
      return _cashierDefaults;
    }
  }

  String toJson() => jsonEncode({
        'canApplyDiscount': canApplyDiscount,
        'canVoidSale': canVoidSale,
        'canViewCostPrice': canViewCostPrice,
        'canManageCategories': canManageCategories,
        'canViewReports': canViewReports,
        'canManageStaff': canManageStaff,
      });

  UserPermissions copyWith({
    bool? canApplyDiscount,
    bool? canVoidSale,
    bool? canViewCostPrice,
    bool? canManageCategories,
    bool? canViewReports,
    bool? canManageStaff,
  }) =>
      UserPermissions(
        canApplyDiscount: canApplyDiscount ?? this.canApplyDiscount,
        canVoidSale: canVoidSale ?? this.canVoidSale,
        canViewCostPrice: canViewCostPrice ?? this.canViewCostPrice,
        canManageCategories: canManageCategories ?? this.canManageCategories,
        canViewReports: canViewReports ?? this.canViewReports,
        canManageStaff: canManageStaff ?? this.canManageStaff,
      );
}
