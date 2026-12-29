import 'package:flutter/widgets.dart';

import '../../features/account/domain/entities/account_settings.dart';
import '../../features/account/presentation/bloc/account_bloc.dart';

/// Lightweight English / Lao localization helper driven by [AccountBloc]'s
/// [AppLanguage] preference.
///
/// Defaults cleanly to English when [AccountBloc] is absent (such as in
/// isolated widget tests), keeping English-first assertions green.
class AppStrings {
  const AppStrings._(this.language);

  final AppLanguage language;

  bool get isLao => language == AppLanguage.lao;

  static const AppStrings english = AppStrings._(AppLanguage.english);
  static const AppStrings lao = AppStrings._(AppLanguage.lao);

  static AppStrings of(BuildContext context) {
    final lang = AccountBloc.watchData(context)?.language ?? AppLanguage.english;
    return lang == AppLanguage.lao ? lao : english;
  }

  // Bottom navigation
  String get navHome => isLao ? 'ໜ້າຫຼັກ' : 'Home';
  String get navHistory => isLao ? 'ປະຫວັດ' : 'History';
  String get navAccount => isLao ? 'ບັນຊີ' : 'Account';

  // Home
  String get whereTo => isLao ? 'ໄປໃສດີ?' : 'Where to?';
  String get now => isLao ? 'ດຽວນີ້' : 'Now';
  String get savedPlaces => isLao ? 'ສະຖານທີ່ບັນທຶກໄວ້' : 'Saved places';
  String get vehicleCar => isLao ? 'ລົດໃຫຍ່' : 'Car';
  String get vehicleMotorbike => isLao ? 'ລົດຈັກ' : 'Motorbike';
  String get vehicleCarSubtitle => isLao ? '4 ບ່ອນນັ່ງ · ສະດວກສະບາຍ' : '4 seats · Comfort';
  String get vehicleMotorbikeSubtitle => isLao ? '1 ບ່ອນນັ່ງ · ວ່ອງໄວ' : '1 seat · Fast';

  // Ride Selection
  String get chooseARide => isLao ? 'ເລືອກປະເພດລົດ' : 'Choose a ride';
  String get faresEstimateSubtitle =>
      isLao ? 'ຄ່າໂດຍສານເປັນເງິນກີບ (₭).' : 'Fares are estimates in Lao kip.';
  String get upfrontFareSubtitle =>
      isLao ? 'ລາຄາຄົງທີ່ລ່ວງໜ້າ (₭)' : 'Upfront fixed fare in Lao kip';
  String get payDriverDirectly => isLao
      ? 'ຈ່າຍກັບຄົນຂັບໂດຍຕົງ · ເງິນສົດ ຫຼື QR'
      : 'Pay driver directly · Cash or QR';
  String get confirmRide => isLao ? 'ຢືນຢັນການເອີ້ນລົດ' : 'Confirm ride';
  String get change => isLao ? 'ປ່ຽນ' : 'Change';
  String get fromLabel => isLao ? 'ຈາກ' : 'From';
  String get toLabel => isLao ? 'ໄປ' : 'To';
  String seatsLabel(int count) => isLao
      ? '$count ບ່ອນນັ່ງ'
      : count == 1
          ? '1 seat'
          : '$count seats';
  String arrivalIn(String window) =>
      isLao ? 'ມາຮອດໃນ $window' : 'Arrival in $window';

  // History
  String get historyTitle => isLao ? 'ປະຫວັດການເດີນທາງ' : 'History';
  String get filterAll => isLao ? 'ທັງໝົດ' : 'All';
  String get filterCompleted => isLao ? 'ສຳເລັດ' : 'Completed';
  String get filterCancelled => isLao ? 'ຍົກເລີກ' : 'Cancelled';
  String get recentTrips => isLao ? 'ຖ້ຽວລ່າສຸດ' : 'Recent trips';
  String get tripReceipt => isLao ? 'ໃບບິນການເດີນທາງ' : 'Trip receipt';
  String get repeatTrip => isLao ? 'ເດີນທາງອີກຄັ້ງ' : 'Repeat trip';
  String get close => isLao ? 'ປິດ' : 'Close';

  // Account / Settings
  String get accountTitle => isLao ? 'ບັນຊີ' : 'Account';
  String get preferencesSection => isLao ? 'ການຕັ້ງຄ່າ' : 'PREFERENCES';
  String get settings => isLao ? 'ຕັ້ງຄ່າ' : 'Settings';
  String get helpAndSafety =>
      isLao ? 'ຊ່ວຍເຫຼືອ ແລະ ຄວາມປອດໄພ' : 'Help & safety';
  String get signOut => isLao ? 'ອອກຈາກລະບົບ' : 'Sign out';

