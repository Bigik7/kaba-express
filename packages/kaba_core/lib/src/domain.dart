enum UserRole {
  client('client', 'Client'),
  courier('courier', 'Livreur'),
  zoneAdmin('zone_admin', 'Admin de zone'),
  superAdmin('super_admin', 'Super Admin');

  const UserRole(this.wire, this.label);
  final String wire;
  final String label;

  static UserRole fromWire(String value) {
    return UserRole.values.firstWhere(
      (role) => role.wire == value,
      orElse: () => UserRole.client,
    );
  }
}

enum EmploymentType {
  employee('employee', 'Salarié flotte'),
  freelance('freelance', 'Partenaire freelance');

  const EmploymentType(this.wire, this.label);
  final String wire;
  final String label;
}

enum CourierAvailability {
  offDuty('off_duty', 'Hors service'),
  available('available', 'Disponible'),
  onMission('on_mission', 'En mission'),
  pause('pause', 'En pause');

  const CourierAvailability(this.wire, this.label);
  final String wire;
  final String label;
}

enum OrderStatus {
  draft('draft', 'Brouillon'),
  awaitingPayment('awaiting_payment', 'Paiement en cours'),
  scheduled('scheduled', 'Programmée'),
  created('created', 'Confirmée'),
  assigned('assigned', 'Livreur en route'),
  pickingUp('picking_up', 'Livreur en route'),
  pickedUp('picked_up', 'Récupérée'),
  delivering('delivering', 'En route'),
  delivered('delivered', 'Livrée'),
  deliveryFailed('delivery_failed', 'Échec'),
  returned('returned', 'Retournée'),
  cancelled('cancelled', 'Annulée'),
  refunded('refunded', 'Remboursée'),
  closed('closed', 'Clôturée');

  const OrderStatus(this.wire, this.label);
  final String wire;
  final String label;

  static OrderStatus fromWire(String value) {
    return OrderStatus.values.firstWhere(
      (status) => status.wire == value,
      orElse: () => OrderStatus.draft,
    );
  }
}

enum AfterDropoffMode {
  returnHome('return_home', 'Retour vers la zone d’attache'),
  takeInDropoffZone('take_in_dropoff_zone', 'Prise de courses dans la zone de dépôt');

  const AfterDropoffMode(this.wire, this.label);
  final String wire;
  final String label;
}

enum PolicyAudience {
  employee('employee'),
  freelance('freelance'),
  all('all');

  const PolicyAudience(this.wire);
  final String wire;
}

class InterZonePolicy {
  const InterZonePolicy({
    required this.afterDropoffMode,
    required this.appliesTo,
    this.maxJobsOutside,
    this.maxMinutesOutside,
  });

  final AfterDropoffMode afterDropoffMode;
  final PolicyAudience appliesTo;
  final int? maxJobsOutside;
  final int? maxMinutesOutside;

  /// RG-17. Les salariés rentrent par défaut. Les freelances enchaînent N courses / T minutes.
  bool canTakeJob({
    required EmploymentType employmentType,
    required int jobsAlreadyTaken,
    required int minutesOutside,
  }) {
    final audience = switch (employmentType) {
      EmploymentType.employee => PolicyAudience.employee,
      EmploymentType.freelance => PolicyAudience.freelance,
    };
    if (appliesTo != PolicyAudience.all && appliesTo != audience) {
      return false;
    }
    if (afterDropoffMode == AfterDropoffMode.returnHome) {
      return false;
    }
    final jobsCap = maxJobsOutside;
    final minutesCap = maxMinutesOutside;
    if (jobsCap != null && jobsAlreadyTaken >= jobsCap) {
      return false;
    }
    if (minutesCap != null && minutesOutside >= minutesCap) {
      return false;
    }
    return true;
  }

  static InterZonePolicy defaultsFor(EmploymentType type) {
    if (type == EmploymentType.employee) {
      return const InterZonePolicy(
        afterDropoffMode: AfterDropoffMode.returnHome,
        appliesTo: PolicyAudience.employee,
      );
    }
    return const InterZonePolicy(
      afterDropoffMode: AfterDropoffMode.takeInDropoffZone,
      appliesTo: PolicyAudience.freelance,
      maxJobsOutside: 2,
      maxMinutesOutside: 45,
    );
  }
}

class ZoneSummary {
  const ZoneSummary({
    required this.id,
    required this.code,
    required this.name,
    required this.hubName,
    required this.neighborhoods,
  });

  final String id;
  final String code;
  final String name;
  final String hubName;
  final List<String> neighborhoods;

  factory ZoneSummary.fromJson(Map<String, dynamic> json) {
    return ZoneSummary(
      id: json['id'] as String,
      code: json['code'] as String,
      name: json['name'] as String,
      hubName: (json['hubName'] ?? '') as String,
      neighborhoods: ((json['neighborhoods'] as List?) ?? const []).cast<String>(),
    );
  }
}

