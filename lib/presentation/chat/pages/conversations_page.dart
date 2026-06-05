import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../../../core/theme/app_colors.dart';
import '../../../widgets/shimmer_loading.dart';

class ConversationsPage extends StatefulWidget {
  const ConversationsPage({super.key});
  @override
  State<ConversationsPage> createState() => _ConversationsPageState();
}

class _ConversationsPageState extends State<ConversationsPage> {
  final _supa = Supabase.instance.client;
  List<Map<String, dynamic>> _convs = [];
  bool _loading = true;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    final uid = _supa.auth.currentUser?.id;
    if (uid == null) return;
    try {
      final d = await _supa.from('conversations').select('*, listing:listings(id, title, images), buyer:profiles!buyer_id(id, full_name, avatar_url), seller:profiles!seller_id(id, full_name, avatar_url)').or('buyer_id.eq.$uid,seller_id.eq.$uid').order('last_message_at', ascending: false);
      setState(() { _convs = List<Map<String, dynamic>>.from(d); _loading = false; });
    } catch (_) { setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    final uid = _supa.auth.currentUser?.id;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Xabarlar')),
      body: _loading ? const ShimmerList() : _convs.isEmpty
          ? Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Icon(Icons.chat_bubble_outline_rounded, size: 64, color: Colors.grey[300]), const SizedBox(height: 16), const Text('Xabarlar yo\'q', style: TextStyle(fontSize: 16, color: AppColors.textSecondary))]))
          : ListView.separated(
              itemCount: _convs.length,
              separatorBuilder: (_, __) => const Divider(height: 1, indent: 76),
              itemBuilder: (_, i) {
                final c = _convs[i];
                final isBuyer = c['buyer_id'] == uid;
                final other = (isBuyer ? c['seller'] : c['buyer']) as Map<String, dynamic>?;
                final listing = c['listing'] as Map<String, dynamic>?;
                final unread = isBuyer ? (c['buyer_unread'] ?? 0) as int : (c['seller_unread'] ?? 0) as int;
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(radius: 26, backgroundColor: AppColors.primary.withOpacity(0.1), backgroundImage: other?['avatar_url'] != null ? NetworkImage(other!['avatar_url']) : null, child: other?['avatar_url'] == null ? Text((other?['full_name'] ?? 'U').substring(0, 1).toUpperCase(), style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)) : null),
                  title: Text(other?['full_name'] ?? 'Foydalanuvchi', style: TextStyle(fontWeight: unread > 0 ? FontWeight.w700 : FontWeight.w500)),
                  subtitle: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    if (listing != null) Text(listing['title'] ?? '', style: const TextStyle(fontSize: 11, color: AppColors.primary), overflow: TextOverflow.ellipsis),
                    Text(c['last_message'] ?? '', style: TextStyle(fontSize: 13, color: AppColors.textSecondary, fontWeight: unread > 0 ? FontWeight.w600 : FontWeight.normal), overflow: TextOverflow.ellipsis),
                  ]),
                  trailing: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
                    Text(c['last_message_at'] != null ? timeago.format(DateTime.parse(c['last_message_at']), locale: 'uz') : '', style: TextStyle(fontSize: 11, color: unread > 0 ? AppColors.primary : AppColors.textHint)),
                    if (unread > 0) ...[const SizedBox(height: 4), Container(width: 20, height: 20, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle), child: Center(child: Text('$unread', style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))))],
                  ]),
                  onTap: () => context.push('/chat/${c['id']}', extra: listing?['title'] ?? ''),
                );
              },
            ),
    );
  }
}