  // Recovery states
  String get noDriverTitle => isLao ? 'ບໍ່ພົບຄົນຂັບ' : 'No driver found';
  String get noDriverSubtitle => isLao
      ? 'ບໍ່ມີຄົນຂັບວ່າງໃກ້ຈຸດຮັບຂອງທ່ານໃນຂະນະນີ້. ກະລຸນາລອງໃໝ່ອີກຄັ້ງ.'
      : 'No nearby drivers are available right now. Please try again.';
  String get driverCancelledTitle =>
      isLao ? 'ຄົນຂັບຍົກເລີກຖ້ຽວ' : 'Driver cancelled';
  String get driverCancelledSubtitle => isLao
      ? 'ຄົນຂັບຂອງທ່ານຍົກເລີກກ່ອນມາຮັບ. ລອງຊອກຫາຄົນຂັບໃໝ່ບໍ?'
      : 'Your driver cancelled before pickup. Would you like to find another driver?';
  String get tryAgain => isLao ? 'ລອງໃໝ່ອີກຄັ້ງ' : 'Try again';
  String get backToHome => isLao ? 'ກັບໜ້າຫຼັກ' : 'Back to Home';

  // DestinationSearchPage
  String get setPickupTitle => isLao ? 'ຕັ້ງຈຸດຮັບ' : 'Set pickup';
  String get planYourRide => isLao ? 'ວາງແຜນການເດີນທາງ' : 'Plan your ride';
  String get pickupPlaceholder => isLao ? 'ຈຸດຮັບ' : 'Pickup location';
  String get chooseOnMap => isLao ? 'ເລືອກເທິງແຜນທີ່' : 'Choose on map';
  String get popularInVientiane =>
      isLao ? 'ສະຖານທີ່ຍອດນິຍົມໃນວຽງຈັນ' : 'POPULAR IN VIENTIANE';
  String get recentSearches => isLao ? 'ລ່າສຸດ' : 'RECENT';
  String get useCurrentLocation =>
      isLao ? 'ໃຊ້ຕຳແໜ່ງປັດຈຸບັນ' : 'Use current location';
  String get savedPlacesSection => isLao ? 'ສະຖານທີ່ບັນທຶກໄວ້' : 'SAVED PLACES';

  // DriverChatPage
  String get chatPlaceholder =>
      isLao ? 'ເພີ່ມໝາຍເຫດຈຸດຮັບ ຫຼື ຂໍ້ຄວາມ…' : 'Add pickup note or message…';
  List<String> get quickReplies => isLao
      ? const [
          'ຂ້ອຍຢູ່ຈຸດຮັບແລ້ວ',
          'ກຳລັງລົງໄປໃນ 2 ນາທີ',
          'ລໍຖ້າຢູ່ປະຕູໃຫຍ່',
          'ມາຮອດແລ້ວກະລຸນາໂທ',
        ]
      : const [
          "I'm at the pickup point",
          'Coming down in 2 min',
          'Waiting at the main gate',
          'Please call when you arrive',
        ];

  // SafetyPage
  String get emergencyHotlines =>
      isLao ? 'ສາຍດ່ວນສຸກເສີນ (ລາວ)' : 'EMERGENCY HOTLINES (LAOS)';
  String get policeEmergency => isLao ? 'ແຈ້ງເຫດຕຳຫຼວດ' : 'Police emergency';
  String get ambulanceRescue =>
      isLao ? 'ລົດສຸກເສີນ / ກູ້ໄພ' : 'Ambulance / Rescue';
  String get trustedContacts =>
      isLao ? 'ຜູ້ຕິດຕໍ່ສຸກເສີນ' : 'TRUSTED CONTACTS';
  String get supportSection => isLao ? 'ຊ່ວຍເຫຼືອ' : 'SUPPORT';

  // SettingsPage
  String get appearanceSection => isLao ? 'ຮູບແບບໜ້າຈໍ' : 'APPEARANCE';
  String get languageSection => isLao ? 'ພາສາ' : 'Language';
  String get notificationsSection => isLao ? 'ການແຈ້ງເຕືອນ' : 'NOTIFICATIONS';
  String get rideNotifications =>
      isLao ? 'ການແຈ້ງເຕືອນຖ້ຽວລົດ' : 'Ride notifications';

  // EditProfilePage & SavedPlacesPage
  String get editProfile => isLao ? 'ແກ້ໄຂໂປຣໄຟລ໌' : 'Edit profile';
  String get save => isLao ? 'ບັນທຶກ' : 'Save';
  String get savedPlacesTitle => isLao ? 'ສະຖານທີ່ບັນທຶກໄວ້' : 'Saved places';

