import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';

class OtpPage extends StatefulWidget {
  final String phone;
  const OtpPage({super.key, required this.phone});
  @override
  State<OtpPage> createState() => _OtpPageState();
}

class _OtpPageState extends State<OtpPage> {
  final List<TextEditingController> _c = List.generate(6, (_) => TextEditingController());
  final List<FocusNode> _f = List.generate(6, (_) => FocusNode());
  bool _loading = false;
  String? _error;
  int _sec = 60;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) => _f[0].requestFocus());
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_sec > 0) setState(() => _sec--); else t.cancel();
    });
  }

  String get _otp => _c.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_otp.length != 6) return;
    setState(() { _loading = true; _error = null; });
    try {
      await Supabase.instance.client.auth.verifyOTP(phone: widget.phone, token: _otp, type: OtpType.sms);
      if (mounted) context.go('/location');
    } on AuthException {
      setState(() => _error = "Noto'g'ri kod");
      for (final c in _c) { c.clear(); }
      _f[0].requestFocus();
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(leading: IconButton(icon: const Icon(Icons.arrow_back_ios_rounded), onPressed: () => context.pop())),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(width: 90, height: 90, decoration: BoxDecoration(color: AppColors.success.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.sms_rounded, size: 44, color: AppColors.success))),
              const SizedBox(height: 28),
              const Text('SMS kodni kiriting', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Text('${widget.phone} ga 6 xonali kod yuborildi', style: TextStyle(fontSize: 14, color: Colors.grey[600], height: 1.5)),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(6, (i) => SizedBox(
                  width: 48, height: 56,
                  child: TextField(
                    controller: _c[i], focusNode: _f[i],
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center, maxLength: 1,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      counterText: '',
                      fillColor: _c[i].text.isNotEmpty ? AppColors.primary.withOpacity(0.08) : AppColors.background, filled: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: AppColors.primary, width: 2)),
                    ),
                    onChanged: (v) {
                      if (v.isNotEmpty && i < 5) _f[i + 1].requestFocus();
                      else if (v.isEmpty && i > 0) _f[i - 1].requestFocus();
                      setState(() {});
                      if (_otp.length == 6) _verify();
                    },
                  ),
                )),
              ),
              if (_error != null) Padding(padding: const EdgeInsets.only(top: 14), child: Text(_error!, style: const TextStyle(color: AppColors.error))),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: (_loading || _otp.length != 6) ? null : _verify,
                child: _loading ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5)) : const Text('Tasdiqlash'),
              ),
              const SizedBox(height: 20),
              Center(child: _sec > 0 ? Text('Qayta yuborish: 0:${_sec.toString().padLeft(2, '0')}', style: TextStyle(color: Colors.grey[500])) : TextButton(onPressed: () async { setState(() => _sec = 60); _startTimer(); await Supabase.instance.client.auth.signInWithOtp(phone: widget.phone); }, child: const Text('Qayta yuborish', style: TextStyle(color: AppColors.primary, fontWeight: FontWeight.w600)))),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    for (final c in _c) { c.dispose(); }
    for (final f in _f) { f.dispose(); }
    super.dispose();
  }
}
