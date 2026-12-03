import 'dart:convert';

class SensitivityConfig {
  final double general;
  final double redDot;
  final double scope2x;
  final double scope4x;
  final double sniper;
  final double freeLook;
  final double xAxis;
  final double yAxis;
  final double dragSpeed;
  final String playStyle;
  final String aimMode;

  const SensitivityConfig({
    required this.general,
    required this.redDot,
    required this.scope2x,
    required this.scope4x,
    required this.sniper,
    required this.freeLook,
    required this.xAxis,
    required this.yAxis,
    required this.dragSpeed,
    required this.playStyle,
    required this.aimMode,
  });

  SensitivityConfig copyWith({
    double? general,
    double? redDot,
    double? scope2x,
    double? scope4x,
    double? sniper,
    double? freeLook,
    double? xAxis,
    double? yAxis,
    double? dragSpeed,
    String? playStyle,
    String? aimMode,
  }) {
    return SensitivityConfig(
      general: general ?? this.general,
      redDot: redDot ?? this.redDot,
      scope2x: scope2x ?? this.scope2x,
      scope4x: scope4x ?? this.scope4x,
      sniper: sniper ?? this.sniper,
      freeLook: freeLook ?? this.freeLook,
      xAxis: xAxis ?? this.xAxis,
      yAxis: yAxis ?? this.yAxis,
      dragSpeed: dragSpeed ?? this.dragSpeed,
      playStyle: playStyle ?? this.playStyle,
      aimMode: aimMode ?? this.aimMode,
    );
  }

  Map<String, dynamic> toMap() => {
        'general': general,
        'redDot': redDot,
        'scope2x': scope2x,
        'scope4x': scope4x,
        'sniper': sniper,
        'freeLook': freeLook,
        'xAxis': xAxis,
        'yAxis': yAxis,
        'dragSpeed': dragSpeed,
        'playStyle': playStyle,
        'aimMode': aimMode,
      };

  factory SensitivityConfig.fromMap(Map<String, dynamic> map) {
    return SensitivityConfig(
      general: (map['general'] as num?)?.toDouble() ?? 165,
      redDot: (map['redDot'] as num?)?.toDouble() ?? 155,
      scope2x: (map['scope2x'] as num?)?.toDouble() ?? 145,
      scope4x: (map['scope4x'] as num?)?.toDouble() ?? 130,
      sniper: (map['sniper'] as num?)?.toDouble() ?? 95,
      freeLook: (map['freeLook'] as num?)?.toDouble() ?? 120,
      xAxis: (map['xAxis'] as num?)?.toDouble() ?? 1.15,
      yAxis: (map['yAxis'] as num?)?.toDouble() ?? 1.35,
      dragSpeed: (map['dragSpeed'] as num?)?.toDouble() ?? 78,
      playStyle: map['playStyle'] as String? ?? 'One-Tap Headshot',
      aimMode: map['aimMode'] as String? ?? 'ثبات ذكي (Smart Lock)',
    );
  }

  String toJson() => jsonEncode(toMap());
  factory SensitivityConfig.fromJson(String source) =>
      SensitivityConfig.fromMap(jsonDecode(source));
}

class TouchConfig {
  final int touchSamplingBoost;
  final double responseSmoothing;
  final bool reduceInputLag;
  final bool highRefreshLock;
  final bool gpuTurboMode;

  const TouchConfig({
    this.touchSamplingBoost = 85,
    this.responseSmoothing = 20,
    this.reduceInputLag = true,
    this.highRefreshLock = true,
    this.gpuTurboMode = true,
  });

  TouchConfig copyWith({
    int? touchSamplingBoost,
    double? responseSmoothing,
    bool? reduceInputLag,
    bool? highRefreshLock,
    bool? gpuTurboMode,
  }) {
    return TouchConfig(
      touchSamplingBoost: touchSamplingBoost ?? this.touchSamplingBoost,
      responseSmoothing: responseSmoothing ?? this.responseSmoothing,
      reduceInputLag: reduceInputLag ?? this.reduceInputLag,
      highRefreshLock: highRefreshLock ?? this.highRefreshLock,
      gpuTurboMode: gpuTurboMode ?? this.gpuTurboMode,
    );
  }

  Map<String, dynamic> toMap() => {
        'touchSamplingBoost': touchSamplingBoost,
        'responseSmoothing': responseSmoothing,
        'reduceInputLag': reduceInputLag,
        'highRefreshLock': highRefreshLock,
        'gpuTurboMode': gpuTurboMode,
      };

  factory TouchConfig.fromMap(Map<String, dynamic> map) {
    return TouchConfig(
      touchSamplingBoost: (map['touchSamplingBoost'] as num?)?.toInt() ?? 85,
      responseSmoothing: (map['responseSmoothing'] as num?)?.toDouble() ?? 20,
      reduceInputLag: map['reduceInputLag'] as bool? ?? true,
      highRefreshLock: map['highRefreshLock'] as bool? ?? true,
      gpuTurboMode: map['gpuTurboMode'] as bool? ?? true,
    );
  }

  String toJson() => jsonEncode(toMap());
  factory TouchConfig.fromJson(String source) =>
      TouchConfig.fromMap(jsonDecode(source));
}

class InstalledGame {
  final String name;
  final String packageName;
  final bool isPopularShooter;

  InstalledGame({
    required this.name,
    required this.packageName,
    required this.isPopularShooter,
  });

  factory InstalledGame.fromMap(Map<dynamic, dynamic> map) {
    return InstalledGame(
      name: map['name']?.toString() ?? 'لعبة غير معروفة',
      packageName: map['packageName']?.toString() ?? '',
      isPopularShooter: map['isPopularShooter'] as bool? ?? false,
    );
  }
}
