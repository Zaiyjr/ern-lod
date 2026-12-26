import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/account_settings.dart';
import '../../domain/repositories/account_repository.dart';
import 'account_event.dart';
import 'account_state.dart';

export 'account_event.dart';
export 'account_state.dart';

/// Shared BLoC for rider account profile, saved places, payment preference,
/// appearance/language settings, and trusted safety contacts.
class AccountBloc extends Bloc<AccountEvent, AccountState> {
  AccountBloc({required AccountRepository repository})
      : _repository = repository,
        super(AccountState(data: repository.load())) {
    on<AccountStarted>(_onStarted);
    on<AccountSyncedWithUser>(_onSyncedWithUser);
    on<AccountProfileUpdated>(_onProfileUpdated);
    on<AccountPaymentMethodUpdated>(_onPaymentMethodUpdated);
    on<AccountSavedPlaceUpserted>(_onSavedPlaceUpserted);
    on<AccountSavedPlaceRemoved>(_onSavedPlaceRemoved);
    on<AccountAppearanceUpdated>(_onAppearanceUpdated);
    on<AccountLanguageUpdated>(_onLanguageUpdated);
    on<AccountNotificationsToggled>(_onNotificationsToggled);
    on<AccountTrustedContactAdded>(_onTrustedContactAdded);
    on<AccountTrustedContactRemoved>(_onTrustedContactRemoved);
    on<AccountRoleUpdated>(_onRoleUpdated);
    on<AccountDriverApplicationSubmitted>(_onDriverApplicationSubmitted);
    on<AccountDriverApplicationApproved>(_onDriverApplicationApproved);
    on<AccountDeleted>(_onAccountDeleted);
  }

  final AccountRepository _repository;

  /// Returns the nearest [AccountBloc] if provided in [context], or null when
  /// a widget is rendered in isolation (e.g., unit/widget tests).
  static AccountBloc? maybeOf(BuildContext context) {
    try {
      return BlocProvider.of<AccountBloc>(context, listen: false);
    } on Object {
      return null;
    }
  }

  /// Watches [AccountData] when [AccountBloc] is in the widget tree, or
  /// returns null cleanly when absent.
  static AccountData? watchData(BuildContext context) {
    try {
      return BlocProvider.of<AccountBloc>(context, listen: true).state.data;
    } on Object {
      return null;
    }
  }

  void _emitSaved(Emitter<AccountState> emit, AccountData next) {
    emit(AccountState(data: _repository.save(next)));
  }

  void _onStarted(AccountStarted event, Emitter<AccountState> emit) {
    emit(AccountState(data: _repository.load()));
  }

  void _onSyncedWithUser(
    AccountSyncedWithUser event,
    Emitter<AccountState> emit,
  ) {
    final name = (event.user.displayName?.trim().isNotEmpty ?? false)
        ? event.user.displayName!.trim()
        : state.data.profile.displayName;
    final next = state.data.copyWith(
      profile: state.data.profile.copyWith(
        displayName: name,
        email: event.user.email,
      ),
    );
    _emitSaved(emit, next);
  }

  void _onProfileUpdated(
    AccountProfileUpdated event,
    Emitter<AccountState> emit,
  ) {
    final next = state.data.copyWith(
      profile: AccountProfile(
        displayName: event.displayName.trim(),
        phone: event.phone.trim(),
        email: event.email.trim(),
      ),
    );
    _emitSaved(emit, next);
  }

  void _onPaymentMethodUpdated(
    AccountPaymentMethodUpdated event,
    Emitter<AccountState> emit,
  ) {
    _emitSaved(emit, state.data.copyWith(paymentMethod: event.paymentMethod));
  }

  void _onSavedPlaceUpserted(
    AccountSavedPlaceUpserted event,
    Emitter<AccountState> emit,
  ) {
    final existing = List<SavedPlace>.from(state.data.savedPlaces);
    final idx = existing.indexWhere((p) => p.id == event.place.id);
    if (idx >= 0) {
      existing[idx] = event.place;
    } else {
      existing.add(event.place);
    }
    _emitSaved(emit, state.data.copyWith(savedPlaces: existing));
  }

  void _onSavedPlaceRemoved(
    AccountSavedPlaceRemoved event,
    Emitter<AccountState> emit,
  ) {
    final filtered = state.data.savedPlaces
        .where((p) => p.isPreset || p.id != event.placeId)
        .toList();
    _emitSaved(emit, state.data.copyWith(savedPlaces: filtered));
  }

  void _onAppearanceUpdated(
    AccountAppearanceUpdated event,
    Emitter<AccountState> emit,
  ) {
    _emitSaved(emit, state.data.copyWith(appearance: event.appearance));
  }

  void _onLanguageUpdated(
    AccountLanguageUpdated event,
    Emitter<AccountState> emit,
  ) {
    _emitSaved(emit, state.data.copyWith(language: event.language));
  }

  void _onNotificationsToggled(
    AccountNotificationsToggled event,
    Emitter<AccountState> emit,
  ) {
    _emitSaved(emit, state.data.copyWith(notificationsEnabled: event.enabled));
  }

  void _onTrustedContactAdded(
    AccountTrustedContactAdded event,
    Emitter<AccountState> emit,
  ) {
    final nextList = List<TrustedContact>.from(state.data.trustedContacts)
      ..add(
        TrustedContact(
          id: 'tc-${DateTime.now().microsecondsSinceEpoch}',
          name: event.name.trim(),
          phone: event.phone.trim(),
        ),
      );
    _emitSaved(emit, state.data.copyWith(trustedContacts: nextList));
  }

  void _onTrustedContactRemoved(
    AccountTrustedContactRemoved event,
    Emitter<AccountState> emit,
  ) {
    final filtered = state.data.trustedContacts
        .where((c) => c.id != event.contactId)
        .toList();
    _emitSaved(emit, state.data.copyWith(trustedContacts: filtered));
  }

  void _onRoleUpdated(
    AccountRoleUpdated event,
    Emitter<AccountState> emit,
  ) {
    _emitSaved(emit, state.data.copyWith(role: event.role));
  }

  void _onDriverApplicationSubmitted(
    AccountDriverApplicationSubmitted event,
    Emitter<AccountState> emit,
  ) {
    _emitSaved(
      emit,
      state.data.copyWith(
        driverStatus: DriverApplicationStatus.pendingReview,
        driverProfile: event.profile,
      ),
    );
  }

  void _onDriverApplicationApproved(
    AccountDriverApplicationApproved event,
    Emitter<AccountState> emit,
  ) {
    _emitSaved(
      emit,
      state.data.copyWith(
        driverStatus: DriverApplicationStatus.approved,
        role: AppRole.driver,
      ),
    );
  }

  void _onAccountDeleted(AccountDeleted event, Emitter<AccountState> emit) {
    _repository.reset();
    emit(AccountState(data: _repository.load()));
  }
}
