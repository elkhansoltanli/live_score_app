import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'favorites_event.dart';
import 'favorites_state.dart';

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final SharedPreferences sharedPreferences;
  static const String _prefsKey = 'favorite_teams';

  FavoritesBloc(this.sharedPreferences) : super(FavoritesInitial()) {
    on<LoadFavorites>(_onLoadFavorites);
    on<ToggleFavorite>(_onToggleFavorite);
  }

  void _onLoadFavorites(LoadFavorites event, Emitter<FavoritesState> emit) {
    final favorites = sharedPreferences.getStringList(_prefsKey) ?? [];
    emit(FavoritesLoaded(favorites));
  }

  void _onToggleFavorite(ToggleFavorite event, Emitter<FavoritesState> emit) {
    final currentState = state;
    if (currentState is FavoritesLoaded) {
      final updatedFavorites = List<String>.from(currentState.favoriteTeamIds);
      final idStr = event.teamId.toString();
      
      if (updatedFavorites.contains(idStr)) {
        updatedFavorites.remove(idStr);
      } else {
        updatedFavorites.add(idStr);
      }
      
      sharedPreferences.setStringList(_prefsKey, updatedFavorites);
      emit(FavoritesLoaded(updatedFavorites));
    }
  }
}
