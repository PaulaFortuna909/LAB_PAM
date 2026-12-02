import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/app_theme.dart';

import '../../domain/entities/doctor.dart';
import '../../domain/entities/home_feed.dart';
import '../cubits/home/home_cubit.dart';
import '../cubits/home/home_state.dart';
import '../widgets/common.dart';
import '../widgets/doctor_tile.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/home_sections.dart';
import '../widgets/state_views.dart';
import 'details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDoctor(BuildContext context, Doctor doctor) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailsScreen.forDoctor(doctor: doctor),
      ),
    );
  }

  void _openAppointment(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => DetailsScreen.forAppointment()));
  }

  void _clearAll(HomeCubit cubit) {
    _searchController.clear();
    cubit.clearFilters();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: BlocConsumer<HomeCubit, HomeState>(
          listenWhen: (_, s) => s.refreshError != null,
          listener: (context, s) => ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(content: Text(s.refreshError!))),
          builder: (context, state) {
            final cubit = context.read<HomeCubit>();
            switch (state.status) {
              case HomeStatus.loading:
                return const LoadingView(message: 'Loading from server...');
              case HomeStatus.error:
                return ErrorView(
                  message: state.errorMessage ?? 'Unknown error',
                  onRetry: cubit.load,
                );
              case HomeStatus.success:
              case HomeStatus.empty:
                return _content(context, state, cubit);
            }
          },
        ),
      ),
    );
  }

  Widget _content(BuildContext context, HomeState state, HomeCubit cubit) {
    final data = state.data!;
    // Pull-to-refresh: reîncarcă datele din API.
    return RefreshIndicator(
      color: AppColors.teal,
      onRefresh: cubit.refresh,
      child: _list(context, state, cubit, data),
    );
  }

  Widget _list(
    BuildContext context,
    HomeState state,
    HomeCubit cubit,
    HomeFeed data,
  ) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        HomeHeader(user: data.user, hasUnread: data.hasUnreadNotifications),
        const SizedBox(height: 22),
        SearchField(
          controller: _searchController,
          hint: data.searchHint,
          onChanged: cubit.search,
          onFilterTap: () => FilterSheet.show(context),
          filtersActive: state.specialty != null || state.favoritesOnly,
        ),
        const SizedBox(height: 22),
        AppointmentCard(
          appointment: data.appointment,
          onTap: () => _openAppointment(context),
        ),
        const SizedBox(height: 36),
        const SectionTitle('Health Services', trailing: 'See All'),
        const SizedBox(height: 14),
        HealthServicesRow(services: data.healthServices),
        const SizedBox(height: 22),
        SectionTitle(
          'Nearby Doctor',
          trailing: state.hasActiveFilters ? 'Clear filters' : null,
          onTrailing: () => _clearAll(cubit),
        ),
        const SizedBox(height: 14),
        if (state.status == HomeStatus.empty)
          EmptyView(onClear: () => _clearAll(cubit))
        else
          for (final doctor in state.visibleDoctors) ...[
            DoctorTile(
              doctor: doctor,
              isFavorite: state.isFavorite(doctor.id),
              onTap: () => _openDoctor(context, doctor),
              onFavoriteTap: () => cubit.toggleFavorite(doctor.id),
            ),
            const SizedBox(height: 18),
          ],
      ],
    );
  }
}
