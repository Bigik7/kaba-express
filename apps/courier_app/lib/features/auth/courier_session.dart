import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';

final kabaGatewayProvider = Provider<KabaGateway>((ref) => createDefaultKabaGateway());

class CourierShift {
  const CourierShift({required this.account, this.onDuty = false});

  final DevAccount account;
  final bool onDuty;
}

class CourierSessionController extends Notifier<CourierShift?> {
  String? pendingPhone;

  @override
  CourierShift? build() => null;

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
      if (session.user.role != UserRole.courier) {
        await gateway.logout();
        return 'Numéro livreur inconnu. Comptes de test : 90100001 (salarié) et 90100002 (freelance).';
      }
      final profile = await gateway.courierMe();
      state = CourierShift(
        account: DevAccount(
          phone: profile.phone,
          fullName: profile.fullName ?? '',
          role: UserRole.courier,
          zoneCode: profile.homeZoneCode,
          employmentType: profile.employmentType,
          employeeNo: profile.employeeNo,
          plate: profile.plate,
          vehicleModel: profile.vehicleModel,
        ),
      );
      return null;
    } on KabaApiException catch (error) {
      return error.message;
    }
  }

  void setDuty(bool value) {
    final current = state;
    if (current == null) return;
    state = CourierShift(account: current.account, onDuty: value);
  }

  Future<void> signOut() async {
    await ref.read(kabaGatewayProvider).logout();
    state = null;
    pendingPhone = null;
  }
}

final courierSessionProvider = NotifierProvider<CourierSessionController, CourierShift?>(
  CourierSessionController.new,
);
