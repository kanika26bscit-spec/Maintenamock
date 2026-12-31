import 'package:flutter/material.dart';
import '../models/community_member.dart';
import '../models/maintenance_task.dart';

class MembersScreen extends StatefulWidget {
  final List<CommunityMember> members;
  final List<MaintenanceTask> tasks;
  final ValueChanged<CommunityMember> onAddMember;
  final ValueChanged<CommunityMember> onUpdateMember;
  final ValueChanged<String> onRemoveMember;

  const MembersScreen({
    super.key,
    required this.members,
    required this.tasks,
    required this.onAddMember,
    required this.onUpdateMember,
    required this.onRemoveMember,
  });

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  String _search = '';

  List<CommunityMember> get _filtered {
    final q = _search.trim().toLowerCase();
    if (q.isEmpty) return widget.members;
    return widget.members.where((m) {
      return m.name.toLowerCase().contains(q) ||
          m.role.toLowerCase().contains(q) ||
          m.email.toLowerCase().contains(q) ||
          m.phone.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _showMemberDialog({CommunityMember? existing}) async {
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final roleCtrl = TextEditingController(text: existing?.role ?? '');
    final emailCtrl = TextEditingController(text: existing?.email ?? '');
    final phoneCtrl = TextEditingController(text: existing?.phone ?? '');
    final zoneCtrl = TextEditingController(text: existing?.unitOrZone ?? '');

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'Add Community Member' : 'Edit Member'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name *'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: roleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Role / Specialty',
                    hintText: 'e.g., HVAC Technician, Electrician',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: zoneCtrl,
                  decoration: const InputDecoration(labelText: 'Zone / Unit'),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameCtrl.text.trim().isEmpty) return;
              final member = CommunityMember(
                id: existing?.id ??
                    DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtrl.text.trim(),
                role: roleCtrl.text.trim().isEmpty
                    ? 'Maintenance Staff'
                    : roleCtrl.text.trim(),
                email: emailCtrl.text.trim(),
                phone: phoneCtrl.text.trim(),
                unitOrZone: zoneCtrl.text.trim().isEmpty
                    ? 'General'
                    : zoneCtrl.text.trim(),
              );
              if (existing == null) {
                widget.onAddMember(member);
              } else {
                widget.onUpdateMember(member);
              }
              Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Add' : 'Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final members = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Community Members',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: FilledButton.icon(
              onPressed: () => _showMemberDialog(),
              icon: const Icon(Icons.person_add_outlined, size: 18),
              label: const Text('Add Member'),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Search members by name, role, email, or phone...',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: members.isEmpty
                  ? const Center(child: Text('No members found.'))
                  : ListView.separated(
                      itemCount: members.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final m = members[index];
                        final assigned = widget.tasks
                            .where((t) => t.assignedTo == m.name)
                            .toList();
                        final activeCount = assigned
                            .where((t) => t.status != TaskStatus.completed)
                            .length;
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text(m.name[0].toUpperCase()),
                            ),
                            title: Text(
                              '${m.name} · ${m.role}',
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${m.email} · ${m.phone} · Zone: ${m.unitOrZone}\nAssigned: ${assigned.length} tasks ($activeCount active)',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit_outlined),
                                  tooltip: 'Edit member',
                                  onPressed: () =>
                                      _showMemberDialog(existing: m),
                                ),
                                IconButton(
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    color: Color(0xFFEF4444),
                                  ),
                                  tooltip: 'Remove member',
                                  onPressed: () => widget.onRemoveMember(m.id),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
