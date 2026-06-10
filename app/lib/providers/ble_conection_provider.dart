import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:ir32/types/ble_state.dart';
import 'package:ir32/widgets/send_code_widget.dart';

const serviceUUID = "4fafc201-1fb5-459e-8fcc-c5c9c331914b";
const characteristicUUID = "beb5483e-36e1-4688-b7f5-ea07361b26a8";

class ConnectionNotifier extends StateNotifier<BleState> {
  ConnectionNotifier() : super(BleState());

  static const Duration scanTimeout = Duration(seconds: 15);
  static const Duration connectTimeout = Duration(seconds: 15);

  void _setError(String message) {
    state = state.copyWith(status: BleStatus.error, error: message);
  }

  String _formatError(Object error) {
    if (error is TimeoutException) {
      return error.message ?? 'Operation timed out';
    }

    return error.toString();
  }

  Future<void> init() async {
    state = const BleState();

    try {
      final enabled = await enable();
      if (!enabled) return;

      await scan();

      if (state.status == BleStatus.error) {
        return;
      }

      if (state.device != null) {
        await connect();
      } else {
        _setError(
          'No ESP32_Universal_IR found within ${scanTimeout.inSeconds} seconds',
        );
      }
    } catch (error) {
      _setError(_formatError(error));
    }
  }

  Future<bool> enable() async {
    if (await FlutterBluePlus.isSupported == false) {
      _setError('Bluetooth is not supported on this device');
      return false;
    }

    try {
      final currentState = await FlutterBluePlus.adapterState.first;

      if (currentState == BluetoothAdapterState.on) {
        return true;
      }

      if (!kIsWeb && Platform.isAndroid) {
        await FlutterBluePlus.turnOn();
      }

      await FlutterBluePlus.adapterState
          .firstWhere((state) => state == BluetoothAdapterState.on)
          .timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw TimeoutException('Bluetooth was not enabled in time');
            },
          );

      return true;
    } catch (error) {
      _setError(_formatError(error));
      return false;
    }
  }

  Future<void> scan() async {
    state = state.copyWith(status: BleStatus.scanning, clearError: true);

    bool foundDevice = false;

    final subscription = FlutterBluePlus.onScanResults.listen(
      (results) {
        if (results.isNotEmpty) {
          final ScanResult r = results.last;
          foundDevice = true;

          state = state.copyWith(
            device: r.device,
            status: BleStatus.found,
            clearError: true,
          );
        }
      },
      onError: (error) {
        _setError('Scan failed: ${_formatError(error)}');
      },
    );

    FlutterBluePlus.cancelWhenScanComplete(subscription);

    try {
      await FlutterBluePlus.startScan(
        withNames: ['ESP32_Universal_IR'],
        timeout: scanTimeout,
      );

      await FlutterBluePlus.isScanning.where((val) => val == false).first;

      if (!foundDevice && state.status != BleStatus.error) {
        _setError(
          'No ESP32_Universal_IR found within ${scanTimeout.inSeconds} seconds',
        );
      }
    } on TimeoutException catch (error) {
      await FlutterBluePlus.stopScan();
      _setError(_formatError(error));
    } catch (error) {
      await FlutterBluePlus.stopScan();
      _setError('Scan failed: ${_formatError(error)}');
    } finally {
      await subscription.cancel();
    }
  }

  Future<void> connect() async {
    if (state.device == null) {
      return;
    }
    state = state.copyWith(status: BleStatus.connecting, clearError: true);

    BluetoothDevice device = state.device!;

    final subscription = device.connectionState.listen((
      BluetoothConnectionState connection,
    ) async {
      if (connection == BluetoothConnectionState.disconnected) {
        state = const BleState();
      }
    });

    // cleanup: cancel subscription when disconnected
    //   - [delayed] This option is only meant for `connectionState` subscriptions.
    //     When `true`, we cancel after a small delay. This ensures the `connectionState`
    //     listener receives the `disconnected` event.
    //   - [next] if true, the the stream will be canceled only on the *next* disconnection,
    //     not the current disconnection. This is useful if you setup your subscriptions
    //     before you connect.
    device.cancelWhenDisconnected(subscription, delayed: true, next: true);

    try {
      await device
          .connect(license: License.free)
          .timeout(
            connectTimeout,
            onTimeout: () async {
              if (device.isConnected) {
                try {
                  await device.disconnect();
                } catch (_) {}
              }

              throw TimeoutException(
                'Connection timed out after ${connectTimeout.inSeconds} seconds',
              );
            },
          );

      final services = await device.discoverServices().timeout(connectTimeout);
      BluetoothCharacteristic? found;

      for (final s in services) {
        if (s.serviceUuid.toString() == serviceUUID) {
          for (final c in s.characteristics) {
            if (c.characteristicUuid.toString() == characteristicUUID) {
              found = c;
              break;
            }
          }
        }
      }

      if (found == null) {
        _setError('Characteristic not found');
        return;
      }

      state = state.copyWith(
        status: BleStatus.connected,
        characteristic: found,
        clearError: true,
      );
    } on TimeoutException catch (error) {
      _setError(_formatError(error));
    } catch (error) {
      _setError('Connection failed: ${_formatError(error)}');
    } finally {
      await subscription.cancel();
    }

    // // Disconnect from device
    // await device.disconnect();

    // // cancel to prevent duplicate listeners
    // subscription.cancel();
  }

  Future<void> sendCommand(IRCode irCode) async {
    if (state.characteristic == null) return;
    await state.characteristic!.write(
      irCode.command.codeUnits,
      withoutResponse: false,
    );
  }

  Future<void> disconnect() async {
    if (state.device != null && state.device!.isConnected) {
      await state.device!.disconnect();
      state = const BleState();
    }
  }
}

final connectionProvider = StateNotifierProvider<ConnectionNotifier, BleState>((
  ref,
) {
  return ConnectionNotifier();
});
