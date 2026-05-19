import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'child.dart';
import 'children_repository.dart';

class ChildrenPage extends StatefulWidget {
  const ChildrenPage({
    super.key,
    required this.orgId,
    required this.isEditor,
  });

  final String orgId;
  final bool isEditor;

  @override
  State<ChildrenPage> createState() => _ChildrenPageState();
}

class _ChildrenPageState extends State<ChildrenPage> {
  late final ChildrenRepository _repository;

  @override
  void initState() {
    super.initState();
    _repository = ChildrenRepository();
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  void _showAddEditDialog({Child? child}) {
    showDialog(
      context: context,
      builder: (_) => AddEditChildDialog(
        child: child,
        orgId: widget.orgId,
        repository: _repository,
      ),
    );
  }

  Future<void> _deleteChild(Child child) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete child'),
        content: Text('Are you sure you want to delete ${child.name}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _repository.deleteChild(orgId: widget.orgId, childId: child.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Children'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: _signOut,
          ),
        ],
      ),
      body: StreamBuilder<List<Child>>(
        stream: _repository.watchChildren(widget.orgId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final children = snapshot.data ?? [];

          if (children.isEmpty) {
            return const Center(child: Text('No children yet.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: children.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final child = children[index];
              return _ChildTile(
                child: child,
                isEditor: widget.isEditor,
                onEdit: () => _showAddEditDialog(child: child),
                onDelete: () => _deleteChild(child),
              );
            },
          );
        },
      ),
      floatingActionButton: widget.isEditor
          ? FloatingActionButton(
              onPressed: () => _showAddEditDialog(),
              child: const Icon(Icons.add),
            )
          : null,
    );
  }
}

class _ChildTile extends StatelessWidget {
  const _ChildTile({
    required this.child,
    required this.isEditor,
    required this.onEdit,
    required this.onDelete,
  });

  final Child child;
  final bool isEditor;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    return Card(
      child: ListTile(
        title: Text(child.name),
        subtitle: Text(
          'Born: ${dateFormat.format(child.dateOfBirth)}  •  '
          'Joined: ${dateFormat.format(child.dateJoined)}',
        ),
        trailing: isEditor
            ? Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: onEdit,
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: onDelete,
                  ),
                ],
              )
            : null,
      ),
    );
  }
}

class AddEditChildDialog extends StatefulWidget {
  const AddEditChildDialog({
    super.key,
    this.child,
    required this.orgId,
    required this.repository,
  });

  final Child? child;
  final String orgId;
  final ChildrenRepository repository;

  @override
  State<AddEditChildDialog> createState() => _AddEditChildDialogState();
}

class _AddEditChildDialogState extends State<AddEditChildDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  DateTime? _dateOfBirth;
  DateTime? _dateJoined;
  bool _isSaving = false;

  bool get _isEditing => widget.child != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.child?.name);
    _dateOfBirth = widget.child?.dateOfBirth;
    _dateJoined = widget.child?.dateJoined;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({
    required DateTime? current,
    required ValueChanged<DateTime> onPicked,
  }) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: current ?? DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (picked != null) onPicked(picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_dateOfBirth == null || _dateJoined == null) return;

    setState(() => _isSaving = true);

    try {
      if (_isEditing) {
        await widget.repository.updateChild(
          orgId: widget.orgId,
          child: widget.child!,
          name: _nameController.text.trim(),
          dateOfBirth: _dateOfBirth!,
          dateJoined: _dateJoined!,
        );
      } else {
        await widget.repository.addChild(
          orgId: widget.orgId,
          name: _nameController.text.trim(),
          dateOfBirth: _dateOfBirth!,
          dateJoined: _dateJoined!,
        );
      }
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('dd MMM yyyy');
    return AlertDialog(
      title: Text(_isEditing ? 'Edit child' : 'Add child'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Enter a name' : null,
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _dateOfBirth != null
                    ? 'Born: ${dateFormat.format(_dateOfBirth!)}'
                    : 'Date of birth',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _pickDate(
                current: _dateOfBirth,
                onPicked: (d) => setState(() => _dateOfBirth = d),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _dateJoined != null
                    ? 'Joined: ${dateFormat.format(_dateJoined!)}'
                    : 'Date joined',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () => _pickDate(
                current: _dateJoined,
                onPicked: (d) => setState(() => _dateJoined = d),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving
              ? const SizedBox(
                  height: 16,
                  width: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}
