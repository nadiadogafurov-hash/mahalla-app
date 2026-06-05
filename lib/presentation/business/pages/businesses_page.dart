import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/shimmer_loading.dart';

class BusinessesPage extends StatefulWidget {
  const BusinessesPage({super.key});
  @override
  State<BusinessesPage> createState() => _BusinessesPageState();
}

class _BusinessesPageState extends State<BusinessesPage> {
  final _supa = Supabase.instance.client;
  List<Map<String, dynamic>> _bizs = [], _cats = [];
  String? _did, _catId;
  bool _loading = true;

  @override
  void initState() { super.initState(); _init(); }

  Future<void> _init() async {
    final p = await SharedPreferences.getInstance();
    _did = p.getString('district_id');
    await Future.wait([_loadCats(), _load()]);
  }

  Future<void> _loadCats() async {
    final d = await _supa.from('categories').select().isFilter('parent_id', null).order('sort_order');
    setState(() => _cats = List<Map<String, dynamic>>.from(d));
  }

  Future<void> _load() async {
    if (_did == null) return;
    setState(() => _loading = true);
    var q = _supa.from('businesses').select('*, category:categories(name_uz, icon)').eq('district_id', _did!);
    if (_catId != null) q = q.eq('category_id', _catId!);
    final d = await q.order('is_premium', ascending: false).order('rating', ascending: false);
    setState(() { _bizs = List<Map<String, dynamic>>.from(d); _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Bizneslar')),
      body: Column(children: [
        SizedBox(height: 48, child: ListView.builder(scrollDirection: Axis.horizontal, padding: const EdgeInsets.fromLTRB(12, 6, 12, 6), itemCount: _cats.length + 1, itemBuilder: (_, i) {
          if (i == 0) return _Chip(label: 'Barchasi', sel: _catId == null, onTap: () { setState(() => _catId = null); _load(); });
          final c = _cats[i - 1];
          return _Chip(label: '${c['icon'] ?? ''} ${c['name_uz']}', sel: _catId == c['id'], onTap: () { setState(() => _catId = c['id']); _load(); });
        })),
        Expanded(child: _loading ? const ShimmerList() : _bizs.isEmpty ? const Center(child: Text('Bizneslar topilmadi', style: TextStyle(color: AppColors.textSecondary))) : ListView.builder(padding: const EdgeInsets.all(16), itemCount: _bizs.length, itemBuilder: (_, i) => BusinessCard(business: _bizs[i]))),
      ]),
    );
  }
}

class BusinessCard extends StatelessWidget {
  final Map<String, dynamic> business;
  const BusinessCard({super.key, required this.business});
  @override
  Widget build(BuildContext context) {
    final prem = business['is_premium'] == true;
    final ver = business['is_verified'] == true;
    final cat = business['category'] as Map<String, dynamic>?;
    final rating = (business['rating'] as num?)?.toDouble() ?? 0;
    return GestureDetector(
      onTap: () => context.push('/business/${business['id']}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), border: prem ? Border.all(color: AppColors.accent.withOpacity(0.5), width: 1.5) : null, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))]),
        child: Row(children: [
          ClipRRect(borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)), child: SizedBox(width: 90, height: 90, child: business['logo_url'] != null ? CachedNetworkImage(imageUrl: business['logo_url'], fit: BoxFit.cover) : Container(color: AppColors.primary.withOpacity(0.08), child: Center(child: Text((business['name'] ?? 'B').substring(0, 1), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary)))))),
          Expanded(child: Padding(padding: const EdgeInsets.all(12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(business['name'] ?? '', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis)),
              if (ver) const Icon(Icons.verified_rounded, color: AppColors.info, size: 18),
              if (prem) ...[const SizedBox(width: 4), Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(6)), child: const Text('PRO', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)))],
            ]),
            if (cat != null) Text('${cat['icon'] ?? ''} ${cat['name_uz']}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
            if (business['address'] != null) Padding(padding: const EdgeInsets.only(top: 4), child: Row(children: [const Icon(Icons.location_on_outlined, size: 13, color: AppColors.textHint), const SizedBox(width: 3), Expanded(child: Text(business['address'], style: const TextStyle(fontSize: 12, color: AppColors.textHint), overflow: TextOverflow.ellipsis))])),
            if (rating > 0) Padding(padding: const EdgeInsets.only(top: 4), child: Row(children: [const Icon(Icons.star_rounded, size: 14, color: Color(0xFFFFC107)), const SizedBox(width: 2), Text('${rating.toStringAsFixed(1)} (${business['review_count'] ?? 0})', style: const TextStyle(fontSize: 12))])),
          ]))),
          const Padding(padding: EdgeInsets.only(right: 12), child: Icon(Icons.chevron_right_rounded, color: AppColors.textHint)),
        ]),
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  final String label; final bool sel; final VoidCallback onTap;
  const _Chip({required this.label, required this.sel, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(duration: const Duration(milliseconds: 150), margin: const EdgeInsets.only(right: 8), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6), decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : AppColors.divider)),
      child: Text(label, style: TextStyle(fontSize: 13, color: sel ? Colors.white : AppColors.textPrimary, fontWeight: sel ? FontWeight.w600 : FontWeight.normal))),
  );
}
