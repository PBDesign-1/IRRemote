import 'package:IRRemote/providers/ble_conection_provider.dart';
import 'package:flutter/material.dart';

class NotConnectedWidget extends StatelessWidget {
  const NotConnectedWidget(this.connectionActions, {super.key});

  final ConnectionNotifier connectionActions;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.bluetooth_disabled, size: 80),
            Text(
              "Not connected",
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: connectionActions.init,
              style: ButtonStyle(
                backgroundColor: WidgetStateColor.resolveWith(
                  (states) => Theme.of(context).colorScheme.primary,
                ),
                foregroundColor: WidgetStateColor.resolveWith(
                  (states) => Theme.of(context).colorScheme.onPrimary,
                ),
              ),
              child: Text("Connect"),
            ),
          ],
        ),
      ),
    );
  }
}
