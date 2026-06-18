import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/entities.dart';
import '../blocs/matches/matches_bloc.dart';
import '../blocs/matches/matches_event.dart';
import '../blocs/matches/matches_state.dart';
import '../blocs/favorites/favorites_bloc.dart';
import '../blocs/favorites/favorites_event.dart';
import '../blocs/favorites/favorites_state.dart';
import '../widgets/glass_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  DateTime _selectedDate = DateTime.now();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<MatchesBloc>()..add(FetchTodayMatches()),
      child: Builder(builder: (context) {
        return Scaffold(
          appBar: AppBar(
            title: Column(
              children: [
                const Text('PITCH SENSE', style: TextStyle(fontSize: 20)),
                Text(
                  _formatDateTitle(_selectedDate),
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.calendar_today),
                onPressed: () async {
                  final selectedDate = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 365)),
                    lastDate: DateTime.now().add(const Duration(days: 365)),
                    builder: (context, child) {
                      return Theme(
                        data: Theme.of(context).copyWith(
                          colorScheme: const ColorScheme.dark(
                            primary: AppColors.secondary,
                            onPrimary: AppColors.background,
                            surface: AppColors.surface,
                            onSurface: AppColors.onSurface,
                          ),
                        ),
                        child: child!,
                      );
                    },
                  );

                  if (selectedDate != null && context.mounted) {
                    setState(() {
                      _selectedDate = selectedDate;
                    });
                    
                    final now = DateTime.now();
                    if (selectedDate.year == now.year && 
                        selectedDate.month == now.month && 
                        selectedDate.day == now.day) {
                      context.read<MatchesBloc>().add(FetchTodayMatches());
                    } else {
                      final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
                      context.read<MatchesBloc>().add(FetchMatchesByDate(formattedDate, formattedDate));
                    }
                  }
                },
              ),
            ],
          ),
          body: BlocBuilder<MatchesBloc, MatchesState>(
            builder: (context, state) {
              if (state is MatchesLoading) {
                return const Center(
                    child: CircularProgressIndicator(color: AppColors.secondary));
              } else if (state is MatchesError) {
                return Center(child: Text(state.message));
              } else if (state is MatchesLoaded) {
                if (state.matches.isEmpty) {
                  return const Center(child: Text('No matches found for this date.'));
                }
                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.matches.length,
                  itemBuilder: (context, index) {
                    final match = state.matches[index];
                    return _buildMatchCard(match);
                  },
                );
              }
              return const SizedBox();
            },
          ),
        );
      }),
    );
  }

  String _formatDateTitle(DateTime date) {
    final now = DateTime.now();
    final difference = DateTime(date.year, date.month, date.day)
        .difference(DateTime(now.year, now.month, now.day))
        .inDays;
    
    if (difference == 0) return 'Today';
    if (difference == 1) return 'Tomorrow';
    if (difference == -1) return 'Yesterday';
    return DateFormat('MMM d, yyyy').format(date);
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
