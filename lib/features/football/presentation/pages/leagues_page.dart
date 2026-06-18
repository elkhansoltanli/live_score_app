import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../injection_container.dart';
import '../blocs/leagues/leagues_bloc.dart';
import '../blocs/leagues/leagues_event.dart';
import '../blocs/leagues/leagues_state.dart';
import '../pages/league_detail_page.dart';
import '../widgets/glass_card.dart';

class LeaguesPage extends StatelessWidget {
  const LeaguesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<LeaguesBloc>()..add(FetchCompetitions()),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('COMPETITIONS'),
        ),
        body: BlocBuilder<LeaguesBloc, LeaguesState>(
          builder: (context, state) {
            if (state is LeaguesLoading) {
              return const Center(
                  child: CircularProgressIndicator(color: AppColors.secondary));
            } else if (state is LeaguesError) {
              return Center(child: Text(state.message));
            } else if (state is CompetitionsLoaded) {
              if (state.competitions.isEmpty) {
                return const Center(child: Text('No competitions found.'));
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.competitions.length,
                itemBuilder: (context, index) {
                  final comp = state.competitions[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LeagueDetailPage(competition: comp),
                          ),
                        );
                      },
                      child: GlassCard(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            if (comp.emblem != null)
                              if (comp.emblem!.endsWith('.svg'))
                                SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: SvgPicture.network(
                                    comp.emblem!,
                                    placeholderBuilder: (_) => const Icon(
                                        Icons.emoji_events,
                                        size: 48,
                                        color: AppColors.secondary),
                                  ),
                                )
                              else
                                Image.network(
                                  comp.emblem!,
                                  width: 48,
                                  height: 48,
                                  errorBuilder: (context, error, stackTrace) => const Icon(
                                      Icons.emoji_events,
                                      size: 48,
                                      color: AppColors.secondary),
                                )
                            else
                              const Icon(Icons.emoji_events,
                                  size: 48, color: AppColors.secondary),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    comp.name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    comp.code,
                                    style: const TextStyle(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Icon(Icons.arrow_forward_ios,
                                color: AppColors.secondary, size: 16),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            }
            return const SizedBox();
          },
        ),
      ),
    );
  }
}
