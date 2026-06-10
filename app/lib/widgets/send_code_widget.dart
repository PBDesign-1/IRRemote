import 'package:ir32/widgets/add_code_dialog.dart';
import 'package:flutter/material.dart';
import 'package:ir32/types/ir_protocol_catalog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

const uuid = Uuid();

class IRCode {
  final IrProtocolEntry protocol;
  final String hex;
  final String? name;
  final String? id;

  String get command {
    return "${protocol.name},$hex,$bits";
  }

  int get bits {
    return hex.length * 4;
  }

  Map<String, Object?> toJson(String name) {
    return {
      'id': uuid.v4(),
      'name': name,
      'hex': hex,
      'protocol': protocol.name,
    };
  }

  IRCode(this.protocol, this.hex, {this.name, this.id});
}

class SendCodeScreen extends ConsumerStatefulWidget {
  const SendCodeScreen(this.sendCode, {super.key});

  final Future<void> Function(IRCode irCode) sendCode;

  @override
  ConsumerState<SendCodeScreen> createState() => _SendCodeScreenState();
}

class _SendCodeScreenState extends ConsumerState<SendCodeScreen> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController protocolController = TextEditingController();
  final TextEditingController hexController = TextEditingController();

  bool _isLoading = false;

  IRCode getIRCode() {
    String protocolName = protocolController.text.trim();
    IrProtocolEntry protocol = irProtocolCatalog.firstWhere(
      (p) => p.name == protocolName,
    );

    String hex = hexController.text.trim();
    if (hex.startsWith("0x") || hex.startsWith("0X")) {
      hex = hex.substring(2);
    }

    // if (protocol.isEmpty || hex.isEmpty) {
    //   ScaffoldMessenger.of(context).showSnackBar(
    //     const SnackBar(
    //       content: Text(
    //         "Protocol and hex code are required",
    //       ),
    //     ),
    //   );
    //   return;
    // }

    return IRCode(protocol, hex);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Autocomplete<IrProtocolEntry>(
                  displayStringForOption: (option) => option.name,
                  fieldViewBuilder:
                      (
                        context,
                        textEditingController,
                        focusNode,
                        onFieldSubmitted,
                      ) => TextField(
                        key: const Key("Protocol"),
                        decoration: const InputDecoration(
                          label: Text("Protocol"),
                        ),
                        focusNode: focusNode,
                        controller: textEditingController,
                        onTapOutside: (_) => focusNode.unfocus(),
                        keyboardType: TextInputType.text,
                      ),

                  optionsBuilder: (textEditingValue) {
                    final query = textEditingValue.text.trim().toLowerCase();

                    if (query.isEmpty) {
                      return irProtocolCatalog;
                    }

                    return irProtocolCatalog.where(
                      (protocol) =>
                          protocol.searchText.toLowerCase().contains(query),
                    );
                  },
                  onSelected: (option) {
                    protocolController.text = option.name;
                  },
                ),
                const SizedBox(height: 10),
                TextField(
                  key: const Key("HexCode"),
                  controller: hexController,
                  decoration: const InputDecoration(label: Text("Hex code")),
                  onTapOutside: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  keyboardType: TextInputType.text,
                ),
                const SizedBox(height: 50),
                Row(
                  spacing: 20,
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor: WidgetStateColor.resolveWith((
                            states,
                          ) {
                            return Theme.of(context).colorScheme.primary;
                          }),
                          foregroundColor: WidgetStateColor.resolveWith(
                            (states) => Colors.white,
                          ),
                        ),

                        onPressed: () async {
                          IRCode irCode = getIRCode();

                          setState(() {
                            _isLoading = true;
                          });

                          try {
                            await widget.sendCode(irCode);
                          } catch (e) {
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Failed to send code: $e"),
                              ),
                            );
                          } finally {
                            if (!mounted) return;
                            setState(() {
                              _isLoading = false;
                            });
                          }
                        },
                        child: _isLoading
                            ? SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text("Send"),
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AddCodeDialog(getIRCode()),
                        );
                      },
                      icon: Icon(Icons.save),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
