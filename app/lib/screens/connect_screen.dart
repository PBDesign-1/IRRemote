import 'package:IRRemote/providers/ble_conection_provider.dart';
import 'package:IRRemote/widgets/code_storage.dart';
import 'package:IRRemote/widgets/error_widget.dart';
import 'package:IRRemote/widgets/loading_widget.dart';
import 'package:IRRemote/widgets/not_connected_widget.dart';
import 'package:IRRemote/widgets/send_code_widget.dart';
import 'package:IRRemote/types/ble_state.dart';
import 'package:flutter/material.dart' hide ConnectionState;
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ConnectScreen extends ConsumerStatefulWidget {
  const ConnectScreen({super.key});

  @override
  ConsumerState<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends ConsumerState<ConnectScreen> {
  String screenState = "send";

  @override
  void initState() {
    super.initState();
    ref.read(connectionProvider.notifier).init();
  }

  @override
  Widget build(BuildContext context) {
    final BleState connectionState = ref.watch(connectionProvider);
    final ConnectionNotifier connectionActions = ref.read(
      connectionProvider.notifier,
    );

    Widget content;

    switch (connectionState.status) {
      case BleStatus.idle:
        content = NotConnectedWidget(connectionActions);
        break;
      case BleStatus.found:
      case BleStatus.scanning:
      case BleStatus.connecting:
        String label = "Found";
        if (BleStatus.scanning == connectionState.status) {
          label = "Scanning...";
        } else if (BleStatus.connecting == connectionState.status) {
          label = "Connecting...";
        }

        content = LoadingWidget(label);
        break;
      case BleStatus.error:
        content = ErrorDisplay(connectionState, connectionActions);
        break;
      case BleStatus.connected:
        content = Column(
          children: [
            SizedBox(
              width: 200,
              child: SegmentedButton(
                segments: [
                  ButtonSegment(label: Text("Send"), value: "send"),
                  ButtonSegment(label: Text("Storage"), value: "storage"),
                ],
                selected: {screenState},
                expandedInsets: EdgeInsets.symmetric(vertical: 30),
                showSelectedIcon: false,
                multiSelectionEnabled: false,
                onSelectionChanged: (p0) {
                  setState(() {
                    screenState = p0.first;
                  });
                },
              ),
            ),
            if (screenState == "send")
              Expanded(child: SendCodeScreen(connectionActions.sendCommand)),
            if (screenState == "storage") Expanded(child: CodeStorage()),
          ],
        );
        break;
    }

    return Scaffold(body: SafeArea(child: content));
  }
}
