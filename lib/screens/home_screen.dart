import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_profile.dart';
import '../services/device_bridge.dart';
import '../services/sensitivity_engine.dart';
import 'sensitivity_screen.dart';
import 'touch_booster_screen.dart';
import 'games_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  DeviceInfoData? _deviceInfo;
  SensitivityConfig? _sensConfig;
  TouchConfig _touchConfig = const TouchConfig();
  String _selectedGameName = 'Free Fire';
  bool _isLoading = true;
  bool _isBoosting = false;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    final stats = await DeviceBridge.getDeviceStats();
    final prefs = await SharedPreferences.getInstance();
    final savedGame = prefs.getString('selected_game') ?? 'Free Fire';
    final savedSens = prefs.getString('sens_$savedGame');
    final savedTouch = prefs.getString('touch_config');
    SensitivityConfig config = savedSens != null
        ? SensitivityConfig.fromJson(savedSens)
        : SensitivityEngine.generateSmartConfig(
            device: stats,
            playStyle: 'One-Tap Headshot',
            aimMode: 'ثبات ذكي (Smart Lock)',
            targetGame: savedGame,
          );
    if (mounted) {
      setState(() {
        _deviceInfo = stats;
        _selectedGameName = savedGame;
        _sensConfig = config;
        if (savedTouch != null) _touchConfig = TouchConfig.fromJson(savedTouch);
        _isLoading = false;
      });
    }
  }
    Future<void> _saveSensitivity(SensitivityConfig updated) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('sens_$_selectedGameName', updated.toJson());
    setState(() => _sensConfig = updated);
  }

  Future<void> _saveTouchConfig(TouchConfig updated) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('touch_config', updated.toJson());
    setState(() => _touchConfig = updated);
  }

  Future<void> _selectGame(String gameName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_game', gameName);
    final savedSens = prefs.getString('sens_$gameName');
    setState(() {
      _selectedGameName = gameName;
      if (savedSens != null) {
        _sensConfig = SensitivityConfig.fromJson(savedSens);
      } else if (_deviceInfo != null) {
        _sensConfig = SensitivityEngine.generateSmartConfig(
          device: _deviceInfo!,
          playStyle: _sensConfig?.playStyle ?? 'One-Tap Headshot',
          aimMode: _sensConfig?.aimMode ?? 'ثبات ذكي (Smart Lock)',
          targetGame: gameName,
        );
      }
    });
  }

  Future<void> _runQuickBoost() async {
    if (_isBoosting) return;
    setState(() => _isBoosting = true);
    final res = await DeviceBridge.boostMemory();
    final updatedStats = await DeviceBridge.getDeviceStats();
    if (!mounted) return;
    setState(() {
      _deviceInfo = updatedStats;
      _isBoosting = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF00E5FF),
        content: Text(
          'تم تحرير ${res['freedMb']} MB من الذاكرة وتقليل التأخير!',
          style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
    @override
  Widget build(BuildContext context) {
    if (_isLoading || _deviceInfo == null || _sensConfig == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF))),
      );
    }
    final pages = [
      _buildDashboard(),
      SensitivityScreen(
        device: _deviceInfo!,
        config: _sensConfig!,
        selectedGame: _selectedGameName,
        onConfigChanged: _saveSensitivity,
      ),
      TouchBoosterScreen(
        device: _deviceInfo!,
        touchConfig: _touchConfig,
        onTouchConfigChanged: _saveTouchConfig,
        onBoostRequested: _runQuickBoost,
      ),
      GamesScreen(
        selectedGameName: _selectedGameName,
        onGameSelected: _selectGame,
      ),
    ];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0A0E17),
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00E5FF), Color(0xFFFF2A5F)]),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.bolt, color: Colors.black, size: 20),
            ),
            const SizedBox(width: 10),
            const Text('ZAYON', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF131A2A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.4)),
              ),
              child: Text(_selectedGameName, style: const TextStyle(fontSize: 12, color: Color(0xFF00E5FF))),
            ),
          ],
        ),
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF131A2A),
        indicatorColor: const Color(0xFF00E5FF).withOpacity(0.2),
        selectedIndex: _currentIndex,
        onDestinationSelected: (i) => setState(() => _currentIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_rounded), label: 'الرئيسية'),
          NavigationDestination(icon: Icon(Icons.gps_fixed_rounded), label: 'الحساسية X.Y'),
          NavigationDestination(icon: Icon(Icons.touch_app_rounded), label: 'اللمس والأداء'),
          NavigationDestination(icon: Icon(Icons.sports_esports_rounded), label: 'الألعاب'),
        ],
      ),
    );
  }
    Widget _buildDashboard() {
    final dev = _deviceInfo!;
    final sens = _sensConfig!;
    final usedRam = (dev.totalRamMb - dev.availRamMb).clamp(0, dev.totalRamMb);
    final ramRatio = dev.totalRamMb > 0 ? usedRam / dev.totalRamMb : 0.5;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF162238), Color(0xFF0F1726)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFF00E5FF).withOpacity(0.35)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${dev.manufacturer} ${dev.model}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('DPI: ${dev.dpi}  •  ${dev.refreshRate.toInt()} Hz  •  ${dev.cpuCores} أنوية', style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.7))),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(color: dev.batteryTemp > 41 ? Colors.red.withOpacity(0.2) : Colors.green.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                      child: Text('${dev.batteryTemp.toStringAsFixed(1)}°C', style: TextStyle(fontWeight: FontWeight.bold, color: dev.batteryTemp > 41 ? Colors.redAccent : Colors.greenAccent)),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('استهلاك الذاكرة العشوائية (RAM)'),
                    Text('$usedRam / ${dev.totalRamMb} MB', style: const TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(value: ramRatio, minHeight: 10, backgroundColor: Colors.white12, valueColor: AlwaysStoppedAnimation<Color>(ramRatio > 0.85 ? const Color(0xFFFF2A5F) : const Color(0xFF00E5FF))),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: _isBoosting ? null : _runQuickBoost,
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                    icon: _isBoosting ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black)) : const Icon(Icons.rocket_launch_rounded),
                    label: Text(_isBoosting ? 'جاري تحسين الأداء...' : 'تسريع فوري وتقليل اللاج (Game Boost)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text('ملخص إعدادات الذكاء الاصطناعي النشطة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.65,
            children: [
              _statCard('الحساسية العامة', '${sens.general.toInt()}', Icons.speed, const Color(0xFF00E5FF)),
              _statCard('محور X / Y', '${sens.xAxis} / ${sens.yAxis}', Icons.open_with, const Color(0xFFFF2A5F)),
              _statCard('سرعة السحب (Drag)', '${sens.dragSpeed.toInt()}%', Icons.swipe_up, Colors.amber),
              _statCard('استجابة اللمس', '+${_touchConfig.touchSamplingBoost}%', Icons.touch_app, Colors.greenAccent),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const CircleAvatar(backgroundColor: Color(0x2200E5FF), child: Icon(Icons.auto_awesome, color: Color(0xFF00E5FF))),
              title: Text('أسلوب اللعب: ${sens.playStyle}'),
              subtitle: Text('وضع التصويب: ${sens.aimMode}'),
              trailing: TextButton(onPressed: () => setState(() => _currentIndex = 1), child: const Text('تعديل', style: TextStyle(color: Color(0xFF00E5FF)))),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Text(title, style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.75))), Icon(icon, color: color, size: 18)]),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: color)),
          ],
        ),
      ),
    );
  }
}
