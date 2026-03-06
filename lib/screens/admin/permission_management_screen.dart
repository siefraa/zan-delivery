import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/user_model.dart';
import '../../providers/permission_provider.dart';

class PermissionManagementScreen extends StatefulWidget {
  const PermissionManagementScreen({Key? key}) : super(key: key);

  @override
  State<PermissionManagementScreen> createState() => _PermissionManagementScreenState();
}

class _PermissionManagementScreenState extends State<PermissionManagementScreen> {
  AppUser? selectedUser;
  String searchQuery = '';
  PermissionCategory? filterCategory;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PermissionProvider>().loadAllUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🌟 Permission Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<PermissionProvider>().loadAllUsers(),
          ),
        ],
      ),
      body: Consumer<PermissionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 800) {
                // Desktop/Tablet: Side by side
                return Row(
                  children: [
                    SizedBox(width: 350, child: _buildUserList(provider)),
                    const VerticalDivider(width: 1),
                    Expanded(child: _buildPermissionPanel()),
                  ],
                );
              } else {
                // Mobile: Stack with navigation
                return selectedUser == null
                    ? _buildUserList(provider)
                    : _buildPermissionPanel();
              }
            },
          );
        },
      ),
    );
  }

  Widget _buildUserList(PermissionProvider provider) {
    final users = provider.users.where((u) =>
        u.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
        u.email.toLowerCase().contains(searchQuery.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search users...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onChanged: (value) => setState(() => searchQuery = value),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: users.length,
            itemBuilder: (context, index) {
              final user = users[index];
              final isSelected = selectedUser?.id == user.id;
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                color: isSelected ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getRoleColor(user.role),
                    child: Text(user.name[0], style: const TextStyle(color: Colors.white)),
                  ),
                  title: Text(user.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.email, style: const TextStyle(fontSize: 12)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          _buildRoleBadge(user.role),
                          const SizedBox(width: 8),
                          Text('${user.permissions.length} permissions', style: const TextStyle(fontSize: 11)),
                        ],
                      ),
                    ],
                  ),
                  trailing: Icon(user.isActive ? Icons.check_circle : Icons.block, 
                    color: user.isActive ? Colors.green : Colors.red),
                  onTap: () => setState(() => selectedUser = user),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPermissionPanel() {
    if (selectedUser == null) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search, size: 80, color: Colors.grey),
            SizedBox(height: 16),
            Text('Select a user to manage permissions', style: TextStyle(fontSize: 18, color: Colors.grey)),
          ],
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (MediaQuery.of(context).size.width <= 800)
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => setState(() => selectedUser = null),
            ),
          _buildUserCard(),
          const SizedBox(height: 16),
          _buildTemplates(),
          const SizedBox(height: 16),
          _buildCategoryFilter(),
          const SizedBox(height: 16),
          _buildPermissionsList(),
        ],
      ),
    );
  }

  Widget _buildUserCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: _getRoleColor(selectedUser!.role),
              child: Text(selectedUser!.name[0], style: const TextStyle(fontSize: 24, color: Colors.white)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(selectedUser!.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(selectedUser!.email, style: const TextStyle(fontSize: 14)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildRoleBadge(selectedUser!.role),
                      const SizedBox(width: 8),
                      if (selectedUser!.isVerified)
                        Chip(label: const Text('Verified', style: TextStyle(fontSize: 10)), 
                          backgroundColor: Colors.green, labelStyle: const TextStyle(color: Colors.white)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTemplates() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('⚡ Quick Templates', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: PermissionTemplate.getTemplates().map((template) {
                return ActionChip(
                  label: Text(template.name),
                  onPressed: () => _showTemplateDialog(template),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            label: const Text('All'),
            selected: filterCategory == null,
            onSelected: (_) => setState(() => filterCategory = null),
          ),
          const SizedBox(width: 8),
          ...PermissionCategory.values.map((cat) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text(_getCategoryName(cat)),
                selected: filterCategory == cat,
                onSelected: (_) => setState(() => filterCategory = cat),
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildPermissionsList() {
    final permissions = filterCategory != null
        ? Permissions.getByCategory(filterCategory!)
        : Permissions.getAllPermissions();
    
    final grouped = <PermissionCategory, List<Permission>>{};
    for (var p in permissions) {
      grouped.putIfAbsent(p.category, () => []).add(p);
    }

    return Column(
      children: grouped.entries.map((entry) {
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: ExpansionTile(
            title: Row(
              children: [
                Icon(_getCategoryIcon(entry.key)),
                const SizedBox(width: 12),
                Text(_getCategoryName(entry.key), style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Chip(label: Text('${entry.value.length}'), labelStyle: const TextStyle(fontSize: 12)),
              ],
            ),
            initiallyExpanded: filterCategory == entry.key,
            children: entry.value.map((perm) {
              final has = selectedUser!.permissions.contains(perm.id);
              return Container(
                color: perm.isCritical ? Colors.red[50] : null,
                child: CheckboxListTile(
                  title: Row(
                    children: [
                      Expanded(child: Text(perm.name)),
                      if (perm.isCritical)
                        const Chip(
                          label: Text('Critical', style: TextStyle(fontSize: 10)),
                          backgroundColor: Colors.red,
                          labelStyle: TextStyle(color: Colors.white),
                        ),
                    ],
                  ),
                  subtitle: Text(perm.description),
                  value: has,
                  onChanged: (val) => _togglePermission(perm.id, val!),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRoleBadge(UserRole role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _getRoleColor(role).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(role.name.toUpperCase(), 
        style: TextStyle(color: _getRoleColor(role), fontWeight: FontWeight.bold, fontSize: 10)),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin: return Colors.purple;
      case UserRole.seller: return Colors.orange;
      case UserRole.customer: return Colors.blue;
    }
  }

  IconData _getCategoryIcon(PermissionCategory cat) {
    switch (cat) {
      case PermissionCategory.users: return Icons.people;
      case PermissionCategory.products: return Icons.inventory;
      case PermissionCategory.orders: return Icons.shopping_cart;
      case PermissionCategory.payments: return Icons.payment;
      case PermissionCategory.reports: return Icons.bar_chart;
      case PermissionCategory.marketing: return Icons.campaign;
      case PermissionCategory.settings: return Icons.settings;
    }
  }

  String _getCategoryName(PermissionCategory cat) {
    switch (cat) {
      case PermissionCategory.users: return 'User Management';
      case PermissionCategory.products: return 'Product Management';
      case PermissionCategory.orders: return 'Order Management';
      case PermissionCategory.payments: return 'Payment Management';
      case PermissionCategory.reports: return 'Reports & Analytics';
      case PermissionCategory.marketing: return 'Marketing';
      case PermissionCategory.settings: return 'Settings';
    }
  }

  void _togglePermission(String permId, bool value) {
    final provider = context.read<PermissionProvider>();
    if (value) {
      provider.addPermission(selectedUser!.id, permId).then((success) {
        if (success) {
          setState(() {
            selectedUser = selectedUser!.copyWith(
              permissions: [...selectedUser!.permissions, permId],
            );
          });
          _showSnackBar('✅ Permission added');
        }
      });
    } else {
      provider.removePermission(selectedUser!.id, permId).then((success) {
        if (success) {
          setState(() {
            selectedUser = selectedUser!.copyWith(
              permissions: selectedUser!.permissions.where((p) => p != permId).toList(),
            );
          });
          _showSnackBar('❌ Permission removed');
        }
      });
    }
  }

  void _showTemplateDialog(PermissionTemplate template) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Apply ${template.name}?'),
        content: Text('${template.description}\n\n'
            'This will replace current permissions with ${template.permissions.length} permissions.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              context.read<PermissionProvider>()
                  .updateUserPermissions(selectedUser!.id, template.permissions)
                  .then((success) {
                if (success) {
                  setState(() {
                    selectedUser = selectedUser!.copyWith(permissions: template.permissions);
                  });
                  _showSnackBar('✅ Template applied: ${template.name}');
                }
              });
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );
  }
}
