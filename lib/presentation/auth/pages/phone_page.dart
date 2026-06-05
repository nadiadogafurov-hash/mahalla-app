import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/theme/app_colors.dart';

class PhonePage extends StatefulWidget {
  const PhonePage({super.key});
  @override
  State<PhonePage> createState() => _PhonePageState();
}

class _PhonePageState extends State<PhonePage> {
  final _ctrl = TextEditingController();
  bool _loading = false;
  String? _error;

  bool get _valid =>
      _ctrl.text.replaceAll(RegExp(r'\D'), '').length == 9;

  String get _fullPhone =>
      '+998${_ctrl.text.replaceAll(RegExp(r'\D'), '')}';

  Future<void> _sendOtp() async {
    if (!_valid) {
      setState(() => _error = "To'g'ri telefon raqam kiriting");
      return;
    }
    setState(() { _loading = true; _error = null; });
    try {
      await Supabase.instance.client.auth.signInWithOtp(
        phone: _fullPhone,
      );
      if (mounted) context.push('/auth/otp', extra: _fullPhone);
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = 'Xatolik yuz berdi. Qayta urinib ko\'ring');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              Center(
                child: Container(
                  width: 90, height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.phone_android_rounded,
                    size: 44, color: AppColors.primary),
                ),
              ),
              const SizedBox(height: 32),
              const Text('Kirish',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text('Telefon raqamingizni kiriting.\nSizga tasdiqlash kodi yuboriladi.',
                style: TextStyle(fontSize: 15, color: Colors.grey[600], height: 1.5)),
              const SizedBox(height: 36),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: _error != null ? AppColors.error : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
                    decoration: const BoxDecoration(
                      border: Border(right: BorderSide(color: AppColors.divider))),
                    child: const Row(children: [
                      Text('🇺🇿', style: TextStyle(fontSize: 20)),
                      SizedBox(width: 6),
                      Text('+998',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ]),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(9),
                      ],
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500,
                        letterSpacing: 1),
                      decoration: const InputDecoration(
                        hintText: '90 123 45 67',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 16),
                        filled: false,
                      ),
                      onChanged: (_) => setState(() => _error = null),
                      onSubmitted: (_) => _sendOtp(),
                    ),
                  ),
                ]),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 10, left: 4),
                  child: Row(children: [
                    const Icon(Icons.error_outline,
                      color: AppColors.error, size: 16),
                    const SizedBox(width: 6),
                    Expanded(child: Text(_error!,
                      style: const TextStyle(
                        color: AppColors.error, fontSize: 13))),
                  ]),
                ),
              const SizedBox(height: 28),
              ElevatedButton(
                onPressed: _loading ? null : _sendOtp,
                child: _loading
                    ? const SizedBox(width: 22, height: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5))
                    : const Text('Kodni olish'),
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  'Kirish orqali Foydalanish shartlariga rozilik bildirasiz',
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }
}
