import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/game_profile.dart';
import '../services/device_bridge.dart';
import '../services/sensitivity_engine.dart';

class SensitivityScreen extends StatefulWidget {
  final DeviceInfoData device;
  final SensitivityConfig config;
  final String selectedGame;
  final ValueChanged<SensitivityConfig> onConfigChanged;

  const SensitivityScreen({
    super.key,
    required this.device,
    required this.config,
    required this.selectedGame,
    required this.onConfigChanged,
  });

  @override
  State<SensitivityScreen> createState() => _SensitivityScreenState();
}

class _SensitivityScreenState extends State<SensitivityScreen> {
  late SensitivityConfig _current;
  bool _crosshairActive = false;
  int _crosshairColorIndex = 0;
  double _crosshairSize = 24;
  int _crosshairStyle = 0;

  final List<Color> _colors = [
    const Color(0xFF00E5FF),
    const Color(0xFFFF2A5F),
    const Color(0xFF00FF66),
    const Color(0xFFFFD600),
  ];

  final List<String> _playStyles = [
    'One-Tap Headshot',
    'SMG Rush (هجوم سريع)',
    'Balanced (متوازن)',
    'Sniper Precision (قناص)',
  ];

  final List<String> _aimModes = [
    'ثبات ذكي (Smart Lock)',
    'سحب رأس سريع (Fast Drag)',
    'تحكم دقيق (Micro Control)',
  ];
    @override
  void initState() {
    super.initState();
    _current = widget.config;
    _syncOverlayState();
  }

