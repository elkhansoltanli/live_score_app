import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/entities.dart';
import '../blocs/leagues/leagues_bloc.dart';
import '../blocs/leagues/leagues_event.dart';
import '../blocs/leagues/leagues_state.dart';
import '../blocs/matches/matches_bloc.dart';
import '../blocs/matches/matches_event.dart';
import '../blocs/matches/matches_state.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../blocs/favorites/favorites_event.dart';
import '../blocs/favorites/favorites_state.dart';
import '../widgets/glass_card.dart';

class LeagueDetailPage extends StatefulWidget {
  final Competition competition;

  const LeagueDetailPage({super.key, required this.competition});

  @override
  State<LeagueDetailPage> createState() => _LeagueDetailPageState();
}

class _LeagueDetailPageState extends State<LeagueDetailPage> {
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => sl<LeaguesBloc>()..add(FetchLeagueStandings(widget.competition.code)),
        ),
        BlocProvider(
          create: (_) => sl<MatchesBloc>()..add(FetchCompetitionMatches(widget.competition.code)),
        ),
      ],
      child: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.competition.emblem != null) ...[
                  _buildCrest(widget.competition.emblem!),
                  const SizedBox(width: 8),
                ],
                Flexible(
                  child: Text(
                    widget.competition.name,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            bottom: const TabBar(
              indicatorColor: AppColors.secondary,
              labelColor: AppColors.secondary,
              unselectedLabelColor: AppColors.onSurfaceVariant,
              tabs: [
                Tab(text: 'Standings'),
                Tab(text: 'Fixtures'),
              ],
            ),
          ),
          body: TabBarView(
            children: [
              _buildStandingsTab(),
              _buildFixturesTab(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStandingsTab() {
    return BlocBuilder<LeaguesBloc, LeaguesState>(
      builder: (context, state) {
        if (state is LeaguesLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.secondary));
        } else if (state is LeaguesError) {
          return Center(child: Text(state.message));
        } else if (state is StandingsLoaded) {
          if (state.standings.isEmpty) {
            return const Center(child: Text('No standings available.'));
          }
          return _buildStandingsTable(state.standings);
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildStandingsTable(List<Standing> standings) {
    Standing? totalStanding;
    for (var s in standings) {
      if (s.type == 'TOTAL') {
        totalStanding = s;
        break;
      }
    }
    totalStanding ??= standings.first;

    final tableRows = totalStanding.table;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        GlassCard(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              // Header Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    const SizedBox(width: 24, child: Text('#', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant))),
                    const Expanded(child: Text('Team', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant))),
                    const SizedBox(width: 30, child: Text('PL', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant))),
                    const SizedBox(width: 30, child: Text('GD', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant))),
                    const SizedBox(width: 30, child: Text('PTS', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.onSurfaceVariant))),
                  ],
                ),
              ),
              const Divider(color: AppColors.dividerColor, height: 1),
              // Data Rows
              ...tableRows.map((row) => _buildStandingRow(row)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStandingRow(StandingTable standing) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          SizedBox(
            width: 24,
            child: Text(
              '${standing.position}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _buildCrest(standing.team.crest),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    standing.team.shortName ?? standing.team.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 30,
            child: Text('${standing.playedGames}', textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 30,
            child: Text('${standing.goalDifference}', textAlign: TextAlign.center),
          ),
          SizedBox(
            width: 30,
            child: Text(
              '${standing.points}',
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.secondary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCrest(String? url) {
    if (url == null) return _fallbackCrest();
    if (url.endsWith('.svg')) {
      return SizedBox(
        width: 20,
        height: 20,
        child: SvgPicture.network(
          url,
          placeholderBuilder: (context) => _fallbackCrest(),
        ),
      );
    } else {
      return Image.network(
        url,
        width: 20,
        height: 20,
        errorBuilder: (context, error, stackTrace) => _fallbackCrest(),
      );
    }
  }

  Widget _fallbackCrest() {
    return const CircleAvatar(
      radius: 10,
      backgroundColor: AppColors.glassBackground,
      child: Icon(Icons.sports_soccer, size: 12),
    );
  }

  Widget _buildFixturesTab() {
    return BlocBuilder<MatchesBloc, MatchesState>(
      builder: (context, state) {
        if (state is MatchesLoading) {
          return const Center(child: CircularProgressIndicator(color: AppColors.secondary));
        } else if (state is MatchesError) {
          return Center(child: Text(state.message));
        } else if (state is MatchesLoaded) {
          if (state.matches.isEmpty) {
            return const Center(child: Text('No fixtures available.'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.matches.length,
            itemBuilder: (context, index) {
              return _buildMatchCard(state.matches[index]);
            },
          );
        }
        return const SizedBox();
      },
    );
  }

  Widget _buildMatchCard(MatchEntity match) {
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
                _buildTeam(match.homeTeam),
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
                _buildTeam(match.awayTeam, reverse: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTeam(Team team, {bool reverse = false}) {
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
}
