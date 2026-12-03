import 'package:flutter/material.dart';
import '../models/game_profile.dart';
import '../services/device_bridge.dart';

class TouchBoosterScreen extends StatefulWidget {
  final DeviceInfoData device;
  final TouchConfig touchConfig;
  final ValueChanged<TouchConfig> onTouchConfigChanged;
  final VoidCallback onBoostRequested;

  const TouchBoosterScreen({
    super.key,
    required this.device,
    required this.touchConfig,
    required this.onTouchConfigChanged,
    required this.onBoostRequested,
  });

  @override
  State<TouchBoosterScreen> createState() => _TouchBoosterScreenState();
}

class _TouchBoosterScreenState extends State<TouchBoosterScreen> {
  double _measuredHz = 0;
  double _swipeSpeedPxMs = 0;
  DateTime? _lastMoveTime;
  Offset? _lastPosition;
  final List<double> _intervalsMs = [];

  void _onPointerDown(PointerDownEvent event) {
    _lastMoveTime = DateTime.now();
    _lastPosition = event.position;
    _intervalsMs.clear();
  }

  void _onPointerMove(PointerMoveEvent event) {
    final now = DateTime.now();
    if (_lastMoveTime != null && _lastPosition != null) {
      final dtMicro = now.difference(_lastMoveTime!).inMicroseconds;
      if (dtMicro > 500) {
        final dtMs = dtMicro / 1000.0;
        _intervalsMs.add(dtMs);
        if (_intervalsMs.length > 25) _intervalsMs.removeAt(0);
        final avgMs = _intervalsMs.reduce((a, b) => a + b) / _intervalsMs.length;
        final dist = (event.position - _lastPosition!).distance;
        setState(() {
          _measuredHz = (1000.0 / avgMs).clamp(30, 480);
          _swipeSpeedPxMs = dist / dtMs;
        });
      }
    }
    _lastMoveTime = now;
    _lastPosition = event.position;
  }
    @override
  Widget build(BuildContext context) {
    final tc = widget.touchConfig;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [Icon(Icons.touch_app, color: Color(0xFF00E5FF)), SizedBox(width: 8), Text('مختبر قياس ومعايرة اللمس الفعلي (Touch Response)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold))]),
                  const SizedBox(height: 8),
                  Text('حرّك إصبعك بسرعة داخل المربع أدناه لقياس معدل استجابة الشاشة وسرعة السحب:', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.75))),
                  const SizedBox(height: 12),
                  Listener(
                    onPointerDown: _onPointerDown,
                    onPointerMove: _onPointerMove,
                    child: Container(
                      height: 150,
                      decoration: BoxDecoration(color: const Color(0xFF0A0E17), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFF00E5FF), width: 1.5)),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(_measuredHz > 0 ? '${_measuredHz.toStringAsFixed(0)} Hz' : 'اسحب إصبعك هنا للقياس', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF00E5FF))),
                            const SizedBox(height: 6),
                            Text('سرعة السحب: ${_swipeSpeedPxMs.toStringAsFixed(2)} px/ms', style: TextStyle(color: Colors.white.withOpacity(0.8))),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(onPressed: DeviceBridge.openPointerSpeedSettings, icon: const Icon(Icons.settings_input_component), label: const Text('فتح إعدادات سرعة المؤشر في النظام')),
                ],
              ),
            ),
          ),
                    const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('تحسين اللمس والأداء (Touch & Performance Optimization)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('معايرة حساسية اللمس (Touch Boost)'), Text('${tc.touchSamplingBoost}%', style: const TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold))]),
                  Slider(value: tc.touchSamplingBoost.toDouble(), min: 10, max: 100, activeColor: const Color(0xFF00E5FF), onChanged: (v) => widget.onTouchConfigChanged(tc.copyWith(touchSamplingBoost: v.toInt()))),
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('تنعيم حركة السحب (Smoothing)'), Text('${tc.responseSmoothing.toInt()}%', style: const TextStyle(color: Color(0xFFFF2A5F), fontWeight: FontWeight.bold))]),
                  Slider(value: tc.responseSmoothing, min: 0, max: 100, activeColor: const Color(0xFFFF2A5F), onChanged: (v) => widget.onTouchConfigChanged(tc.copyWith(responseSmoothing: v))),
                  const Divider(),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('تقليل التأخير والتقطيع (Lag Reduction)'), subtitle: const Text('إيقاف العمليات الخلفية غير الضرورية قبل اللعب'), value: tc.reduceInputLag, activeColor: const Color(0xFF00E5FF), onChanged: (v) => widget.onTouchConfigChanged(tc.copyWith(reduceInputLag: v))),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('أولوية الإطارات العالية (High FPS Priority)'), subtitle: Text('معدل شاشة جهازك الحالي: ${widget.device.refreshRate.toInt()} Hz'), value: tc.highRefreshLock, activeColor: const Color(0xFF00E5FF), onChanged: (v) => widget.onTouchConfigChanged(tc.copyWith(highRefreshLock: v))),
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('وضع الأداء الفائق (Advanced Performance)'), subtitle: const Text('تخصيص موارد المعالج للرسوميات أثناء الجلسة'), value: tc.gpuTurboMode, activeColor: const Color(0xFF00E5FF), onChanged: (v) => widget.onTouchConfigChanged(tc.copyWith(gpuTurboMode: v))),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: widget.onBoostRequested,
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFFF2A5F), foregroundColor: Colors.white),
                      icon: const Icon(Icons.cleaning_services_rounded),
                      label: const Text('تطبيق التحسينات وتنظيف الرام الآن', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
