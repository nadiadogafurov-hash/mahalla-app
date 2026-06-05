import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';

class LocationPickerPage extends StatefulWidget {
  const LocationPickerPage({super.key});
  @override
  State<LocationPickerPage> createState() => _LocationPickerPageState();
}

class _LocationPickerPageState extends State<LocationPickerPage> {
  final _supa = Supabase.instance.client;
  List<Map<String, dynamic>> _regions = [], _districts = [], _hoods = [];
  Map<String, dynamic>? _region, _district, _hood;
  bool _loading = true;
  int _step = 0;

  @override
  void initState() { super.initState(); _loadRegions(); }

  Future<void> _loadRegions() async {
    setState(() => _loading = true);
    final d = await _supa.from('regions').select().order('name_uz');
    setState(() { _regions = List<Map<String, dynamic>>.from(d); _loading = false; });
  }

  Future<void> _loadDistricts(String id) async {
    setState(() => _loading = true);
    final d = await _supa.from('districts').select().eq('region_id', id).order('name_uz');
    setState(() { _districts = List<Map<String, dynamic>>.from(d); _loading = false; });
  }

  Future<void> _loadHoods(String id) async {
    setState(() => _loading = true);
    final d = await _supa.from('neighborhoods').select().eq('district_id', id).order('name_uz');
    setState(() { _hoods = List<Map<String, dynamic>>.from(d); _loading = false; });
  }

  Future<void> _save() async {
    if (_district == null) return;
    final p = await SharedPreferences.getInstance();
    await p.setString('district_id', _district!['id']);
    await p.setString('district_name', _district!['name_uz']);
    if (_hood != null) { await p.setString('neighborhood_id', _hood!['id']); await p.setString('neighborhood_name', _hood!['name_uz']); }
    if (mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final items = _step == 0 ? _regions : _step == 1 ? _districts : _hoods;
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(width: 52, height: 52, decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 28)),
                const SizedBox(height: 20),
                const Text('Hududingizni tanlang', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text("Faqat o'z hududingizga tegishli ma'lumotlar ko'rinadi", style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5)),
              ]),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _loading ? const Center(child: CircularProgressIndicator()) :
              ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final item = items[i];
                  bool sel;
                  if (_step == 0) { sel = _region?['id'] == item['id']; }
                  else if (_step == 1) { sel = _district?['id'] == item['id']; }
                  else { sel = _hood?['id'] == item['id']; }
                  return ListTile(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    leading: Container(width: 40, height: 40, decoration: BoxDecoration(color: sel ? AppColors.primary.withOpacity(0.1) : AppColors.background, shape: BoxShape.circle), child: Icon(Icons.location_city_rounded, color: sel ? AppColors.primary : AppColors.textHint, size: 20)),
                    title: Text(item['name_uz'] ?? '', style: TextStyle(fontWeight: sel ? FontWeight.w600 : FontWeight.w400, color: sel ? AppColors.primary : AppColors.textPrimary)),
                    trailing: sel ? const Icon(Icons.check_circle_rounded, color: AppColors.primary) : const Icon(Icons.chevron_right_rounded, color: AppColors.textHint),
                    onTap: () {
                      if (_step == 0) { setState(() { _region = item; _step = 1; }); _loadDistricts(item['id']); }
                      else if (_step == 1) { setState(() { _district = item; _step = 2; }); _loadHoods(item['id']); }
                      else setState(() => _hood = item);
                    },
                  );
                },
              ),
            ),
            if (_district != null) Padding(padding: const EdgeInsets.all(24), child: ElevatedButton.icon(onPressed: _save, icon: const Icon(Icons.check_circle_outline_rounded), label: Text('${_hood?['name_uz'] ?? _district!['name_uz']} — Tasdiqlash'))),
          ],
        ),
      ),
    );
  }
}