  @override
  void didUpdateWidget(covariant SensitivityScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.config != widget.config) _current = widget.config;
  }

  Future<void> _syncOverlayState() async {
    final granted = await DeviceBridge.checkOverlayPermission();
    if (!granted && mounted) setState(() => _crosshairActive = false);
  }

  void _updateConfig(SensitivityConfig next) {
    setState(() => _current = next);
    widget.onConfigChanged(next);
  }

  void _generateAI() {
    final generated = SensitivityEngine.generateSmartConfig(
      device: widget.device,
      playStyle: _current.playStyle,
      aimMode: _current.aimMode,
      targetGame: widget.selectedGame,
    );
    _updateConfig(generated);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم توليد إعدادات AI Sensitivity المثالية لجهازك!'), backgroundColor: Color(0xFF00E5FF)),
    );
  }

  Future<void> _handleCrosshairToggle(bool enable) async {
    if (enable) {
      final hasPerm = await DeviceBridge.checkOverlayPermission();
      if (!hasPerm) {
        await DeviceBridge.requestOverlayPermission();
        return;
      }
    }
    final ok = await DeviceBridge.toggleCrosshair(
      enable: enable,
      colorValue: _colors[_crosshairColorIndex].value,
      size: _crosshairSize,
      styleIndex: _crosshairStyle,
    );
    if (mounted) setState(() => _crosshairActive = enable && ok);
  }

  void _copyToClipboard() {
    final summary = 'ZAYON (${widget.selectedGame}) - عام:${_current.general.toInt()} | RedDot:${_current.redDot.toInt()} | 2x:${_current.scope2x.toInt()} | 4x:${_current.scope4x.toInt()} | Sniper:${_current.sniper.toInt()} | X/Y:${_current.xAxis}/${_current.yAxis} | Drag:${_current.dragSpeed.toInt()}%';
    Clipboard.setData(ClipboardData(text: summary));
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم نسخ أرقام الحساسية إلى الحافظة!')));
  }
    @override
  Widget build(BuildContext context) {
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
                  const Row(children: [Icon(Icons.auto_awesome, color: Color(0xFF00E5FF)), SizedBox(width: 8), Text('AI Sensitivity & Smart Aim', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold))]),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _playStyles.contains(_current.playStyle) ? _current.playStyle : _playStyles.first,
                    decoration: const InputDecoration(labelText: 'أسلوب اللعب (Personalized Config)', border: OutlineInputBorder()),
                    items: _playStyles.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (val) { if (val != null) _updateConfig(_current.copyWith(playStyle: val)); },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: _aimModes.contains(_current.aimMode) ? _current.aimMode : _aimModes.first,
                    decoration: const InputDecoration(labelText: 'تخصيص التصويب (Aim Customization)', border: OutlineInputBorder()),
                    items: _aimModes.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                    onChanged: (val) { if (val != null) _updateConfig(_current.copyWith(aimMode: val)); },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _generateAI,
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black),
                          icon: const Icon(Icons.psychology),
                          label: const Text('توليد تلقائي بالذكاء الاصطناعي', style: TextStyle(fontWeight: FontWeight.bold)),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filledTonal(onPressed: _copyToClipboard, icon: const Icon(Icons.copy)),
                    ],
                  ),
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
                  const Text('التحكم بالمحاور X.Y وحساسية السحب (Drag)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _sliderTile(label: 'محور X (الحركة الأفقية)', value: _current.xAxis, min: 0.5, max: 2.0, display: '${_current.xAxis.toStringAsFixed(2)}x', color: const Color(0xFF00E5FF), onChanged: (v) => _updateConfig(_current.copyWith(xAxis: double.parse(v.toStringAsFixed(2))))),
                  _sliderTile(label: 'محور Y (سحب الهيدشوت العمودي)', value: _current.yAxis, min: 0.5, max: 2.5, display: '${_current.yAxis.toStringAsFixed(2)}x', color: const Color(0xFFFF2A5F), onChanged: (v) => _updateConfig(_current.copyWith(yAxis: double.parse(v.toStringAsFixed(2))))),
                  _sliderTile(label: 'حساسية السحب (Drag Sensitivity)', value: _current.dragSpeed, min: 10, max: 100, display: '${_current.dragSpeed.toInt()}%', color: Colors.amber, onChanged: (v) => _updateConfig(_current.copyWith(dragSpeed: v))),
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
                  const Text('ضبط الحساسية التفصيلي (0 - 200)', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 10),
                  _sliderTile(label: 'الحساسية العامة (General)', value: _current.general, min: 0, max: 200, display: '${_current.general.toInt()}', onChanged: (v) => _updateConfig(_current.copyWith(general: v))),
                  _sliderTile(label: 'نقطة حمراء (Red Dot)', value: _current.redDot, min: 0, max: 200, display: '${_current.redDot.toInt()}', onChanged: (v) => _updateConfig(_current.copyWith(redDot: v))),
                  _sliderTile(label: 'عدسة 2x (Scope 2x)', value: _current.scope2x, min: 0, max: 200, display: '${_current.scope2x.toInt()}', onChanged: (v) => _updateConfig(_current.copyWith(scope2x: v))),
                  _sliderTile(label: 'عدسة 4x (Scope 4x)', value: _current.scope4x, min: 0, max: 200, display: '${_current.scope4x.toInt()}', onChanged: (v) => _updateConfig(_current.copyWith(scope4x: v))),
                  _sliderTile(label: 'عدسة القناص (Sniper)', value: _current.sniper, min: 0, max: 200, display: '${_current.sniper.toInt()}', onChanged: (v) => _updateConfig(_current.copyWith(sniper: v))),
                  _sliderTile(label: 'نظرة حرة (Free Look)', value: _current.freeLook, min: 0, max: 200, display: '${_current.freeLook.toInt()}', onChanged: (v) => _updateConfig(_current.copyWith(freeLook: v))),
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
                  SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('مؤشر تصويب عائم (Smart Crosshair)'), subtitle: const Text('يظهر فوق شاشة اللعبة لتحسين دقة التوجيه'), value: _crosshairActive, activeColor: const Color(0xFF00E5FF), onChanged: _handleCrosshairToggle),
                  if (_crosshairActive) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Text('اللون: '),
                        ...List.generate(_colors.length, (i) => GestureDetector(onTap: () { setState(() => _crosshairColorIndex = i); _handleCrosshairToggle(true); }, child: Container(margin: const EdgeInsets.symmetric(horizontal: 6), width: 26, height: 26, decoration: BoxDecoration(color: _colors[i], shape: BoxShape.circle, border: Border.all(color: _crosshairColorIndex == i ? Colors.white : Colors.transparent, width: 2.5))))),
                        const Spacer(),
                        DropdownButton<int>(value: _crosshairStyle, items: const [DropdownMenuItem(value: 0, child: Text('زائد +')), DropdownMenuItem(value: 1, child: Text('نقطة •')), DropdownMenuItem(value: 2, child: Text('دائرة ⊕'))], onChanged: (v) { if (v != null) { setState(() => _crosshairStyle = v); _handleCrosshairToggle(true); } }),
                      ],
                    ),
                    _sliderTile(label: 'حجم المؤشر', value: _crosshairSize, min: 14, max: 44, display: '${_crosshairSize.toInt()} px', onChanged: (v) { setState(() => _crosshairSize = v); _handleCrosshairToggle(true); }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sliderTile({required String label, required double value, required double min, required double max, required String display, required ValueChanged<double> onChanged, Color color = const Color(0xFF00E5FF)}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(label, style: const TextStyle(fontSize: 13)), Text(display, style: TextStyle(color: color, fontWeight: FontWeight.bold))]),
        Slider(value: value.clamp(min, max), min: min, max: max, activeColor: color, onChanged: onChanged),
      ],
    );
  }
}
