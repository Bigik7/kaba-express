import 'package:backoffice_web/features/auth/login_screen.dart';
import 'package:backoffice_web/features/auth/staff_session.dart';
import 'package:backoffice_web/features/shell/zones_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _Refresh(ref);
  ref.onDispose(refresh.dispose);
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: refresh,
    redirect: (context, state) {
      final account = ref.read(staffSessionProvider);
      final loc = state.matchedLocation;
      if (account == null) {
        return loc == '/login' ? null : '/login';
      }
      final home = account.role == UserRole.superAdmin ? '/super' : '/zone';
      if (loc == '/login' || (loc == '/super' && home == '/zone') || (loc == '/zone' && home == '/super')) {
        return home;
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const StaffLoginScreen()),
      GoRoute(path: '/super', builder: (context, state) => const ZonesScreen(scope: ZoneScope.all)),
      GoRoute(path: '/zone', builder: (context, state) => const ZonesScreen(scope: ZoneScope.own)),
    ],
  );
});

class _Refresh extends ChangeNotifier {
  _Refresh(Ref ref) {
    ref.listen(staffSessionProvider, (previous, next) => notifyListeners());
  }
}

class KabaBackofficeApp extends ConsumerWidget {
  const KabaBackofficeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'Kaba Back-office',
      theme: KabaTheme.light(),
      debugShowCheckedModeBanner: false,
      routerConfig: ref.watch(routerProvider),
      builder: (context, child) {
        if (!kabaDemoMode) return child ?? const SizedBox.shrink();
        return kabaDemoShell(child: child);
      },
    );
  }
}
