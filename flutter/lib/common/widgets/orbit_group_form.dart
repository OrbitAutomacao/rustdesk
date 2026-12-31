import 'package:flutter/material.dart';

class OrbitDeviceGroup {
  final int id;
  final String name;

  const OrbitDeviceGroup(this.id, this.name);

  static OrbitDeviceGroup? fromJson(dynamic json) =>
      json is Map && json['id'] is int && json['name'] is String
          ? OrbitDeviceGroup(json['id'], json['name'])
          : null;
}

extension OrbitDeviceGroups on Iterable<OrbitDeviceGroup> {
  OrbitDeviceGroup? named(String name) {
    final key = name.trim().toLowerCase();
    for (final group in this) {
      if (group.name.trim().toLowerCase() == key) return group;
    }
    return null;
  }
}

/// The machine whose ID is exactly [id]. The server filters by
/// part of the ID, so its list can bring other machines too.
Map? orbitPeer(dynamic list, String id) {
  if (list is! List) return null;
  for (final peer in list) {
    if (peer is Map && peer['id'] == id && peer['row_id'] is int) {
      return peer;
    }
  }
  return null;
}

class OrbitGroupForm extends StatelessWidget {
  /// Null hides the list, leaving only the name of a new group.
  final List<OrbitDeviceGroup>? groups;
  final int? selected;
  final ValueChanged<int?> onSelected;
  final TextEditingController nameController;
  final bool saving;

  const OrbitGroupForm({
    Key? key,
    required this.groups,
    required this.selected,
    required this.onSelected,
    required this.nameController,
    this.saving = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final groups = this.groups;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (groups != null) ...[
          DropdownButtonFormField<int>(
            value: selected,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Grupo'),
            items: groups
                .map((g) => DropdownMenuItem(
                    value: g.id,
                    child: Text(g.name, overflow: TextOverflow.ellipsis)))
                .toList(),
            onChanged: saving ? null : onSelected,
          ),
          const SizedBox(height: 16),
        ],
        TextField(
          controller: nameController,
          autofocus: groups == null,
          enabled: !saving,
          maxLength: 60,
          decoration: InputDecoration(
            labelText:
                groups == null ? 'Nome do grupo' : 'Ou crie um grupo novo',
            hintText: 'Ex.: Mercados',
          ),
        ),
        if (saving) const LinearProgressIndicator(),
      ],
    );
  }
}
