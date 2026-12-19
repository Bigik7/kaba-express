import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';

final kabaGatewayProvider = Provider<KabaGateway>((ref) => createDefaultKabaGateway());

class StaffSessionController extends Notifier<DevAccount?> {
  String? pendingPhone;

  @override
  DevAccount? build() => null;

  Future<String?> start(String rawPhone) async {
    try {
      final challenge = await ref.read(kabaGatewayProvider).requestOtp(phone: rawPhone);
      pendingPhone = challenge.phone;
      return null;
    } on KabaApiException catch (error) {
      return error.message;
    }
  }

  Future<String?> verify(String code) async {
    final phone = pendingPhone;
    if (phone == null) return 'Demandez d’abord un code.';
    try {
      final gateway = ref.read(kabaGatewayProvider);
      final session = await gateway.verifyOtp(phone: phone, code: code);
      if (session.user.role != UserRole.superAdmin && session.user.role != UserRole.zoneAdmin) {
        await gateway.logout();
        return 'Compte back-office introuvable. Super Admin : 90000001. Admin Tokoin : 90000012.';
      }
      ZoneSummary? zone;
      for (final item in lomeZones) {
        if (session.user.zoneIds.contains(item.id)) {
          zone = item;
          break;
        }
      }
      state = DevAccount(
        phone: session.user.phone,
        fullName: session.user.fullName ?? '',
        role: session.user.role,
        zoneCode: zone?.code,
      );
      return null;
    } on KabaApiException catch (error) {
      return error.message;
    }
  }

  Future<void> signOut() async {
    await ref.read(kabaGatewayProvider).logout();
    state = null;
    pendingPhone = null;
  }
}

final staffSessionProvider = NotifierProvider<StaffSessionController, DevAccount?>(
  StaffSessionController.new,
);
