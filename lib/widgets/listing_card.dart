import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../core/theme/app_colors.dart';

class ListingCard extends StatelessWidget {
  final Map<String, dynamic> listing;
  const ListingCard({super.key, required this.listing});

  String _price(dynamic p) {
    if (p == null) return 'Kelishiladi';
    final v = (p as num).toInt();
    if (v >= 1000000000) return '${(v/1000000000).toStringAsFixed(1)} mlrd';
    if (v >= 1000000) return '${(v/1000000).toStringAsFixed(1)} mln';
    if (v >= 1000) return '${(v/1000).toStringAsFixed(0)} ming';
    return '$v';
  }

  @override
  Widget build(BuildContext context) {
    final imgs = (listing['images'] as List?)?.cast<String>() ?? [];
    final isTop = listing['is_top'] == true;
    final pt = listing['price_type'] ?? 'fixed';
    return GestureDetector(
      onTap: () => context.push('/listing/${listing['id']}'),
      child: Container(
        decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 12, offset: const Offset(0, 3))]),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: AspectRatio(
              aspectRatio: 1.1,
              child: Stack(fit: StackFit.expand, children: [
                imgs.isNotEmpty ? CachedNetworkImage(imageUrl: imgs.first, fit: BoxFit.cover, placeholder: (_, __) => Container(color: const Color(0xFFF0F4F8)), errorWidget: (_, __, ___) => Container(color: const Color(0xFFF0F4F8), child: const Icon(Icons.image_outlined, color: Color(0xFFCDD5E0), size: 40))) : Container(color: const Color(0xFFF0F4F8), child: const Icon(Icons.image_outlined, color: Color(0xFFCDD5E0), size: 40)),
                if (isTop) Positioned(top: 8, left: 8, child: Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.accent, borderRadius: BorderRadius.circular(8)), child: const Text('TOP', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w700)))),
                Positioned(top: 8, right: 8, child: Container(width: 32, height: 32, decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle), child: const Icon(Icons.favorite_outline_rounded, size: 18, color: Colors.grey))),
              ]),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(listing['title'] ?? '', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
                const Spacer(),
                Text(pt == 'free' ? 'Bepul' : pt == 'negotiable' ? 'Kelishiladi' : '${_price(listing['price'])} UZS', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: pt == 'free' ? AppColors.success : AppColors.primary)),
                const SizedBox(height: 3),
                Text(listing['created_at'] != null ? timeago.format(DateTime.parse(listing['created_at']), locale: 'uz') : '', style: const TextStyle(fontSize: 11, color: AppColors.textHint)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }
}
