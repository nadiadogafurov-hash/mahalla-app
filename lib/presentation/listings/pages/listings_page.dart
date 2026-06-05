import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/listing_card.dart';
import '../../../widgets/shimmer_loading.dart';

class ListingsPage extends StatefulWidget {
  const ListingsPage({super.key});
  @override
  State<ListingsPage> createState() => _ListingsPageState();
}

class _ListingsPageState extends State<ListingsPage> {
  final _supa = Supabase.instance.client;
  final _scroll = ScrollController();
  final _search = TextEditingController();
  List<Map<String, dynamic>> _listings = [], _cats = [];
  String? _districtId, _catId;
  bool _loading = true, _hasMore = true, _showSearch = false;
  int _page = 0;
  String _sort = 'newest';

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _init();
  }

  Future<void> _init() async {
    final p = await SharedPreferences.getInstance();
    _districtId = p.getString('district_id');
    await Future.wait([_loadCats(), _load(refresh: true)]);
  }

  Future<void> _loadCats() async {
    final d = await _supa.from('categories').select().isFilter('parent_id', null).order('sort_order');
    setState(() => _cats = List<Map<String, dynamic>>.from(d));
  }

  Future<void> _load({bool refresh = false}) async {
    if (_districtId == null) return;
    if (refresh) { _page = 0; _hasMore = true; }
    if (!_hasMore) return;
    setState(() => _loading = true);
    try {
      var q = _supa.from('listings').select('*, category:categories(name_uz, icon)').eq('district_id', _districtId!).eq('status', 'active');
      if (_catId != null) q = q.eq('category_id', _catId!);
      late final dynamic d;
      switch (_sort) {
        case 'price_asc': d = await q.order('price', ascending: true).range(_page * 20, (_page + 1) * 20 - 1); break;
        case 'price_desc': d = await q.order('price', ascending: false).range(_page * 20, (_page + 1) * 20 - 1); break;
        default: d = await q.order('is_top', ascending: false).order('created_at', ascending: false).range(_page * 20, (_page + 1) * 20 - 1);
      }
      final items = List<Map<String, dynamic>>.from(d);
      setState(() {
        if (refresh) _listings = items; else _listings.addAll(items);
        _hasMore = items.length == 20; _loading = false; _page++;
      });
    } catch (_) { setState(() => _loading = false); }
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300 && _hasMore && !_loading) _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: _showSearch
            ? TextField(controller: _search, autofocus: true, decoration: InputDecoration(hintText: 'Qidirish...', isDense: true, fillColor: AppColors.background, filled: true, border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10)), onSubmitted: (_) => _load(refresh: true))
            : const Text('Bozor'),
        actions: [
          IconButton(icon: Icon(_showSearch ? Icons.close_rounded : Icons.search_rounded), onPressed: () { setState(() { _showSearch = !_showSearch; if (!_showSearch) { _search.clear(); _load(refresh: true); } }); }),
          IconButton(icon: const Icon(Icons.sort_rounded), onPressed: () => _sortSheet()),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _load(refresh: true),
        child: CustomScrollView(
          controller: _scroll,
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(height: 48, child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
                itemCount: _cats.length + 1,
                itemBuilder: (_, i) {
                  if (i == 0) return _Chip(label: 'Barchasi', sel: _catId == null, onTap: () { setState(() => _catId = null); _load(refresh: true); });
                  final c = _cats[i - 1];
                  return _Chip(label: '${c['icon'] ?? ''} ${c['name_uz']}', sel: _catId == c['id'], onTap: () { setState(() => _catId = c['id']); _load(refresh: true); });
                },
              )),
            ),
            _loading && _listings.isEmpty
                ? SliverPadding(padding: const EdgeInsets.all(16), sliver: SliverGrid(delegate: SliverChildBuilderDelegate((_, __) => const ShimmerCard(), childCount: 6), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12)))
                : _listings.isEmpty
                    ? SliverFillRemaining(child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]), const SizedBox(height: 16), const Text("E'lonlar topilmadi", style: TextStyle(color: AppColors.textSecondary))])))
                    : SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        sliver: SliverGrid(
                          delegate: SliverChildBuilderDelegate(
                            (_, i) {
                              if (i == _listings.length) return _hasMore ? const Center(child: CircularProgressIndicator(strokeWidth: 2)) : const SizedBox.shrink();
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

  void _sortSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Column(mainAxisSize: MainAxisSize.min, children: [
        const SizedBox(height: 12),
        Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2))),
        const SizedBox(height: 16),
        const Text('Saralash', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        ...[ ('newest', 'Eng yangi', Icons.new_releases_outlined), ('price_asc', "Arzondan qimmatga", Icons.arrow_upward_rounded), ('price_desc', "Qimmatdan arzonga", Icons.arrow_downward_rounded) ].map((e) => ListTile(
          leading: Icon(e.$3, color: _sort == e.$1 ? AppColors.primary : null),
          title: Text(e.$2),
          trailing: _sort == e.$1 ? const Icon(Icons.check, color: AppColors.primary) : null,
          onTap: () { setState(() => _sort = e.$1); Navigator.pop(context); _load(refresh: true); },
        )),
        const SizedBox(height: 20),
      ]),
    );
  }

  @override
  void dispose() { _scroll.dispose(); _search.dispose(); super.dispose(); }
}

class _Chip extends StatelessWidget {
  final String label; final bool sel; final VoidCallback onTap;
  const _Chip({required this.label, required this.sel, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      margin: const EdgeInsets.only(right: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : AppColors.divider)),
      child: Text(label, style: TextStyle(fontSize: 13, color: sel ? Colors.white : AppColors.textPrimary, fontWeight: sel ? FontWeight.w600 : FontWeight.normal)),
    ),
  );
}
