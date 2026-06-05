import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/listing_card.dart';
import '../../../widgets/shimmer_loading.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _supa = Supabase.instance.client;
  final _scroll = ScrollController();
  List<Map<String, dynamic>> _listings = [], _stories = [], _cats = [];
  String? _districtId, _districtName, _catId;
  bool _loading = true, _hasMore = true;
  int _page = 0;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _init();
  }

  Future<void> _init() async {
    final p = await SharedPreferences.getInstance();
    setState(() {
      _districtId = p.getString('district_id');
      _districtName = p.getString('district_name') ?? 'Mahalla';
    });
    await Future.wait([_loadCats(), _loadStories(), _load(refresh: true)]);
  }

  Future<void> _loadCats() async {
    final d = await _supa.from('categories').select().isFilter('parent_id', null).order('sort_order');
    if (mounted) setState(() => _cats = List<Map<String, dynamic>>.from(d));
  }

  Future<void> _loadStories() async {
    if (_districtId == null) return;
    final d = await _supa
        .from('stories')
        .select('*, author:profiles(id, full_name, avatar_url)')
        .eq('district_id', _districtId!)
        .gt('expires_at', DateTime.now().toIso8601String())
        .order('created_at', ascending: false)
        .limit(20);
    if (mounted) setState(() => _stories = List<Map<String, dynamic>>.from(d));
  }

  Future<void> _load({bool refresh = false}) async {
    if (_districtId == null) return;
    if (refresh) { _page = 0; _hasMore = true; }
    if (!_hasMore) return;
    if (mounted) setState(() => _loading = true);
    try {
      var q = _supa
          .from('listings')
          .select('*, category:categories(name_uz, icon)')
          .eq('district_id', _districtId!)
          .eq('status', 'active');
      if (_catId != null) q = q.eq('category_id', _catId!);
      final d = await q
          .order('is_top', ascending: false)
          .order('created_at', ascending: false)
          .range(_page * 20, (_page + 1) * 20 - 1);
      final items = List<Map<String, dynamic>>.from(d);
      if (mounted) setState(() {
        if (refresh) _listings = items; else _listings.addAll(items);
        _hasMore = items.length == 20;
        _loading = false;
        _page++;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300 && _hasMore && !_loading) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        onRefresh: () => _load(refresh: true),
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverAppBar(
              floating: true, snap: true,
              backgroundColor: AppColors.surface, elevation: 0,
              title: GestureDetector(
                onTap: () => context.push('/location'),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.location_on_rounded, color: AppColors.primary, size: 20),
                    const SizedBox(width: 4),
                    Text(_districtName ?? 'Mahalla',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                    const Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: AppColors.textSecondary),
                  ],
                ),
              ),
              actions: [
                IconButton(icon: const Icon(Icons.search_rounded, color: AppColors.textPrimary), onPressed: () {}),
                IconButton(icon: const Icon(Icons.notifications_outlined, color: AppColors.textPrimary), onPressed: () {}),
              ],
            ),
            SliverToBoxAdapter(child: _buildStories()),
            SliverToBoxAdapter(child: _buildCategories()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: Row(children: [
                  const Text("E'lonlar", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const Spacer(),
                  TextButton(onPressed: () => context.go('/market'), child: const Text('Barchasi')),
                ]),
              ),
            ),
            _loading && _listings.isEmpty
                ? SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate((_, __) => const ShimmerCard(), childCount: 6),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                    sliver: SliverGrid(
                      delegate: SliverChildBuilderDelegate(
                        (_, i) {
                          if (i == _listings.length) return _hasMore ? const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(strokeWidth: 2))) : const SizedBox.shrink();
                          return ListingCard(listing: _listings[i]);
                        },
                        childCount: _listings.length + (_hasMore ? 1 : 0),
                      ),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildStories() {
    return Container(
      height: 96, color: AppColors.surface,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        itemCount: _stories.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(children: [
                Container(width: 56, height: 56,
                  decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.divider, width: 1.5), color: AppColors.background),
                  child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 26)),
                const SizedBox(height: 4),
                const Text("Qo'sh", style: TextStyle(fontSize: 10, color: AppColors.textSecondary)),
              ]),
            );
          }
          final s = _stories[i - 1];
          final a = s['author'] as Map<String, dynamic>?;
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(children: [
              Container(width: 56, height: 56,
                decoration: BoxDecoration(shape: BoxShape.circle,
                  gradient: const LinearGradient(colors: [Color(0xFF1565C0), Color(0xFF42A5F5)]),
                  border: Border.all(color: Colors.white, width: 2)),
                child: ClipOval(child: a?['avatar_url'] != null
                    ? Image.network(a!['avatar_url'], fit: BoxFit.cover)
                    : Container(color: const Color(0xFFE3F2FD), child: const Icon(Icons.person, color: AppColors.primary)))),
              const SizedBox(height: 4),
              Text((a?['full_name'] ?? 'User').toString().split(' ').first,
                style: const TextStyle(fontSize: 10, color: AppColors.textSecondary)),
            ]),
          );
        },
      ),
    );
  }

  Widget _buildCategories() {
    return Container(
      height: 48, color: AppColors.surface, margin: const EdgeInsets.only(bottom: 4),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
        itemCount: _cats.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) return _Chip(label: 'Barchasi', sel: _catId == null, onTap: () { setState(() => _catId = null); _load(refresh: true); });
          final c = _cats[i - 1];
          return _Chip(label: '${c['icon'] ?? ''} ${c['name_uz']}', sel: _catId == c['id'], onTap: () { setState(() => _catId = c['id']); _load(refresh: true); });
        },
      ),
    );
  }

  @override
  void dispose() { _scroll.dispose(); super.dispose(); }
}

class _Chip extends StatelessWidget {
  final String label; final bool sel; final VoidCallback onTap;
  const _Chip({required this.label, required this.sel, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: sel ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: sel ? AppColors.primary : AppColors.divider, width: 1.5),
        ),
        child: Text(label, style: TextStyle(fontSize: 13, color: sel ? Colors.white : AppColors.textPrimary, fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
      ),
    );
  }
}
