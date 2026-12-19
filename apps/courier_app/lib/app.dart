import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import 'features/auth/courier_session.dart';
import 'features/auth/login_screen.dart';
import 'features/dashboard/dashboard_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _Refresh(ref);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final signedIn = ref.read(courierSessionProvider) != null;
      final loc = state.matchedLocation;
      if (!signedIn && loc == '/dashboard') return '/login';
      if (signedIn && loc == '/login') return '/dashboard';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const CourierLoginScreen()),
      GoRoute(path: '/dashboard', builder: (context, state) => const DashboardScreen()),
    ],
  );
});

class _Refresh extends ChangeNotifier {
  _Refresh(Ref ref) {
    ref.listen(courierSessionProvider, (previous, next) => notifyListeners());
  }
}

class KabaCourierApp extends ConsumerWidget {
  const KabaCourierApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Kaba Livreur',
      theme: KabaTheme.light(),
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        if (!kabaDemoMode) return child ?? const SizedBox.shrink();
        return kabaDemoShell(child: child, phoneFrame: true);
      },
    );
  }
}
