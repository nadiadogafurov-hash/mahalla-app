import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'core/config/app_config.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await Hive.initFlutter();

  await Supabase.initialize(
    url: AppConfig.supabaseUrl,
    // ignore: deprecated_member_use
    anonKey: AppConfig.supabaseAnonKey,
  );

  timeago.setLocaleMessages('uz', _UzMessages());

  runApp(const MahallaApp());
}

class _UzMessages implements timeago.LookupMessages {
  @override String prefixAgo() => '';
  @override String prefixFromNow() => '';
  @override String suffixAgo() => 'oldin';
  @override String suffixFromNow() => 'keyin';
  @override String lessThanOneMinute(int s) => 'hozirgina';
  @override String aboutAMinute(int m) => '1 daqiqa';
  @override String minutes(int m) => '$m daqiqa';
  @override String aboutAnHour(int m) => '1 soat';
  @override String hours(int h) => '$h soat';
  @override String aDay(int h) => '1 kun';
  @override String days(int d) => '$d kun';
  @override String aboutAMonth(int d) => '1 oy';
  @override String months(int m) => '$m oy';
  @override String aboutAYear(int y) => '1 yil';
  @override String years(int y) => '$y yil';
  @override String wordSeparator() => ' ';
}
