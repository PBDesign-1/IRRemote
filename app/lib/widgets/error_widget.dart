import 'package:IRRemote/providers/ble_conection_provider.dart';
import 'package:IRRemote/types/ble_state.dart';
import 'package:flutter/material.dart';

class ErrorDisplay extends StatelessWidget {
  const ErrorDisplay(this.connectionState, this.connectionActions, {super.key});

  final BleState connectionState;
  final ConnectionNotifier connectionActions;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              connectionState.error ?? "Unknown error",
              style: const TextStyle(color: Colors.red, fontSize: 30),
            ),
            SizedBox(height: 20),
            OutlinedButton(
              onPressed: connectionActions.init,
              style: ButtonStyle(
                foregroundColor: WidgetStateColor.resolveWith(
                  (states) => Colors.white,
                ),
              ),
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }
}
