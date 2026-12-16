import 'package:equatable/equatable.dart';
import '../../domain/entities/menu_item_entity.dart';
import '../../core/errors/failures.dart';

/// Sealed state hierarchy for the menu items feature.
sealed class MenuState extends Equatable {
  const MenuState();
}

/// Initial state before any restaurant is loaded.
final class MenuInitial extends MenuState {
  const MenuInitial();
  @override
  List<Object?> get props => [];
}

/// Menu items are being fetched.
final class MenuLoading extends MenuState {
  const MenuLoading();
  @override
  List<Object?> get props => [];
}

/// Menu items loaded and grouped by categoryId.
final class MenuLoaded extends MenuState {
  const MenuLoaded({
    required this.items,
    required this.groupedByCategory,
  });

  /// Flat list of all menu items (ordered by sortOrder).
  final List<MenuItemEntity> items;

  /// Items grouped by [MenuItemEntity.categoryId] for section display.
  final Map<String, List<MenuItemEntity>> groupedByCategory;

  bool get isEmpty => items.isEmpty;

  @override
  List<Object?> get props => [items, groupedByCategory];
}

/// Menu fetch operation failed.
final class MenuError extends MenuState {
  const MenuError({required this.failure});

  final Failure failure;
  String get message => failure.message;

  @override
  List<Object?> get props => [failure];
}

/// Device is offline.
final class MenuOffline extends MenuState {
  const MenuOffline();
  @override
  List<Object?> get props => [];
}
