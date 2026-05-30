import 'package:flutter_blue_plus/flutter_blue_plus.dart';

enum BleStatus { idle, scanning, found, connecting, connected, error }

class BleState {
  final BleStatus status;
  final BluetoothDevice? device;
  final BluetoothCharacteristic? characteristic;
  final String? error;

  const BleState({
    this.status = BleStatus.idle,
    this.device,
    this.characteristic,
    this.error,
  });

  BleState copyWith({
    BleStatus? status,
    BluetoothDevice? device,
    BluetoothCharacteristic? characteristic,
    String? error,
    bool clearError = false,
  }) => BleState(
    status: status ?? this.status,
    device: device ?? this.device,
    characteristic: characteristic ?? this.characteristic,
    error: clearError ? null : error ?? this.error,
  );

  bool get isConnected => status == BleStatus.connected;
}
