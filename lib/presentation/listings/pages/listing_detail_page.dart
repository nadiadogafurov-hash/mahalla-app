import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/theme/app_colors.dart';

class ListingDetailPage extends StatefulWidget {
  final String id;
  const ListingDetailPage({super.key, required this.id});
  @override
  State<ListingDetailPage> createState() => _ListingDetailPageState();
}

class _ListingDetailPageState extends State<ListingDetailPage> {
  final _supa = Supabase.instance.client;
  Map<String, dynamic>? _data;
  bool _loading = true;
  int _imgIdx = 0;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      final d = await _supa.from('listings').select('*, author:profiles(id, full_name, avatar_url, phone), category:categories(name_uz, icon)').eq('id', widget.id).single();
      setState(() { _data = d; _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _call() async {
    final phone = _data?['phone'] ?? _data?['author']?['phone'];
    if (phone == null) return;
    await launchUrl(Uri.parse('tel:$phone'));
  }

  Future<void> _chat() async {
    final me = _supa.auth.currentUser;
    if (me == null) return;
    final sellerId = _data?['author_id'];
    if (sellerId == me.id) return;
    final ex = await _supa.from('conversations').select().eq('listing_id', widget.id).eq('buyer_id', me.id).maybeSingle();
    String cid;
    if (ex != null) { cid = ex['id']; }
    else { final c = await _supa.from('conversations').insert({'listing_id': widget.id, 'buyer_id': me.id, 'seller_id': sellerId}).select().single(); cid = c['id']; }
    if (mounted) context.push('/chat/$cid', extra: _data?['title'] ?? '');
  }

  String _fmt(dynamic p) {
    if (p == null) return 'Kelishiladi';
    final v = (p as num).toInt();
    if (v >= 1000000000) return '${(v/1000000000).toStringAsFixed(1)} mlrd UZS';
    if (v >= 1000000) return '${(v/1000000).toStringAsFixed(1)} mln UZS';
    if (v >= 1000) return '${(v/1000).toStringAsFixed(0)} ming UZS';
    return '$v UZS';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (_data == null) return Scaffold(appBar: AppBar(), body: const Center(child: Text('Topilmadi')));

    final imgs = (_data!['images'] as List?)?.cast<String>() ?? [];
    final author = _data!['author'] as Map<String, dynamic>?;
    final cat = _data!['category'] as Map<String, dynamic>?;
    final pt = _data!['price_type'] ?? 'fixed';

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300, pinned: true, backgroundColor: AppColors.surface,
            leading: GestureDetector(onTap: () => context.pop(), child: Container(margin: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.arrow_back_ios_rounded, color: AppColors.textPrimary, size: 18))),
            actions: [GestureDetector(onTap: () => Share.share('Mahalla ilovasida: ${_data!['title']}'), child: Container(margin: const EdgeInsets.all(8), padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.share_outlined, color: AppColors.textPrimary, size: 20)))],
            flexibleSpace: FlexibleSpaceBar(
              background: imgs.isNotEmpty
                  ? Stack(children: [
                      PageView.builder(itemCount: imgs.length, onPageChanged: (i) => setState(() => _imgIdx = i), itemBuilder: (_, i) => CachedNetworkImage(imageUrl: imgs[i], fit: BoxFit.cover)),
                      if (imgs.length > 1) Positioned(bottom: 12, left: 0, right: 0, child: Row(mainAxisAlignment: MainAxisAlignment.center, children: List.generate(imgs.length, (i) => AnimatedContainer(duration: const Duration(milliseconds: 200), margin: const EdgeInsets.symmetric(horizontal: 3), width: _imgIdx == i ? 20 : 6, height: 6, decoration: BoxDecoration(color: _imgIdx == i ? Colors.white : Colors.white54, borderRadius: BorderRadius.circular(3)))))),
                    ])
                  : Container(color: const Color(0xFFF0F4F8), child: const Icon(Icons.image_outlined, color: Color(0xFFCDD5E0), size: 80)),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(color: AppColors.surface, padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                if (cat != null) Text('${cat['icon'] ?? ''} ${cat['name_uz']}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const Spacer(),
                Row(children: [const Icon(Icons.remove_red_eye_outlined, size: 14, color: AppColors.textHint), const SizedBox(width: 4), Text('${_data!['view_count'] ?? 0}', style: const TextStyle(fontSize: 12, color: AppColors.textHint))]),
              ]),
              const SizedBox(height: 10),
              Text(_data!['title'] ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.06), borderRadius: BorderRadius.circular(12)),
                child: Row(children: [
                  Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('Narx', style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                    Text(pt == 'free' ? 'Bepul' : pt == 'negotiable' ? 'Kelishiladi' : _fmt(_data!['price']), style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: pt == 'free' ? AppColors.success : AppColors.primary)),
                  ]),
                ]),
              ),
            ])),
          ),
          if (_data!['description'] != null)
            SliverToBoxAdapter(child: Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(20), color: AppColors.surface, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Tavsif', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)), const SizedBox(height: 10), Text(_data!['description'], style: const TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.6))]))),
          SliverToBoxAdapter(
            child: Container(margin: const EdgeInsets.only(top: 8), padding: const EdgeInsets.all(20), color: AppColors.surface, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Sotuvchi', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
              const SizedBox(height: 14),
              Row(children: [
                CircleAvatar(radius: 24, backgroundColor: AppColors.primary.withOpacity(0.1), backgroundImage: author?['avatar_url'] != null ? NetworkImage(author!['avatar_url']) : null, child: author?['avatar_url'] == null ? Text((author?['full_name'] ?? 'U').substring(0, 1).toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)) : null),
                const SizedBox(width: 12),
                Text(author?['full_name'] ?? 'Foydalanuvchi', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
              ]),
            ])),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
        decoration: BoxDecoration(color: AppColors.surface, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))]),
        child: Row(children: [
          Expanded(child: OutlinedButton.icon(onPressed: _chat, icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20), label: const Text('Xabar'))),
          const SizedBox(width: 12),
          Expanded(flex: 2, child: ElevatedButton.icon(onPressed: _call, icon: const Icon(Icons.phone_rounded, size: 20), label: const Text("Qo'ngiroq"), style: ElevatedButton.styleFrom(backgroundColor: AppColors.success))),
        ]),
      ),
    );
  }
}
