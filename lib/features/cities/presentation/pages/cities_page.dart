import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/ui/glass_card.dart';
import '../../data/models/city.dart';
import '../../data/services/city_search_service.dart';
import '../../providers/city_provider.dart';
import '../../providers/city_search_provider.dart';

class CitiesPage extends ConsumerStatefulWidget {
  const CitiesPage({super.key, required this.onSelected});

  final ValueChanged<City> onSelected;

  @override
  ConsumerState<CitiesPage> createState() => _CitiesPageState();
}

class _CitiesPageState extends ConsumerState<CitiesPage> {
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      ref.read(citySearchProvider.notifier).search(_controller.text);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.removeListener(_onTextChanged);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final results = ref.watch(citySearchProvider);
    final selected = ref.watch(selectedCityProvider);
    final hasQuery = _controller.text.trim().length >= 2;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Text('شهرها', style: theme.textTheme.headlineSmall),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'نام شهر را جستجو کنید…',
                prefixIcon: const Icon(Icons.search_rounded, size: 20),
                suffixIcon: _controller.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded, size: 18),
                        tooltip: 'پاک کردن',
                        onPressed: () {
                          _controller.clear();
                          ref.read(citySearchProvider.notifier).clear();
                        },
                      ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: results.when(
              loading: () => const _SkeletonList(),
              error: (error, _) => _SearchError(
                message: error is CitySearchFailure
                    ? error.message
                    : 'جستجوی شهر با خطا روبهرو شد.',
                onRetry: () => ref
                    .read(citySearchProvider.notifier)
                    .search(_controller.text),
              ),
              data: (cities) {
                if (!hasQuery) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Text(
                        'برای جستجو حداقل دو حرف وارد کنید.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  );
                }
                if (cities.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        const Icon(
                          Icons.search_off_rounded,
                          size: 42,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'شهری یافت نشد',
                          style: theme.textTheme.titleLarge,
                        ),
                      ],
                    ),
                  );
                }
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 110),
                  itemCount: cities.length,
                  itemBuilder: (context, index) {
                    final city = cities[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: GlassCard(
                        onTap: () => _select(city),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    city.name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  if (city.subtitle.isNotEmpty)
                                    Text(
                                      city.subtitle,
                                      style: theme.textTheme.labelMedium,
                                    ),
                                ],
                              ),
                            ),
                            if (city == selected)
                              const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                                size: 20,
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _select(City city) async {
    await ref.read(selectedCityProvider.notifier).select(city);
    if (!mounted) return;
    widget.onSelected(city);
  }
}

class _SkeletonList extends StatelessWidget {
  const _SkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: 5,
      itemBuilder: (context, index) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: GlassCard(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 120,
                height: 12,
                decoration: BoxDecoration(
                  color: AppColors.elevatedSurface,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: 80,
                height: 9,
                decoration: BoxDecoration(
                  color: AppColors.elevatedSurface,
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchError extends StatelessWidget {
  const _SearchError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.cloud_off_rounded,
              size: 42,
              color: AppColors.secondaryText,
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: 160,
              child: FilledButton(
                onPressed: onRetry,
                child: const Text('تلاش دوباره'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
