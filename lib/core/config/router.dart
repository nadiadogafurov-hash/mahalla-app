import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../presentation/auth/pages/splash_page.dart';
import '../../presentation/auth/pages/phone_page.dart';
import '../../presentation/auth/pages/otp_page.dart';
import '../../presentation/location/pages/location_picker_page.dart';
import '../../presentation/main_shell/main_shell.dart';
import '../../presentation/home/pages/home_page.dart';
import '../../presentation/listings/pages/listings_page.dart';
import '../../presentation/listings/pages/listing_detail_page.dart';
import '../../presentation/listings/pages/post_listing_page.dart';
import '../../presentation/business/pages/businesses_page.dart';
import '../../presentation/business/pages/business_detail_page.dart';
import '../../presentation/chat/pages/conversations_page.dart';
import '../../presentation/chat/pages/chat_page.dart';
import '../../presentation/profile/pages/profile_page.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: _rootKey,
  initialLocation: '/',
  redirect: (context, state) async {
    final user = Supabase.instance.client.auth.currentUser;
    final prefs = await SharedPreferences.getInstance();
    final hasLocation = prefs.getString('district_id') != null;
    final loc = state.matchedLocation;
    if (loc == '/') return null;
    if (user == null && !loc.startsWith('/auth')) return '/auth/phone';
    if (user != null && !hasLocation && loc != '/location') return '/location';
    return null;
  },
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/auth/phone', builder: (_, __) => const PhonePage()),
    GoRoute(path: '/auth/otp', builder: (_, s) => OtpPage(phone: s.extra as String)),
    GoRoute(path: '/location', builder: (_, __) => const LocationPickerPage()),
    ShellRoute(
      navigatorKey: _shellKey,
      builder: (_, __, child) => MainShell(child: child),
      routes: [
        GoRoute(path: '/home',       pageBuilder: (_, __) => const NoTransitionPage(child: HomePage())),
        GoRoute(path: '/market',     pageBuilder: (_, __) => const NoTransitionPage(child: ListingsPage())),
        GoRoute(path: '/chat',       pageBuilder: (_, __) => const NoTransitionPage(child: ConversationsPage())),
        GoRoute(path: '/profile',    pageBuilder: (_, __) => const NoTransitionPage(child: ProfilePage())),
        GoRoute(path: '/businesses', pageBuilder: (_, __) => const NoTransitionPage(child: BusinessesPage())),
      ],
    ),
    // Shell tashqarisidagi sahifalar (to'liq ekran, bottom nav yo'q)
    GoRoute(path: '/post',         builder: (_, __) => const PostListingPage()),
    GoRoute(path: '/listing/:id',  builder: (_, s) => ListingDetailPage(id: s.pathParameters['id']!)),
    GoRoute(path: '/business/:id', builder: (_, s) => BusinessDetailPage(id: s.pathParameters['id']!)),
    GoRoute(path: '/chat/:id',     builder: (_, s) => ChatPage(conversationId: s.pathParameters['id']!, listingTitle: s.extra as String? ?? '')),
  ],
  errorBuilder: (context, state) => Scaffold(body: Center(child: TextButton(onPressed: () => context.go('/home'), child: const Text('Bosh sahifaga qaytish')))),
);
