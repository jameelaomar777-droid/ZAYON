import 'package:flutter/services.dart';
import '../models/game_profile.dart';

class DeviceInfoData {
  final String model;
  final String manufacturer;
  final int totalRamMb;
  final int availRamMb;
  final int cpuCores;
  final int dpi;
  final double refreshRate;
  final double batteryTemp;
  final int batteryLevel;

  DeviceInfoData({
    required this.model,
    required this.manufacturer,
    required this.totalRamMb,
    required this.availRamMb,
    required this.cpuCores,
    required this.dpi,
    required this.refreshRate,
    required this.batteryTemp,
    required this.batteryLevel,
  });

  factory DeviceInfoData.fromMap(Map<dynamic, dynamic> map) {
    return DeviceInfoData(
      model: map['model']?.toString() ?? 'Android',
      manufacturer: map['manufacturer']?.toString() ?? '',
      totalRamMb: (map['totalRamMb'] as num?)?.toInt() ?? 4096,
      availRamMb: (map['availRamMb'] as num?)?.toInt() ?? 2048,
      cpuCores: (map['cpuCores'] as num?)?.toInt() ?? 8,
      dpi: (map['dpi'] as num?)?.toInt() ?? 420,
      refreshRate: (map['refreshRate'] as num?)?.toDouble() ?? 60.0,
      batteryTemp: (map['batteryTemp'] as num?)?.toDouble() ?? 34.0,
      batteryLevel: (map['batteryLevel'] as num?)?.toInt() ?? 80,
    );
  }
}

class DeviceBridge {
  static const MethodChannel _channel = MethodChannel('com.zayon.optimizer/core');

  static Future<DeviceInfoData> getDeviceStats() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>('getDeviceStats');
      if (result != null) {
        return DeviceInfoData.fromMap(result);
      }
    } catch (_) {}
    return DeviceInfoData(
      model: 'جهاز أندرويد',
      manufacturer: 'Android',
      totalRamMb: 6144,
      availRamMb: 3072,
      cpuCores: 8,
      dpi: 440,
      refreshRate: 90.0,
      batteryTemp: 35.0,
      batteryLevel: 85,
    );
  }

  static Future<Map<String, dynamic>> boostMemory() async {
    try {
      final result = await _channel.invokeMethod<Map<dynamic, dynamic>>('boostMemory');
      return {
        'freedMb': (result?['freedMb'] as num?)?.toInt() ?? 0,
        'killedApps': (result?['killedApps'] as num?)?.toInt() ?? 0,
        'availRamMb': (result?['availRamMb'] as num?)?.toInt() ?? 0,
      };
    } catch (e) {
      return {'freedMb': 0, 'killedApps': 0, 'availRamMb': 0};
    }
  }

  static Future<List<InstalledGame>> getInstalledGames() async {
    try {
      final List<dynamic>? list = await _channel.invokeMethod('getInstalledGames');
      if (list != null) {
        return list.map((e) => InstalledGame.fromMap(e as Map<dynamic, dynamic>)).toList();
      }
    } catch (_) {}
    return [];
  }

  static Future<bool> launchApp(String packageName) async {
    try {
      final res = await _channel.invokeMethod<bool>('launchApp', {'packageName': packageName});
      return res ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<bool> checkOverlayPermission() async {
    try {
      return await _channel.invokeMethod<bool>('checkOverlayPermission') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (_) {}
  }

  static Future<bool> toggleCrosshair({
    required bool enable,
    required int colorValue,
    required double size,
    required int styleIndex,
  }) async {
    try {
      return await _channel.invokeMethod<bool>('toggleCrosshair', {
            'enable': enable,
            'color': colorValue,
            'size': size,
            'style': styleIndex,
          }) ??
          false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openPointerSpeedSettings() async {
    try {
      await _channel.invokeMethod('openPointerSpeedSettings');
    } catch (_) {}
  }
}
