import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/persian_formatters.dart';
import '../../data/repositories/weather_repository.dart';
import '../../data/services/weather_api_service.dart';
import '../../providers/weather_provider.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/daily_forecast_section.dart';
import '../widgets/hourly_forecast_section.dart';
import '../widgets/weather_details_grid.dart';

class WeatherPage extends ConsumerStatefulWidget {
  const WeatherPage({super.key});

  @override
  ConsumerState<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends ConsumerState<WeatherPage> {
  Future<void> _refresh() => ref.read(weatherProvider.notifier).refresh();

  void _retry() => ref.invalidate(weatherProvider);

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(weatherProvider);
    final availableHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.primary,
          backgroundColor: AppColors.surface,
          onRefresh: _refresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: <Widget>[
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: async.when(
                  loading: () => SizedBox(
                    height: availableHeight * 0.6,
                    child: const _LoadingView(),
                  ),
                  error: (error, _) => SizedBox(
                    height: availableHeight * 0.6,
                    child: _ErrorView(
                      message: error is WeatherFailure
                          ? error.message
                          : 'دریافت اطلاعات هوا ممکن نشد.',
                      onRetry: _retry,
                    ),
                  ),
                  data: (snapshot) =>
                      _WeatherContent(snapshot: snapshot, onRefresh: _refresh),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WeatherContent extends StatelessWidget {
  const _WeatherContent({required this.snapshot, required this.onRefresh});

  final WeatherSnapshot snapshot;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data = snapshot.data;
    final nowTehran = DateTime.now().toUtc().add(
          Duration(seconds: data.utcOffsetSeconds),
        );
    final dateText = JalaliDate.fromGregorian(nowTehran).format();
    final update = _updateParts(snapshot);
    final today = data.daily.isEmpty ? null : data.daily.first;
    final hours = data.upcomingHours();

    final banner = snapshot.refreshError ??
        'اتصال به اینترنت برقرار نیست؛ آخرین دادههای ذخیرهشده نمایش داده میشود.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    AppConstants.cityName,
                    style: theme.textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(dateText, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            IconButton(
              onPressed: snapshot.isRefreshing ? null : onRefresh,
              tooltip: 'بهروزرسانی',
              icon: const Icon(Icons.refresh_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.elevatedSurface,
                foregroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
        if (snapshot.isCached || snapshot.refreshError != null) ...<Widget>[
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.outline, width: 0.7),
            ),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.cloud_off_rounded,
                  size: 18,
                  color: AppColors.error,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(banner, style: theme.textTheme.labelMedium),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        CurrentWeatherCard(current: data.current, today: today),
        const SizedBox(height: 12),
        WeatherDetailsGrid(current: data.current, today: today),
        const SizedBox(height: 24),
        HourlyForecastSection(hours: hours),
        if (hours.isNotEmpty) const SizedBox(height: 24),
        DailyForecastSection(days: data.daily),
        if (data.daily.isNotEmpty) const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(Icons.schedule_rounded,
                size: 14, color: AppColors.secondaryText),
            const SizedBox(width: 6),
            Text('آخرین بهروزرسانی: ', style: theme.textTheme.labelMedium),
            if (update.$1.isNotEmpty)
              Text(update.$1, style: theme.textTheme.labelMedium),
            Text(
              update.$2,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.labelMedium,
            ),
          ],
        ),
      ],
    );
  }

  static (String, String) _updateParts(WeatherSnapshot snapshot) {
    final local = snapshot.fetchedAt.toUtc().add(
          Duration(seconds: snapshot.data.utcOffsetSeconds),
        );
    final now = DateTime.now().toUtc().add(
          Duration(seconds: snapshot.data.utcOffsetSeconds),
        );
    final sameDay = local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    final prefix = sameDay
        ? ''
        : '${JalaliDate.fromGregorian(local).format()}، ';
    return (prefix, PersianDigits.clock(local));
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const CircularProgressIndicator(strokeWidth: 3),
          const SizedBox(height: 18),
          Text(
            'در حال دریافت اطلاعات هوا…',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.cloud_off_rounded,
              size: 48, color: AppColors.secondaryText),
          const SizedBox(height: 16),
          Text('دریافت اطلاعات هوا ممکن نشد', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: 180,
            child: FilledButton(onPressed: onRetry, child: const Text('تلاش دوباره')),
          ),
        ],
      ),
    );
  }
}
