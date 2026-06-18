import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/entities.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../blocs/favorites/favorites_event.dart';
import '../blocs/favorites/favorites_state.dart';
import '../blocs/matches/matches_bloc.dart';
import '../blocs/matches/matches_event.dart';
import '../blocs/matches/matches_state.dart';
import '../widgets/glass_card.dart';

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MatchesBloc>()..add(FetchTodayMatches()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('FAVORITES'),
        ),
        body: BlocBuilder<FavoritesBloc, FavoritesState>(
          builder: (context, favState) {
            if (favState is FavoritesLoaded) {
              final favoriteTeamIds = favState.favoriteTeamIds;

              if (favoriteTeamIds.isEmpty) {
                return _buildEmptyState();
              }

              return BlocBuilder<MatchesBloc, MatchesState>(
                builder: (context, matchState) {
                  if (matchState is MatchesLoading) {
                    return const Center(
                        child: CircularProgressIndicator(color: AppColors.secondary));
                  } else if (matchState is MatchesError) {
                    return Center(child: Text(matchState.message));
                  } else if (matchState is MatchesLoaded) {
                    final favoriteMatches = matchState.matches.where((m) {
                      return favoriteTeamIds.contains(m.homeTeam.id.toString()) ||
                             favoriteTeamIds.contains(m.awayTeam.id.toString());
                    }).toList();

                    if (favoriteMatches.isEmpty) {
                      return const Center(
                        child: Text(
                          'No matches today for your favorite teams.',
                          style: TextStyle(color: AppColors.onSurfaceVariant),
                        ),
                      );
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: favoriteMatches.length,
                      itemBuilder: (context, index) {
                        return _buildMatchCard(favoriteMatches[index], favoriteTeamIds);
                      },
                    );
                  }
                  return const SizedBox();
                },
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.star_border, size: 64, color: AppColors.onSurfaceVariant),
          SizedBox(height: 16),
          Text(
            'No favorites selected',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Tap the star icon next to a team\non the Home page to add them here.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  Widget _buildMatchCard(MatchEntity match, List<String> favoriteTeamIds) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  match.competition.name,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.onSurfaceVariant,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (match.isLive)
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${match.minute ?? 0}\'',
                        style: const TextStyle(
                          color: AppColors.secondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  )
                else
                  Text(
                    match.status,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTeam(match.homeTeam, favoriteTeamIds),
                Column(
                  children: [
                    Text(
                      '${match.score.fullTime?.home ?? '-'} : ${match.score.fullTime?.away ?? '-'}',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                _buildTeam(match.awayTeam, favoriteTeamIds, reverse: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeam(Team team, List<String> favoriteTeamIds, {bool reverse = false}) {
    return Expanded(
      child: Row(
        mainAxisAlignment:
            reverse ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!reverse) ...[
            _buildCrest(team.crest),
            const SizedBox(width: 4),
            BlocBuilder<FavoritesBloc, FavoritesState>(
              builder: (context, favState) {
                final isFav = favState is FavoritesLoaded && favState.favoriteTeamIds.contains(team.id.toString());
                return GestureDetector(
                  onTap: () => context.read<FavoritesBloc>().add(ToggleFavorite(team.id)),
                  child: Icon(
                    isFav ? Icons.star : Icons.star_border,
                    color: isFav ? AppColors.secondary : AppColors.onSurfaceVariant,
                    size: 18,
                  ),
                );
              },
            ),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              team.shortName ?? team.name,
              style: const TextStyle(fontWeight: FontWeight.w600),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (reverse) ...[
            const SizedBox(width: 4),
            BlocBuilder<FavoritesBloc, FavoritesState>(
              builder: (context, favState) {
                final isFav = favState is FavoritesLoaded && favState.favoriteTeamIds.contains(team.id.toString());
                return GestureDetector(
                  onTap: () => context.read<FavoritesBloc>().add(ToggleFavorite(team.id)),
                  child: Icon(
                    isFav ? Icons.star : Icons.star_border,
                    color: isFav ? AppColors.secondary : AppColors.onSurfaceVariant,
                    size: 18,
                  ),
                );
              },
            ),
            const SizedBox(width: 4),
            _buildCrest(team.crest),
          ],
        ],
      ),
    );
  }

  Widget _buildCrest(String? url) {
    if (url == null) return _fallbackCrest();
    if (url.endsWith('.svg')) {
      return SizedBox(
        width: 24,
        height: 24,
        child: SvgPicture.network(
          url,
          placeholderBuilder: (context) => _fallbackCrest(),
        ),
      );
    } else {
      return Image.network(
        url,
        width: 24,
        height: 24,
        errorBuilder: (context, error, stackTrace) => _fallbackCrest(),
      );
    }
  }

  Widget _fallbackCrest() {
    return const CircleAvatar(
      radius: 12,
      backgroundColor: AppColors.glassBackground,
      child: Icon(Icons.sports_soccer, size: 16),
    );
  }
}
