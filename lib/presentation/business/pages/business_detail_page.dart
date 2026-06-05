import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/listing_card.dart';

class BusinessDetailPage extends StatefulWidget {
  final String id;
  const BusinessDetailPage({super.key, required this.id});
  @override
  State<BusinessDetailPage> createState() => _BusinessDetailPageState();
}

class _BusinessDetailPageState extends State<BusinessDetailPage> {
  final _supa = Supabase.instance.client;
  Map<String, dynamic>? _biz;
  List<Map<String, dynamic>> _products = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final b = await _supa.from('businesses').select('*, category:categories(name_uz, icon)').eq('id', widget.id).single();
      final p = await _supa.from('listings').select('*, category:categories(name_uz, icon)').eq('business_id', widget.id).eq('status', 'active').limit(20);
      setState(() { _biz = b; _products = List<Map<String, dynamic>>.from(p); _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_biz == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Topilmadi')));
    final cat = _biz!['category'] as Map<String, dynamic>?;
    final rating = (_biz!['rating'] as num?)?.toDouble() ?? 0;
    return Scaffold(
      body: CustomScrollView(slivers: [
        SliverAppBar(
          expandedHeight: 200, pinned: true,
          flexibleSpace: FlexibleSpaceBar(background: _biz!['cover_url'] != null ? CachedNetworkImage(imageUrl: _biz!['cover_url'], fit: BoxFit.cover) : Container(decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF42A5F5)], begin: Alignment.topLeft, end: Alignment.bottomRight)))),
        ),
        SliverToBoxAdapter(child: Container(color: AppColors.surface, padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: 72, height: 72, decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: AppColors.divider, width: 2), color: AppColors.background), child: _biz!['logo_url'] != null ? ClipRRect(borderRadius: BorderRadius.circular(14), child: CachedNetworkImage(imageUrl: _biz!['logo_url'], fit: BoxFit.cover)) : Center(child: Text((_biz!['name'] ?? 'B').substring(0, 1), style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.primary)))),
            const SizedBox(width: 16),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(_biz!['name'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              if (cat != null) Text('${cat['icon'] ?? ''} ${cat['name_uz']}', style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)),
              if (rating > 0) Row(children: [...List.generate(5, (i) => Icon(i < rating.round() ? Icons.star_rounded : Icons.star_outline_rounded, size: 16, color: const Color(0xFFFFC107))), const SizedBox(width: 4), Text('${rating.toStringAsFixed(1)} (${_biz!['review_count'] ?? 0})', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))]),
            ])),
          ]),
          if (_biz!['description'] != null) ...[const SizedBox(height: 16), Text(_biz!['description'], style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.5))],
          if (_biz!['address'] != null) ...[const SizedBox(height: 12), Row(children: [const Icon(Icons.location_on_outlined, size: 16, color: AppColors.textHint), const SizedBox(width: 6), Expanded(child: Text(_biz!['address'], style: const TextStyle(fontSize: 13, color: AppColors.textSecondary)))])],
          const SizedBox(height: 20),
          ElevatedButton.icon(onPressed: () async { final p = _biz!['phone']; if (p != null) await launchUrl(Uri.parse('tel:$p')); }, icon: const Icon(Icons.phone_rounded, size: 18), label: const Text("Qo'ngiroq"), style: ElevatedButton.styleFrom(backgroundColor: AppColors.success)),
        ]))),
        if (_products.isNotEmpty) ...[
          SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16, 16, 16, 8), child: Text('Mahsulotlar (${_products.length})', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)))),
          SliverPadding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 100), sliver: SliverGrid(delegate: SliverChildBuilderDelegate((_, i) => ListingCard(listing: _products[i]), childCount: _products.length), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12))),
        ],
      ]),
    );
  }
}
