import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modal/appconfigModal.dart';
import 'app_config_notifier.dart';

class AppConfigState extends Equatable {
  final bool isLoading;
  final bool loginLoading;
  final List<Amenity> amenities;

  const AppConfigState({
    this.isLoading = false,
    this.loginLoading = false,
    this.amenities = const [],
  });

  AppConfigState copyWith({
    bool? isLoading,
    bool? loginLoading,
    List<Amenity>? amenities,
  }) {
    return AppConfigState(
      isLoading: isLoading ?? this.isLoading,
      loginLoading: loginLoading ?? this.loginLoading,
      amenities: amenities ?? this.amenities,
    );
  }

  @override
  List<Object?> get props => [isLoading, loginLoading,amenities];
}

final appConfigProvider =
    StateNotifierProvider<AppConfigNotifier, AppConfigState>(
  (ref) => AppConfigNotifier(),
);
