import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/theme/app_colors.dart';

class PostListingPage extends StatefulWidget {
  const PostListingPage({super.key});
  @override
  State<PostListingPage> createState() => _PostListingPageState();
}

class _PostListingPageState extends State<PostListingPage> {
  final _supa = Supabase.instance.client;
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _desc = TextEditingController();
  final _price = TextEditingController();
  final _phone = TextEditingController();

  final List<XFile> _imgs = [];
  List<Map<String, dynamic>> _cats = [];
  String? _catId;
  String _pt = 'fixed';
  final String _cond = 'used';
  bool _loading = false;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _loadCats();
    final user = _supa.auth.currentUser;
    if (user?.phone != null) _phone.text = user!.phone!.replaceFirst('+998', '');
  }

  Future<void> _loadCats() async {
    final d = await _supa.from('categories').select().isFilter('parent_id', null).order('sort_order');
    setState(() => _cats = List<Map<String, dynamic>>.from(d));
  }

  Future<void> _pick() async {
    if (_imgs.length >= 5) return;
    final files = await ImagePicker().pickMultiImage(limit: 5 - _imgs.length);
    if (files.isNotEmpty) setState(() => _imgs.addAll(files));
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate() || _catId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Barcha maydonlarni to\'ldiring')));
      return;
    }
    setState(() => _loading = true);
    try {
      final p = await SharedPreferences.getInstance();
      final did = p.getString('district_id')!;
      final uid = _supa.auth.currentUser!.id;
      final urls = <String>[];
      for (final img in _imgs) {
        final bytes = await img.readAsBytes();
        final ext = img.name.split('.').last;
        final path = 'listings/$uid/${const Uuid().v4()}.$ext';
        await _supa.storage.from('public').uploadBinary(path, bytes);
        urls.add(_supa.storage.from('public').getPublicUrl(path));
      }
      await _supa.from('listings').insert({
        'author_id': uid, 'district_id': did, 'category_id': _catId,
        'title': _title.text.trim(), 'description': _desc.text.trim(),
        'price': _pt == 'fixed' ? double.tryParse(_price.text) : null,
        'price_type': _pt, 'condition': _cond,
        'images': urls, 'phone': '+998${_phone.text.replaceAll(RegExp(r'\D'), '')}',
        'status': 'active',
      });
      if (mounted) { ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("E'lon joylashtirildi! ✅"), backgroundColor: AppColors.success)); context.go('/home'); }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Xatolik: $e')));
    } finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text("E'lon joylash"), leading: IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => context.pop())),
      body: Form(
        key: _formKey,
        child: Column(children: [
          LinearProgressIndicator(value: (_step + 1) / 3, backgroundColor: AppColors.divider, color: AppColors.primary, minHeight: 3),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: _step == 0 ? _step0() : _step == 1 ? _step1() : _step2(),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16), color: AppColors.surface,
            child: ElevatedButton(
              onPressed: _loading ? null : () { if (_step < 2) setState(() => _step++); else _submit(); },
              child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) : Text(_step < 2 ? 'Keyingi →' : "Joylashtirish"),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _step0() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Asosiy ma\'lumotlar', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
    const SizedBox(height: 20),
    const Text('Rasmlar', style: TextStyle(fontWeight: FontWeight.w500)),
    const SizedBox(height: 10),
    SizedBox(height: 100, child: ListView(scrollDirection: Axis.horizontal, children: [
      GestureDetector(onTap: _pick, child: Container(width: 90, height: 90, margin: const EdgeInsets.only(right: 10), decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.divider, width: 1.5)), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.add_photo_alternate_outlined, color: AppColors.primary, size: 28), Text('${_imgs.length}/5', style: const TextStyle(fontSize: 11, color: AppColors.textSecondary))]))),
      ..._imgs.map((img) => Stack(children: [
        Container(width: 90, height: 90, margin: const EdgeInsets.only(right: 10), decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), image: DecorationImage(image: FileImage(File(img.path)), fit: BoxFit.cover))),
        Positioned(top: 4, right: 14, child: GestureDetector(onTap: () => setState(() => _imgs.remove(img)), child: Container(width: 22, height: 22, decoration: const BoxDecoration(color: AppColors.error, shape: BoxShape.circle), child: const Icon(Icons.close, color: Colors.white, size: 14)))),
      ])),
    ])),
    const SizedBox(height: 20),
    const Text('Toifa', style: TextStyle(fontWeight: FontWeight.w500)),
    const SizedBox(height: 10),
    Wrap(spacing: 8, runSpacing: 8, children: _cats.map((c) {
      final sel = _catId == c['id'];
      return GestureDetector(
        onTap: () => setState(() => _catId = c['id']),
        child: AnimatedContainer(duration: const Duration(milliseconds: 150), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8), decoration: BoxDecoration(color: sel ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(20), border: Border.all(color: sel ? AppColors.primary : AppColors.divider)),
          child: Text('${c['icon'] ?? ''} ${c['name_uz']}', style: TextStyle(fontSize: 13, color: sel ? Colors.white : AppColors.textPrimary))),
      );
    }).toList()),
    const SizedBox(height: 20),
    const Text('Sarlavha *', style: TextStyle(fontWeight: FontWeight.w500)),
    const SizedBox(height: 8),
    TextFormField(controller: _title, maxLength: 100, validator: (v) => v!.trim().isEmpty ? 'Kiriting' : null, decoration: const InputDecoration(hintText: 'Masalan: iPhone 15 Pro')),
    const SizedBox(height: 16),
    const Text('Tavsif', style: TextStyle(fontWeight: FontWeight.w500)),
    const SizedBox(height: 8),
    TextFormField(controller: _desc, maxLines: 4, maxLength: 2000, decoration: const InputDecoration(hintText: 'Batafsil ma\'lumot...')),
  ]);

  Widget _step1() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text('Narx', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
    const SizedBox(height: 20),
    Row(children: [
      _PtCard(icon: Icons.attach_money_rounded, label: 'Belgilangan', val: 'fixed', sel: _pt, onTap: (v) => setState(() => _pt = v)),
      const SizedBox(width: 10),
      _PtCard(icon: Icons.handshake_outlined, label: 'Kelishiladi', val: 'negotiable', sel: _pt, onTap: (v) => setState(() => _pt = v)),
      const SizedBox(width: 10),
      _PtCard(icon: Icons.card_giftcard_rounded, label: 'Bepul', val: 'free', sel: _pt, onTap: (v) => setState(() => _pt = v)),
    ]),
    if (_pt == 'fixed') ...[
      const SizedBox(height: 20),
      const Text('Narx (UZS) *', style: TextStyle(fontWeight: FontWeight.w500)),
      const SizedBox(height: 8),
      TextFormField(controller: _price, keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => _pt == 'fixed' && (v == null || v.isEmpty) ? 'Kiriting' : null, decoration: const InputDecoration(hintText: '0', suffixText: 'UZS')),
    ],
  ]);

  Widget _step2() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    const Text("Aloqa ma'lumotlari", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700)),
    const SizedBox(height: 20),
    const Text('Telefon *', style: TextStyle(fontWeight: FontWeight.w500)),
    const SizedBox(height: 8),
    TextFormField(controller: _phone, keyboardType: TextInputType.phone, inputFormatters: [FilteringTextInputFormatter.digitsOnly], validator: (v) => v!.isEmpty ? 'Kiriting' : null, decoration: const InputDecoration(prefixText: '+998 ', hintText: '90 123 45 67')),
    const SizedBox(height: 24),
    Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.05), borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.primary.withOpacity(0.2))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Tekshirish', style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.primary)),
        const SizedBox(height: 10),
        Text('Sarlavha: ${_title.text}', style: const TextStyle(fontSize: 13)),
        Text('Narx: ${_pt == 'free' ? 'Bepul' : _pt == 'negotiable' ? 'Kelishiladi' : '${_price.text} UZS'}', style: const TextStyle(fontSize: 13)),
        Text('Rasmlar: ${_imgs.length} ta', style: const TextStyle(fontSize: 13)),
      ]),
    ),
  ]);
}

class _PtCard extends StatelessWidget {
  final IconData icon; final String label, val, sel; final void Function(String) onTap;
  const _PtCard({required this.icon, required this.label, required this.val, required this.sel, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final active = val == sel;
    return Expanded(child: GestureDetector(onTap: () => onTap(val), child: AnimatedContainer(duration: const Duration(milliseconds: 150), padding: const EdgeInsets.symmetric(vertical: 14), decoration: BoxDecoration(color: active ? AppColors.primary : AppColors.surface, borderRadius: BorderRadius.circular(14), border: Border.all(color: active ? AppColors.primary : AppColors.divider)),
      child: Column(children: [Icon(icon, color: active ? Colors.white : AppColors.textSecondary, size: 22), const SizedBox(height: 6), Text(label, style: TextStyle(fontSize: 11, color: active ? Colors.white : AppColors.textPrimary, fontWeight: active ? FontWeight.w600 : FontWeight.normal), textAlign: TextAlign.center)]))));
  }
}
