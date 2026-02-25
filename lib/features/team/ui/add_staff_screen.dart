import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/models/user_permissions.dart';
import '../../auth/providers/auth_providers.dart';

class AddStaffScreen extends ConsumerStatefulWidget {
  final String? editUserId;
  const AddStaffScreen({super.key, this.editUserId});
  @override
  ConsumerState<AddStaffScreen> createState() => _AddStaffScreenState();
}

class _AddStaffScreenState extends ConsumerState<AddStaffScreen> {
  final _nameCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmPinCtrl = TextEditingController();
  String _role = 'cashier';
  late UserPermissions _permissions;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _permissions = UserPermissions.fromRole(_role);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _pinCtrl.dispose();
    _confirmPinCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editUserId != null;
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Modifier le membre' : 'Ajouter un membre'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(
            controller: _nameCtrl,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(labelText: 'Nom'),
          ),
          const SizedBox(height: 24),

          Text('Rôle', style: Theme.of(context).textTheme.titleSmall),
          RadioListTile<String>(
            title: const Text('Caissier'),
            subtitle: const Text('Accès caisse uniquement'),
            value: 'cashier',
            groupValue: _role,
            onChanged: _onRoleChanged,
          ),
          RadioListTile<String>(
            title: const Text('Gérant'),
            subtitle: const Text('Caisse + gestion du stock'),
            value: 'manager',
            groupValue: _role,
            onChanged: _onRoleChanged,
          ),
          const SizedBox(height: 24),

          Text('Autorisations', style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),

          _PermissionSection(title: 'Caisse', children: [
            _PermissionTile(
              label: 'Appliquer des remises',
              value: _permissions.canApplyDiscount,
              onChanged: (v) => setState(() =>
                  _permissions = _permissions.copyWith(canApplyDiscount: v)),
            ),
            _PermissionTile(
              label: 'Annuler une vente',
              value: _permissions.canVoidSale,
              onChanged: (v) => setState(() =>
                  _permissions = _permissions.copyWith(canVoidSale: v)),
            ),
          ]),
          _PermissionSection(title: 'Stock', children: [
            _PermissionTile(
              label: "Voir les prix d'achat",
              value: _permissions.canViewCostPrice,
              onChanged: (v) => setState(() =>
                  _permissions = _permissions.copyWith(canViewCostPrice: v)),
            ),
            _PermissionTile(
              label: 'Gérer les catégories',
              value: _permissions.canManageCategories,
              onChanged: (v) => setState(() =>
                  _permissions = _permissions.copyWith(canManageCategories: v)),
            ),
          ]),
          _PermissionSection(title: 'Rapports', children: [
            _PermissionTile(
              label: 'Voir les rapports',
              value: _permissions.canViewReports,
              onChanged: (v) => setState(() =>
                  _permissions = _permissions.copyWith(canViewReports: v)),
            ),
          ]),
          const SizedBox(height: 24),

          Text('Code PIN', style: Theme.of(context).textTheme.titleSmall),
          TextField(
            controller: _pinCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: const InputDecoration(labelText: 'PIN (4 chiffres)'),
          ),
          TextField(
            controller: _confirmPinCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 4,
            decoration: const InputDecoration(labelText: 'Confirmer le PIN'),
          ),

          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _loading ? null : _save,
              child: _loading
                  ? const SizedBox(
                      height: 20, width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Enregistrer'),
            ),
          ),
        ]),
      ),
    );
  }

  void _onRoleChanged(String? role) {
    if (role == null) return;
    setState(() {
      _role = role;
      _permissions = UserPermissions.fromRole(role);
    });
  }

  Future<void> _save() async {
    final name = _nameCtrl.text.trim();
    final pin = _pinCtrl.text;
    final confirm = _confirmPinCtrl.text;

    if (name.isEmpty) {
      setState(() => _error = 'Entrez un nom');
      return;
    }
    if (pin.length < 4) {
      setState(() => _error = 'Le PIN doit contenir 4 chiffres');
      return;
    }
    if (pin != confirm) {
      setState(() => _error = 'Les codes PIN ne correspondent pas');
      return;
    }

    setState(() { _loading = true; _error = null; });
    try {
      final session = ref.read(sessionProvider);
      await ref.read(authRepositoryProvider).createStaff(
        name: name,
        pin: pin,
        shopId: session.user!.shopId,
        role: _role,
        permissions: _permissions,
      );
      ref.invalidate(deviceUsersProvider);
      if (mounted) context.pop();
    } catch (e) {
      setState(() => _error = 'Erreur: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
}

class _PermissionSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _PermissionSection({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(title,
              style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.primary)),
        ),
        ...children,
        const Divider(),
      ],
    );
  }
}

class _PermissionTile extends StatelessWidget {
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  const _PermissionTile(
      {required this.label, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(fontSize: 14)),
      value: value,
      onChanged: onChanged,
      dense: true,
    );
  }
}
