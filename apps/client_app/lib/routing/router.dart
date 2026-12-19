import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/otp_screen.dart';
import '../features/auth/phone_screen.dart';
import '../features/auth/session_controller.dart';
import '../features/home/home_screen.dart';
import '../features/rides/new_ride_screen.dart';
import '../features/welcome/welcome_screen.dart';
import 'package:kaba_core/kaba_core.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = ref.read(sessionProvider) != null;
      final loc = state.matchedLocation;
      const authFlow = {'/', '/auth', '/otp'};
      final guarded = loc == '/home' ||
          loc == '/suivi' ||
          loc == '/courses' ||
          loc == '/commandes' ||
          loc == '/profil' ||
          loc == '/nouvelle-course';
      if (!signedIn && guarded) return '/';
      if (signedIn && authFlow.contains(loc)) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (context, state) => const WelcomeScreen()),
      GoRoute(
        path: '/auth',
        builder: (context, state) => PhoneScreen(signup: state.uri.queryParameters['mode'] != 'login'),
      ),
      GoRoute(path: '/otp', builder: (context, state) => const OtpScreen()),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/suivi', builder: (context, state) => const HomeScreen(initialTab: 1)),
      GoRoute(path: '/courses', builder: (context, state) => const HomeScreen(initialTab: 2)),
      GoRoute(path: '/commandes', builder: (context, state) => const HomeScreen(initialTab: 2)),
      GoRoute(path: '/profil', builder: (context, state) => const HomeScreen(initialTab: 3)),
      GoRoute(
        path: '/nouvelle-course',
        builder: (context, state) => NewRideScreen(
          vehicle: RideVehicle.fromWire(state.uri.queryParameters['vehicule'] ?? 'moto'),
        ),
      ),
    ],
  );
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(sessionProvider, (previous, next) => notifyListeners());
  }
}
