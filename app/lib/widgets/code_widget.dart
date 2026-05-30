import 'package:IRRemote/providers/ble_conection_provider.dart';
import 'package:IRRemote/providers/code_storage.dart';
import 'package:IRRemote/widgets/send_code_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CodeItem extends ConsumerStatefulWidget {
  const CodeItem(this.code, {super.key});

  final IRCode code;

  @override
  ConsumerState<CodeItem> createState() => _CodeItemState();
}

class _CodeItemState extends ConsumerState<CodeItem> {
  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(widget.code.name ?? "Unknown"),
      subtitle: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        spacing: 10,
        children: [Text(widget.code.hex), Text(widget.code.protocol.name)],
      ),
      leading: IconButton(
        onPressed: () async {
          await ref.read(connectionProvider.notifier).sendCommand(widget.code);
        },
        icon: Icon(Icons.play_circle_outline_outlined),
      ),
      trailing: IconButton(
        onPressed: () async {
          await ref.read(codeStorageProvider.notifier).deleteCode(widget.code);
        },
        icon: Icon(Icons.delete),
      ),
      tileColor: Color.fromARGB(20, 255, 255, 255),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(20)),
      ),
    );
  }
}