const lomeZones = <ZoneSummary>[
  ZoneSummary(
    id: '22222222-2222-4222-8222-222222222201',
    code: 'LOM-CEN',
    name: 'Centre / Nyékonakpoè',
    hubName: 'Hub Centre — Grand Marché',
    neighborhoods: ['Nyékonakpoè', 'Kodjoviakopé', 'Adawlato', 'Assigamé', 'Hanoukopé', 'Kokétimé'],
  ),
  ZoneSummary(
    id: '22222222-2222-4222-8222-222222222202',
    code: 'LOM-TOK',
    name: 'Tokoin / Hédzranawoé',
    hubName: 'Hub Tokoin Casablanca',
    neighborhoods: ['Tokoin', 'Hédzranawoé', 'Nukafu', 'Doumassessé'],
  ),
  ZoneSummary(
    id: '22222222-2222-4222-8222-222222222203',
    code: 'LOM-BEZ',
    name: 'Bè / Baguida',
    hubName: 'Hub Bè Kpota',
    neighborhoods: ['Bè', 'Akodésséwa', 'Kagomé', 'Baguida', 'Avépozo'],
  ),
  ZoneSummary(
    id: '22222222-2222-4222-8222-222222222204',
    code: 'LOM-AGO',
    name: 'Agoè',
    hubName: 'Hub Agoè-Nyivé',
    neighborhoods: ['Agoè-Nyivé', 'Agoè-Assiyéyé', 'Cacavéli', 'Totsi', 'Agbalépédogan'],
  ),
  ZoneSummary(
    id: '22222222-2222-4222-8222-222222222205',
    code: 'LOM-ADI',
    name: 'Adidogomé',
    hubName: 'Hub Adidogomé',
    neighborhoods: ['Adidogomé', 'Sagbado', 'Amadahomé', 'Djidjolé', 'Avédji'],
  ),
];

ZoneSummary? zoneByCode(String code) {
  for (final zone in lomeZones) {
    if (zone.code == code) return zone;
  }
  return null;
}

class AuthUser {
  const AuthUser({
    required this.id,
    required this.phone,
    required this.role,
    this.fullName,
    this.zoneIds = const [],
  });

  final String id;
  final String phone;
  final String? fullName;
  final UserRole role;
  final List<String> zoneIds;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as String,
      phone: json['phone'] as String,
      fullName: json['fullName'] as String?,
      role: UserRole.fromWire(json['role'] as String),
      zoneIds: ((json['zoneIds'] as List?) ?? const []).cast<String>(),
    );
  }
}

class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.user,
    this.refreshToken = '',
    this.expiresIn = 900,
  });

  final String accessToken;
  final String refreshToken;
  final int expiresIn;
  final AuthUser user;

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['accessToken'] as String,
      refreshToken: (json['refreshToken'] as String?) ?? '',
      expiresIn: (json['expiresIn'] as int?) ?? 900,
      user: AuthUser.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}

class ClientProfile {
  const ClientProfile({
    required this.id,
    required this.phone,
    required this.role,
    this.fullName,
    this.email,
    this.locale = 'fr',
    this.accountKind = 'individual',
    this.legalName,
    this.address,
    this.landmark,
    this.sms = true,
    this.whatsapp = true,
    this.promos = false,
  });

  final String id;
  final String phone;
  final UserRole role;
  final String? fullName;
  final String? email;
  final String locale;
  final String accountKind;
  final String? legalName;
  final String? address;
  final String? landmark;
  final bool sms;
  final bool whatsapp;
  final bool promos;

  factory ClientProfile.fromJson(Map<String, dynamic> json) {
    final prefs = (json['preferences'] as Map?) ?? const {};
    return ClientProfile(
      id: json['id'] as String,
      phone: json['phone'] as String,
      role: UserRole.fromWire(json['role'] as String),
      fullName: json['fullName'] as String?,
      email: json['email'] as String?,
      locale: (json['locale'] as String?) ?? 'fr',
      accountKind: (json['accountKind'] as String?) ?? 'individual',
      legalName: json['legalName'] as String?,
      address: json['address'] as String?,
      landmark: json['landmark'] as String?,
      sms: prefs['sms'] != false,
      whatsapp: prefs['whatsapp'] != false,
      promos: prefs['promos'] == true,
    );
  }
}

class CourierProfile {
  const CourierProfile({
    required this.id,
    required this.phone,
    required this.employmentType,
    required this.availability,
    this.fullName,
    this.employeeNo,
    this.contractType,
    this.homeZoneCode,
    this.homeZoneName,
    this.plate,
    this.vehicleModel,
    this.personalVehicle = false,
  });

