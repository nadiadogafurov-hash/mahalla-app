import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../widgets/listing_card.dart';
import '../../../widgets/shimmer_loading.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> with SingleTickerProviderStateMixin {
  final _supa = Supabase.instance.client;
  late TabController _tab;
  Map<String, dynamic>? _profile;
  List<Map<String, dynamic>> _listings = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _tab = TabController(length: 2, vsync: this); _load(); }

  Future<void> _load() async {
    final uid = _supa.auth.currentUser?.id;
    if (uid == null) return;
    try {
      final p = await _supa.from('profiles').select().eq('id', uid).single();
      final l = await _supa.from('listings').select('*, category:categories(name_uz, icon)').eq('author_id', uid).order('created_at', ascending: false);
      setState(() { _profile = p; _listings = List<Map<String, dynamic>>.from(l); _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  Future<void> _signOut() async {
    final ok = await showDialog<bool>(context: context, builder: (_) => AlertDialog(title: const Text('Chiqish'), content: const Text('Hisobdan chiqmoqchimisiz?'), actions: [TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Bekor')), ElevatedButton(onPressed: () => Navigator.pop(context, true), style: ElevatedButton.styleFrom(backgroundColor: AppColors.error), child: const Text('Chiqish'))]));
    if (ok == true) {
      final p = await SharedPreferences.getInstance();
      await p.clear();
      await _supa.auth.signOut();
      if (mounted) context.go('/auth/phone');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: ShimmerList());
    final name = _profile?['full_name'] ?? 'Foydalanuvchi';
    final phone = _supa.auth.currentUser?.phone ?? '';
    return Scaffold(
      backgroundColor: AppColors.background,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            expandedHeight: 220, pinned: true, backgroundColor: AppColors.surface,
            flexibleSpace: FlexibleSpaceBar(background: Container(
              decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0D47A1), Color(0xFF42A5F5)], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
              child: SafeArea(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const SizedBox(height: 20),
                Container(width: 80, height: 80, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 3), color: Colors.white.withOpacity(0.2)),
                  child: Center(child: Text(name.substring(0, 1).toUpperCase(), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w700, color: Colors.white)))),
                const SizedBox(height: 10),
                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Colors.white)),
                Text(phone, style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.75))),
              ])),
            )),
          ),
          SliverToBoxAdapter(child: Container(color: AppColors.surface, child: Row(children: [
            _Stat(count: _listings.length, label: "E'lonlar"),
            Container(width: 1, height: 40, color: AppColors.divider),
            const _Stat(count: 0, label: 'Saqlangan'),
            Container(width: 1, height: 40, color: AppColors.divider),
            const _Stat(count: 0, label: "Ko'rishlar"),
          ]))),
          SliverPersistentHeader(pinned: true, delegate: _TabDelegate(TabBar(controller: _tab, labelColor: AppColors.primary, unselectedLabelColor: AppColors.textSecondary, indicatorColor: AppColors.primary, tabs: const [Tab(text: "Mening e'lonlarim"), Tab(text: 'Saqlangan')]))),
        ],
        body: TabBarView(controller: _tab, children: [
          _listings.isEmpty
              ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.add_circle_outline_rounded, size: 64, color: Colors.grey[300]), const SizedBox(height: 16), const Text("Hali e'lon yo'q"), const SizedBox(height: 16), ElevatedButton(onPressed: () => context.push('/post'), child: const Text("E'lon joylash"))]))
              : GridView.builder(padding: const EdgeInsets.all(16), gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12), itemCount: _listings.length, itemBuilder: (_, i) => ListingCard(listing: _listings[i])),
          Center(child: Icon(Icons.favorite_outline_rounded, size: 64, color: Colors.grey[300])),
        ]),
      ),
      bottomSheet: SafeArea(child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12), color: AppColors.surface, child: Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: _signOut, icon: const Icon(Icons.logout_rounded, size: 18, color: AppColors.error), label: const Text('Chiqish', style: TextStyle(color: AppColors.error)), style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.error)))),
        const SizedBox(width: 12),
        Expanded(flex: 2, child: ElevatedButton.icon(onPressed: () => context.push('/post'), icon: const Icon(Icons.add_rounded, size: 20), label: const Text("E'lon joylash"))),
      ]))),
    );
  }

  @override
  void dispose() { _tab.dispose(); super.dispose(); }
}

class _Stat extends StatelessWidget {
  final int count; final String label;
  const _Stat({required this.count, required this.label});
  @override
  Widget build(BuildContext context) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Column(children: [Text('$count', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700)), Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary))])));
}

class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tab;
  const _TabDelegate(this.tab);
  @override double get minExtent => tab.preferredSize.height;
  @override double get maxExtent => tab.preferredSize.height;
  @override Widget build(BuildContext context, double shrink, bool overlap) => Container(color: AppColors.surface, child: tab);
  @override bool shouldRebuild(_TabDelegate old) => false;
}
