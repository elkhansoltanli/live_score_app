import 'package:equatable/equatable.dart';

abstract class FavoritesState extends Equatable {
  const FavoritesState();

  @override
  List<Object?> get props => [];
}

class FavoritesInitial extends FavoritesState {}

class FavoritesLoaded extends FavoritesState {
  final List<String> favoriteTeamIds;

  const FavoritesLoaded(this.favoriteTeamIds);

  @override
  List<Object?> get props => [favoriteTeamIds];
}
