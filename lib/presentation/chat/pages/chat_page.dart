import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';

class ChatPage extends StatefulWidget {
  final String conversationId, listingTitle;
  const ChatPage({super.key, required this.conversationId, required this.listingTitle});
  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final _supa = Supabase.instance.client;
  final _ctrl = TextEditingController();
  final _scroll = ScrollController();
  List<Map<String, dynamic>> _msgs = [];
  String? _uid;

  @override
  void initState() {
    super.initState();
    _uid = _supa.auth.currentUser?.id;
    _subscribe();
  }

  void _subscribe() {
    _supa.from('messages').stream(primaryKey: ['id']).eq('conversation_id', widget.conversationId).order('created_at').listen((d) {
      if (mounted) { setState(() => _msgs = List<Map<String, dynamic>>.from(d)); _bottom(); }
    });
  }

  void _bottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  });

  Future<void> _send() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty || _uid == null) return;
    _ctrl.clear();
    await _supa.from('messages').insert({'conversation_id': widget.conversationId, 'sender_id': _uid, 'body': text});
    await _supa.from('conversations').update({'last_message': text, 'last_message_at': DateTime.now().toIso8601String()}).eq('id', widget.conversationId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEEF2F5),
      appBar: AppBar(backgroundColor: AppColors.surface, title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const Text('Chat', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)), if (widget.listingTitle.isNotEmpty) Text(widget.listingTitle, style: const TextStyle(fontSize: 11, color: AppColors.textSecondary), overflow: TextOverflow.ellipsis)])),
      body: Column(children: [
        Expanded(child: _msgs.isEmpty
            ? Center(child: Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(mainAxisSize: MainAxisSize.min, children: [const Icon(Icons.chat_bubble_outline_rounded, size: 48, color: AppColors.primary), const SizedBox(height: 12), const Text('Suhbat boshlang!', style: TextStyle(fontWeight: FontWeight.w600)), Text("E'lon haqida savol bering", style: TextStyle(fontSize: 13, color: Colors.grey[500]))])))
            : ListView.builder(controller: _scroll, padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16), itemCount: _msgs.length, itemBuilder: (_, i) => _Bubble(msg: _msgs[i], isMe: _msgs[i]['sender_id'] == _uid))),
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 16), color: AppColors.surface,
          child: Row(children: [
            Expanded(child: TextField(controller: _ctrl, maxLines: 4, minLines: 1, textCapitalization: TextCapitalization.sentences, decoration: InputDecoration(hintText: 'Xabar...', filled: true, fillColor: AppColors.background, border: OutlineInputBorder(borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none), contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12), isDense: true))),
            const SizedBox(width: 8),
            GestureDetector(onTap: _send, child: Container(width: 46, height: 46, decoration: const BoxDecoration(color: AppColors.primary, shape: BoxShape.circle), child: const Icon(Icons.send_rounded, color: Colors.white, size: 22))),
          ]),
        ),
      ]),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); _scroll.dispose(); super.dispose(); }
}

class _Bubble extends StatelessWidget {
  final Map<String, dynamic> msg; final bool isMe;
  const _Bubble({required this.msg, required this.isMe});
  String _time(String? s) { if (s == null) return ''; final d = DateTime.parse(s); return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}'; }
  @override
  Widget build(BuildContext context) => Align(
    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: const EdgeInsets.only(bottom: 6),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isMe ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.only(topLeft: const Radius.circular(18), topRight: const Radius.circular(18), bottomLeft: Radius.circular(isMe ? 18 : 4), bottomRight: Radius.circular(isMe ? 4 : 18)),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Text(msg['body'] ?? '', style: TextStyle(fontSize: 15, color: isMe ? Colors.white : AppColors.textPrimary, height: 1.4)),
        const SizedBox(height: 3),
        Text(_time(msg['created_at']), style: TextStyle(fontSize: 10, color: isMe ? Colors.white.withOpacity(0.65) : AppColors.textHint)),
      ]),
    ),
  );
}