  // Driver Mode
  String get navDrive => isLao ? 'ຂັບລົດ' : 'Drive';
  String get goOnline => isLao ? 'ເປີດຮັບງານ (Online)' : 'Go Online';
  String get goOffline => isLao ? 'ປິດຮັບງານ (Offline)' : 'Go Offline';
  String get driverOfflineTitle =>
      isLao ? 'ທ່ານກຳລັງ Offline' : 'You are offline';
  String get driverOfflineSubtitle => isLao
      ? 'ກົດ Go Online ເພື່ອເລີ່ມຮັບຖ້ຽວລົດໃນວຽງຈັນ.'
      : 'Go online to start receiving ride requests in Vientiane.';
  String get driverOnlineWaiting =>
      isLao ? 'ກຳລັງຊອກຫາຜູ້ໂດຍສານໃກ້ຄຽງ…' : 'Looking for nearby riders…';
  String get incomingRequestTitle =>
      isLao ? 'ມີງານໃໝ່ເຂົ້າມາ' : 'New ride request';
  String get acceptRide => isLao ? 'ຮັບງານ' : 'Accept';
  String get declineRide => isLao ? 'ປະຕິເສດ' : 'Decline';
  String get headingToPickup =>
      isLao ? 'ກຳລັງໄປຮັບຜູ້ໂດຍສານ' : 'Heading to pickup';
  String get arrivedAtPickup =>
      isLao ? 'ມາຮອດຈຸດຮັບແລ້ວ' : 'Arrived at pickup';
  String get startTrip => isLao ? 'ເລີ່ມເດີນທາງ' : 'Start trip';
  String get completeTrip => isLao ? 'ສິ້ນສຸດຖ້ຽວລົດ' : 'Complete trip';
  String get collectFareNote =>
      isLao ? 'ເກັບເງິນກັບຜູ້ໂດຍສານ · ເງິນສົດ ຫຼື QR' : 'Collect from rider · Cash or QR';
  String get backOnline => isLao ? 'ກັບໄປຮັບງານຕໍ່' : 'Back online';
  String get earningsSection => isLao ? 'ລາຍຮັບ' : 'EARNINGS';
  String get todayEarnings => isLao ? 'ມື້ນີ້' : 'Today';
  String get weekEarnings => isLao ? 'ອາທິດນີ້' : 'This week';
  String get vehicleSection => isLao ? 'ຂໍ້ມູນລົດ' : 'VEHICLE';
  String get modeSection => isLao ? 'ໂໝດການໃຊ້ງານ' : 'MODE';
  String get switchToDriverMode =>
      isLao ? 'ສະຫຼັບເປັນໂໝດຄົນຂັບ' : 'Switch to Driver mode';
  String get switchToRiderMode =>
      isLao ? 'ສະຫຼັບເປັນໂໝດຜູ້ໂດຍສານ' : 'Switch to Rider mode';
  String get riderRoleLabel => isLao ? 'ຜູ້ໂດຍສານ' : 'Rider';
  String get driverRoleLabel => isLao ? 'ຄົນຂັບ' : 'Driver';

  // Online Driver Onboarding (KYC)
  String get becomeADriver => isLao ? 'ສະໝັກເປັນຄົນຂັບ' : 'Become a driver';
  String get applicationPending => isLao
      ? 'ໃບສະໝັກຄົນຂັບ · ລໍຖ້າອະນຸມັດ'
      : 'Driver application · Pending';
  String get driverOnboardingTitle =>
      isLao ? 'ສະໝັກເປັນຄົນຂັບ' : 'Driver application';
  String get submitApplication => isLao ? 'ສົ່ງໃບສະໝັກ' : 'Submit application';
  String get approveDemoDriver =>
      isLao ? 'ອະນຸມັດທັນທີ (Demo)' : 'Approve now (Demo)';

  // Driver Navigation & Cancellation
  String get navigate => isLao ? 'ນຳທາງ' : 'Navigate';
  String get cancelTrip => isLao ? 'ຍົກເລີກ' : 'Cancel';
  String get cancelReasonTitle =>
      isLao ? 'ຍົກເລີກການໄປຮັບນີ້ບໍ?' : 'Cancel this pickup?';
  List<String> get driverCancelReasons => isLao
      ? const [
          'ບໍ່ພົບຜູ້ໂດຍສານ',
          'ຈຸດຮັບບໍ່ຖືກຕ້ອງ',
          'ລົດມີບັນຫາ',
          'ລົດຕິດໜັກ',
        ]
      : const [
          'Rider no-show',
          'Wrong pickup location',
          'Vehicle issue',
          'Heavy traffic',
        ];
}
