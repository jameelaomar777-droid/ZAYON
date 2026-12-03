import 'package:flutter/material.dart';
import '../models/game_profile.dart';
import '../services/device_bridge.dart';

class GamesScreen extends StatefulWidget {
  final String selectedGameName;
  final ValueChanged<String> onGameSelected;

  const GamesScreen({
    super.key,
    required this.selectedGameName,
    required this.onGameSelected,
  });

  @override
  State<GamesScreen> createState() => _GamesScreenState();
}

class _GamesScreenState extends State<GamesScreen> {
  List<InstalledGame> _games = [];
  bool _loading = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadGames();
  }

  Future<void> _loadGames() async {
    setState(() => _loading = true);
    final list = await DeviceBridge.getInstalledGames();
    if (mounted) {
      setState(() {
        _games = list;
        _loading = false;
      });
    }
  }

  Future<void> _boostAndLaunch(InstalledGame game) async {
    widget.onGameSelected(game.name);
    final res = await DeviceBridge.boostMemory();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم تحرير ${res['freedMb']} MB وتشغيل ${game.name}...'),
        backgroundColor: const Color(0xFF00E5FF),
      ),
    );
    final launched = await DeviceBridge.launchApp(game.packageName);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذر فتح اللعبة مباشرة من النظام.')),
      );
    }
  }
    @override
  Widget build(BuildContext context) {
    final filtered = _games.where((g) => g.name.toLowerCase().contains(_search.toLowerCase())).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'ابحث عن لعبة مثبتة (مثل Free Fire)...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: const Color(0xFF131A2A),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
            onChanged: (v) => setState(() => _search = v),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('الألعاب والتطبيقات المثبتة (${filtered.length})', style: const TextStyle(fontWeight: FontWeight.bold)),
              IconButton(onPressed: _loadGames, icon: const Icon(Icons.refresh, color: Color(0xFF00E5FF))),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)))
              : filtered.isEmpty
                  ? const Center(child: Text('لم يتم العثور على ألعاب مطابقة'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final game = filtered[index];
                        final isSelected = game.name == widget.selectedGameName;
                        return Card(
                          margin: const EdgeInsets.only(bottom: 10),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: game.isPopularShooter ? const Color(0x33FF2A5F) : const Color(0x2200E5FF),
                              child: Icon(game.isPopularShooter ? Icons.local_fire_department : Icons.sports_esports, color: game.isPopularShooter ? const Color(0xFFFF2A5F) : const Color(0xFF00E5FF)),
                            ),
                            title: Text(game.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(isSelected ? 'ملف التخصيص النشط حالياً' : game.packageName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: isSelected ? const Color(0xFF00E5FF) : Colors.white54)),
                            trailing: ElevatedButton(
                              onPressed: () => _boostAndLaunch(game),
                              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E5FF), foregroundColor: Colors.black, padding: const EdgeInsets.symmetric(horizontal: 12)),
                              child: const Text('تسريع وتشغيل', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                            ),
                            onTap: () {
                              widget.onGameSelected(game.name);
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تم اختيار ملف تخصيص ${game.name}'), duration: const Duration(seconds: 1)));
                            },
                          ),
                        );
                      },
                    ),
        ),
      ],
    );
  }
}
