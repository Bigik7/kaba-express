import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kaba_core/kaba_core.dart';

final kabaGatewayProvider = Provider<KabaGateway>((ref) => createDefaultKabaGateway());

class ClientSession {
  const ClientSession({required this.phone, this.fullName, required this.isNew});

  final String phone;
  final String? fullName;
  final bool isNew;

  String get greetingName {
    final name = fullName?.trim();
    if (name == null || name.isEmpty) return 'à Lomé';
    return name.split(' ').first;
  }
}

class SessionController extends Notifier<ClientSession?> {
  String? pendingPhone;
  String? pendingName;
  bool pendingSignup = false;

  @override
  ClientSession? build() => null;

  Future<String?> start({
    required String rawPhone,
    required bool signup,
    String? fullName,
    String channel = 'sms',
  }) async {
    if (signup && (fullName == null || fullName.trim().length < 2)) {
      return 'Indiquez votre nom complet.';
    }
    try {
      final challenge = await ref.read(kabaGatewayProvider).requestOtp(phone: rawPhone, channel: channel);
      pendingPhone = challenge.phone;
      pendingName = fullName?.trim();
      pendingSignup = signup;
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
      if (session.user.role != UserRole.client) {
        await gateway.logout();
        return 'Ce numéro est un compte ${session.user.role.label}. Ouvrez l’application correspondante.';
      }
      var name = session.user.fullName ?? pendingName;
      if (pendingName != null && pendingName!.isNotEmpty) {
        final profile = await gateway.updateMe({'fullName': pendingName});
        name = profile.fullName ?? name;
      }
      state = ClientSession(phone: phone, fullName: name, isNew: pendingSignup);
      return null;
    } on KabaApiException catch (error) {
      return error.message;
    }
  }

  Future<void> signOut() async {
    await ref.read(kabaGatewayProvider).logout();
    state = null;
    pendingPhone = null;
    pendingName = null;
  }
}

final sessionProvider = NotifierProvider<SessionController, ClientSession?>(SessionController.new);
