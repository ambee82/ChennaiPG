import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../modal/appconfigModal.dart';
import 'app_config_notifier.dart';

class AppConfigState extends Equatable {
  final bool isLoading;
  final List<Amenity> amenities;

  const AppConfigState({
    this.isLoading = false,
    this.amenities = const [],
  });

  AppConfigState copyWith({
    bool? isLoading,
    List<Amenity>? amenities,
  }) {
    return AppConfigState(
      isLoading: isLoading ?? this.isLoading,
      amenities: amenities ?? this.amenities,
    );
  }

  @override
  List<Object?> get props => [isLoading, amenities];
}

final appConfigProvider =
    StateNotifierProvider<AppConfigNotifier, AppConfigState>(
  (ref) => AppConfigNotifier(),
);