  final String id;
  final String phone;
  final String? fullName;
  final EmploymentType employmentType;
  final String? employeeNo;
  final String? contractType;
  final String availability;
  final String? homeZoneCode;
  final String? homeZoneName;
  final String? plate;
  final String? vehicleModel;
  final bool personalVehicle;

  factory CourierProfile.fromJson(Map<String, dynamic> json) {
    return CourierProfile(
      id: json['id'] as String,
      phone: json['phone'] as String,
      fullName: json['fullName'] as String?,
      employmentType: json['employmentType'] == 'employee' ? EmploymentType.employee : EmploymentType.freelance,
      employeeNo: json['employeeNo'] as String?,
      contractType: json['contractType'] as String?,
      availability: (json['availability'] as String?) ?? 'off_duty',
      homeZoneCode: json['homeZoneCode'] as String?,
      homeZoneName: json['homeZoneName'] as String?,
      plate: json['plate'] as String?,
      vehicleModel: json['vehicleModel'] as String?,
      personalVehicle: json['personalVehicle'] == true,
    );
  }
}

class ZoneAdminAccount {
  const ZoneAdminAccount({
    required this.id,
    required this.phone,
    required this.zoneCode,
    required this.zoneName,
    this.fullName,
  });

  final String id;
  final String phone;
  final String? fullName;
  final String zoneCode;
  final String zoneName;

  factory ZoneAdminAccount.fromJson(Map<String, dynamic> json) {
    return ZoneAdminAccount(
      id: json['id'] as String,
      phone: json['phone'] as String,
      fullName: json['fullName'] as String?,
      zoneCode: json['zoneCode'] as String,
      zoneName: json['zoneName'] as String,
    );
  }
}

class DevAccount {
  const DevAccount({
    required this.phone,
    required this.fullName,
    required this.role,
    this.zoneCode,
    this.employmentType,
    this.employeeNo,
    this.plate,
    this.vehicleModel,
  });

  final String phone;
  final String fullName;
  final UserRole role;
  final String? zoneCode;
  final EmploymentType? employmentType;
  final String? employeeNo;
  final String? plate;
  final String? vehicleModel;
}

abstract final class DevOtp {
  static const code = '123456';
}

const devAccounts = <DevAccount>[
  DevAccount(phone: '+22890000001', fullName: 'Ama Seka', role: UserRole.superAdmin),
  DevAccount(
    phone: '+22890000011',
    fullName: 'Koffi Agbeko',
    role: UserRole.zoneAdmin,
    zoneCode: 'LOM-CEN',
  ),
  DevAccount(
    phone: '+22890000012',
    fullName: 'Esi Lawson',
    role: UserRole.zoneAdmin,
    zoneCode: 'LOM-TOK',
  ),
  DevAccount(
    phone: '+22890000013',
    fullName: 'Yao Koffi',
    role: UserRole.zoneAdmin,
    zoneCode: 'LOM-BEZ',
  ),
  DevAccount(
    phone: '+22890000014',
    fullName: 'Akoua Dossou',
    role: UserRole.zoneAdmin,
    zoneCode: 'LOM-AGO',
  ),
  DevAccount(
    phone: '+22890000015',
    fullName: 'Komlan Akakpo',
    role: UserRole.zoneAdmin,
    zoneCode: 'LOM-ADI',
  ),
  DevAccount(
    phone: '+22890100001',
    fullName: 'Kodjo Afanou',
    role: UserRole.courier,
    zoneCode: 'LOM-TOK',
    employmentType: EmploymentType.employee,
    employeeNo: 'KB-LOM-048',
    plate: 'TG 4521 AB',
    vehicleModel: 'Yamaha Crypton',
  ),
  DevAccount(
    phone: '+22890100002',
    fullName: 'Afi Dosseh',
    role: UserRole.courier,
    zoneCode: 'LOM-CEN',
    employmentType: EmploymentType.freelance,
  ),
  DevAccount(phone: '+22890200001', fullName: 'Mawuli Abalo', role: UserRole.client),
];

DevAccount? devAccountByPhone(String phone) {
  for (final account in devAccounts) {
    if (account.phone == phone) return account;
  }
  return null;
}

String formatFcfa(int amount) {
  final negative = amount < 0;
  final digits = amount.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    if (i > 0 && remaining % 3 == 0) {
      buffer.write('\u00A0');
    }
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}$buffer\u00A0FCFA';
}

String? normalizeTogoPhone(String input) {
  final digits = input.replaceAll(RegExp(r'\D'), '');
  if (digits.startsWith('228') && digits.length == 11) {
    return '+$digits';
  }
  if (digits.length == 8) {
    return '+228$digits';
  }
  return null;
}
