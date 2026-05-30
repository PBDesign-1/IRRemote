import 'package:IRRemote/providers/code_storage.dart';
import 'package:IRRemote/widgets/code_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CodeStorage extends ConsumerStatefulWidget {
  const CodeStorage({super.key});

  @override
  ConsumerState<CodeStorage> createState() => _CodeStorageState();
}

class _CodeStorageState extends ConsumerState<CodeStorage> {
  @override
  Widget build(BuildContext context) {
    final codes = ref.watch(codeStorageProvider);

    if (codes.isEmpty) {
      return const Center(child: Text("Nothing saved yet"));
    }
    return Padding(
      padding: const EdgeInsets.all(10),
      child: ListView.builder(
        itemBuilder: (context, index) => CodeItem(codes[index]),
        itemCount: codes.length,
      ),
    );
  }
}
