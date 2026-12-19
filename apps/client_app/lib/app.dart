import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';
import 'package:kaba_design_system/kaba_design_system.dart';

import 'routing/router.dart';

class KabaClientApp extends ConsumerWidget {
  const KabaClientApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    return MaterialApp.router(
      title: 'Kaba Express',
      theme: KabaTheme.light(),
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      builder: (context, child) {
        if (!kabaDemoMode) return child ?? const SizedBox.shrink();
        return kabaDemoShell(child: child, phoneFrame: true);
      },
    );
  }
}
