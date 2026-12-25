import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show ThemeMode;

import '../../domain/entities/account_settings.dart';

class AccountState extends Equatable {
  const AccountState({required this.data});

  final AccountData data;

  ThemeMode get themeMode => data.appearance.themeMode;

  @override
  List<Object?> get props => [data];
}
