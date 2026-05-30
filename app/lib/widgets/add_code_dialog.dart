import 'package:IRRemote/providers/code_storage.dart';
import 'package:IRRemote/widgets/send_code_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddCodeDialog extends ConsumerStatefulWidget {
  const AddCodeDialog(this.code, {super.key});
  final IRCode code;

  @override
  ConsumerState<AddCodeDialog> createState() => _AddCodeDialogState();
}

class _AddCodeDialogState extends ConsumerState<AddCodeDialog> {
  final nameCtl = TextEditingController();

  bool _loading = false;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                "Save code",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameCtl,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  setState(() => _loading = true);
                  try {
                    await ref
                        .read(codeStorageProvider.notifier)
                        .addCode(nameCtl.text, widget.code);
                    if (mounted) {
                      Navigator.pop(context);
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Failed to save code: $e")),
                      );
                    }
                  } finally {
                    if (mounted) {
                      setState(() => _loading = false);
                    }
                  }
                },
                child: _loading
                    ? SizedBox(
                        height: 15,
                        width: 15,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text("Save"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
