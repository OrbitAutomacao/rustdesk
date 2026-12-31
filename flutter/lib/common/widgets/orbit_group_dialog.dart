import 'dart:convert';

import 'package:bot_toast/bot_toast.dart';
import 'package:flutter/material.dart';

import '../../common.dart';
import '../../models/platform_model.dart';
import '../../utils/http_service.dart' as http;
import '../formatter/id_formatter.dart';
import 'orbit_group_form.dart';

const _kSaveError = 'Não foi possível salvar o grupo. Tente de novo.';

/// Calls the same API as the web portal, with the token of this login. The
/// server allows administrators only and hides other people's private groups.
Future<dynamic> _adminApi(String path,
    {Map<String, String>? query, Map<String, dynamic>? body}) async {
  final uri = Uri.parse('${await bind.mainGetApiServer()}/api/admin/$path')
      .replace(queryParameters: query);
  final headers = {
    'api-token': bind.mainGetLocalOption(key: 'access_token'),
    'Content-Type': 'application/json',
  };
  final http.Response resp;
  try {
    resp = body == null
        ? await http.get(uri, headers: headers)
        : await http.post(uri, headers: headers, body: jsonEncode(body));
  } catch (e) {
    debugPrint('admin api $path: $e');
    throw 'Sem conexão com o servidor. Confira a internet e tente de novo.';
  }
  final dynamic json;
  try {
    json = jsonDecode(decode_http_response(resp));
  } catch (e) {
    debugPrint('admin api $path: HTTP ${resp.statusCode}');
    throw _kSaveError;
  }
  if (resp.statusCode == 200 && json is Map && json['code'] == 0) {
    return json['data'];
  }
  debugPrint('admin api $path: HTTP ${resp.statusCode} $json');
  if (resp.statusCode == 401 || (json is Map && json['code'] == 403)) {
    throw 'Sem permissão. Entre com um usuário administrador e tente de novo.';
  }
  throw _kSaveError;
}

Future<List<OrbitDeviceGroup>> _loadGroups() async {
  final data = await _adminApi('device_group/list',
      query: {'page': '1', 'page_size': '999'});
  final list = data is Map ? data['list'] : null;
  final groups = list is List
      ? list
          .map(OrbitDeviceGroup.fromJson)
          .whereType<OrbitDeviceGroup>()
          .toList()
      : <OrbitDeviceGroup>[];
  groups.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  return groups;
}

/// The group with this name, created now if there is none yet.
Future<int> _findOrCreate(String name) async {
  final existing = (await _loadGroups()).named(name);
  if (existing != null) return existing.id;
  await _adminApi('device_group/create', body: {'name': name});
  final created = (await _loadGroups()).named(name);
  if (created == null) throw _kSaveError;
  return created.id;
}

/// Returns false when the machine has no user on the server: the group tab
/// lists only machines that have one.
Future<bool> _assign(String peerId, int groupId) async {
  final data = await _adminApi('peer/list',
      query: {'page': '1', 'page_size': '999', 'id': peerId});
  final peer = orbitPeer(data is Map ? data['list'] : null, peerId);
  if (peer == null) {
    throw 'Este computador ainda não aparece no servidor. Abra o programa nele e tente de novo.';
  }
  await _adminApi('peer/update',
      body: {'row_id': peer['row_id'], 'group_id': groupId});
  return peer['user_id'] != 0;
}

/// Creates a device group and, when [peerId] is given, moves that machine to
/// the new group or to an existing one.
void orbitGroupDialog({String? peerId}) async {
  var groups = <OrbitDeviceGroup>[];
  if (peerId != null) {
    try {
      groups = await _loadGroups();
    } catch (e) {
      BotToast.showText(text: '$e', contentColor: Colors.red);
      return;
    }
  }
  int? selected;
  for (final peer in gFFI.groupModel.peers) {
    if (peer.id == peerId) selected = groups.named(peer.device_group_name)?.id;
  }
  final nameController = TextEditingController();
  var saving = false;

  gFFI.dialogManager.show((setState, close, context) {
    submit() async {
      if (saving) return;
      final name = nameController.text.trim();
      if (name.isEmpty && (peerId == null || selected == null)) {
        BotToast.showText(
            text: peerId == null
                ? 'Digite o nome do grupo.'
                : 'Escolha um grupo ou digite o nome de um novo.',
            contentColor: Colors.red);
        return;
      }
      setState(() => saving = true);
      try {
        final target = name.isEmpty ? selected : await _findOrCreate(name);
        var message = 'Grupo criado';
        if (peerId != null && target != null) {
          message = await _assign(peerId, target)
              ? 'Grupo do computador salvo'
              : 'Grupo salvo. Para o computador aparecer na aba de grupos, defina um usuário para ele no site.';
        }
        close();
        showToast(message, timeout: const Duration(seconds: 6));
        gFFI.groupModel.pull(quiet: true);
      } catch (e) {
        setState(() => saving = false);
        BotToast.showText(text: '$e', contentColor: Colors.red);
      }
    }

    return CustomAlertDialog(
      title: Text(peerId == null
          ? 'Novo grupo'
          : 'Grupo do computador ${formatID(peerId)}'),
      content: OrbitGroupForm(
        groups: peerId == null ? null : groups,
        selected: selected,
        onSelected: (id) => selected = id,
        nameController: nameController,
        saving: saving,
      ),
      actions: [
        dialogButton('Cancel',
            icon: const Icon(Icons.close_rounded),
            onPressed: close,
            isOutline: true),
        dialogButton('OK',
            icon: const Icon(Icons.done_rounded),
            onPressed: saving ? null : submit),
      ],
      onSubmit: submit,
      onCancel: close,
    );
  });
}
