import '../models/game_profile.dart';
import 'device_bridge.dart';

class SensitivityEngine {
  static SensitivityConfig generateSmartConfig({
    required DeviceInfoData device,
    required String playStyle,
    required String aimMode,
    required String targetGame,
  }) {
    final double dpiFactor = (440 / device.dpi.clamp(240, 640)).clamp(0.75, 1.35);
    final double hzFactor = device.refreshRate >= 120
        ? 1.08
        : device.refreshRate >= 90
            ? 1.04
            : 0.96;

    double styleMultiplier = 1.0;
    double yBoost = 1.25;
    double dragBase = 75.0;

    switch (playStyle) {
      case 'One-Tap Headshot':
        styleMultiplier = 1.14;
        yBoost = 1.45;
        dragBase = 88.0;
        break;
      case 'SMG Rush (هجوم سريع)':
        styleMultiplier = 1.18;
        yBoost = 1.30;
        dragBase = 82.0;
        break;
      case 'Balanced (متوازن)':
        styleMultiplier = 1.0;
        yBoost = 1.18;
        dragBase = 70.0;
        break;
      case 'Sniper Precision (قناص)':
        styleMultiplier = 0.85;
        yBoost = 1.05;
        dragBase = 55.0;
        break;
    }

    if (aimMode.contains('ثبات')) {
      yBoost *= 0.95;
    } else if (aimMode.contains('سحب')) {
      yBoost *= 1.12;
      dragBase = (dragBase + 8).clamp(10, 100);
    }

    double gameOffset = targetGame.toLowerCase().contains('free fire') ? 1.05 : 0.95;
    double base = (158 * dpiFactor * hzFactor * styleMultiplier * gameOffset).clamp(50, 200);

    return SensitivityConfig(
      general: base.roundToDouble(),
      redDot: (base * 0.94).clamp(40, 200).roundToDouble(),
      scope2x: (base * 0.86).clamp(40, 200).roundToDouble(),
      scope4x: (base * 0.78).clamp(30, 200).roundToDouble(),
      sniper: (base * 0.56).clamp(20, 200).roundToDouble(),
      freeLook: (base * 0.72).clamp(30, 200).roundToDouble(),
      xAxis: double.parse((1.05 * dpiFactor).clamp(0.5, 2.0).toStringAsFixed(2)),
      yAxis: double.parse((yBoost * hzFactor).clamp(0.5, 2.5).toStringAsFixed(2)),
      dragSpeed: dragBase.clamp(10, 100).roundToDouble(),
      playStyle: playStyle,
      aimMode: aimMode,
    );
  }
}
