import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_motion.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/ui/atmos_widgets.dart';
import '../../data/models/city.dart';
import '../../data/services/city_search_service.dart';
import '../../providers/city_provider.dart';
import '../../providers/city_search_provider.dart';
import '../../providers/saved_cities_provider.dart';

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
    final saved = ref.watch(savedCitiesProvider);
    final selected = ref.watch(selectedCityProvider);
    final hasQuery = _controller.text.trim().length >= 2;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
            child: Text('شهرها', style: theme.textTheme.headlineSmall),
          ),
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.screenHorizontal,
            ),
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
          const SizedBox(height: AppSpacing.lg),
          Expanded(
            child: hasQuery
                ? _SearchResults(
                    results: results,
                    saved: saved,
                    selected: selected,
                    onSelected: widget.onSelected,
                  )
                : _SavedCities(
                    saved: saved,
                    selected: selected,
                    onSelected: widget.onSelected,
                  ),
          ),
        ],
      ),
    );
  }
}

class _SavedCities extends ConsumerWidget {
  const _SavedCities({
    required this.saved,
    required this.selected,
    required this.onSelected,
  });

  final List<City> saved;
  final City selected;
  final ValueChanged<City> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenHorizontal,
        0,
        AppSpacing.screenHorizontal,
        180,
      ),
      itemCount: saved.length,
      itemBuilder: (context, index) {
        final city = saved[index];
        final isSelected = city == selected;
        return Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.md),
          child: AtmosPressable(
            onTap: () {
              ref.read(selectedCityProvider.notifier).select(city);
              onSelected(city);
            },
            child: _CityTile(
              city: city,
              selected: isSelected,
              canRemove: saved.length > 1,
              onRemove: () => _showRemove(context, ref, city),
            ),
          ),
        );
      },
    );
  }

  void _showRemove(BuildContext context, WidgetRef ref, City city) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'حذف ${city.name}؟',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'این شهر از فهرست شهرهای ذخیرهشده حذف میشود.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xl),
            Row(
              children: <Widget>[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('لغو'),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      ref.read(savedCitiesProvider.notifier).remove(city.id);
                    },
                    child: const Text('حذف'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CityTile extends StatelessWidget {
  const _CityTile({
    required this.city,
    required this.selected,
    required this.canRemove,
    required this.onRemove,
  });

  final City city;
  final bool selected;
  final bool canRemove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: selected ? AppColors.elevatedSurface : AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.outline,
          width: selected ? 1 : 0.7,
        ),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            selected ? Icons.check_circle_rounded : Icons.location_city_rounded,
            size: 20,
            color: selected ? AppColors.primary : AppColors.secondaryText,
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(city.name, style: theme.textTheme.titleMedium),
                if (city.subtitle.isNotEmpty)
                  Text(city.subtitle, style: theme.textTheme.labelMedium),
              ],
            ),
          ),
          if (canRemove)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, size: 18),
              tooltip: 'حذف',
              onPressed: onRemove,
            ),
        ],
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults({
    required this.results,
    required this.saved,
    required this.selected,
    required this.onSelected,
  });

  final AsyncValue<List<City>> results;
  final List<City> saved;
  final City selected;
  final ValueChanged<City> onSelected;

  @override
  Widget build(BuildContext context) {
    return results.when(
      loading: () => ListView.builder(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.screenHorizontal,
        ),
        itemCount: 5,
        itemBuilder: (context, index) => const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: SkeletonBlock(height: 64, radius: AppRadius.md),
        ),
      ),
      error: (error, _) => StateView(
        icon: Icons.cloud_off_rounded,
        title: 'جستجو ممکن نشد',
        message: error is CitySearchFailure
            ? error.message
            : 'دریافت نتایج با خطا روبهرو شد.',
      ),
      data: (cities) {
        if (cities.isEmpty) {
          return const StateView(
            icon: Icons.search_off_rounded,
            title: 'شهری یافت نشد',
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenHorizontal,
            0,
            AppSpacing.screenHorizontal,
            180,
          ),
          itemCount: cities.length,
          itemBuilder: (context, index) {
            final city = cities[index];
            final isSaved = saved.any((c) => c.id == city.id);
            return AnimatedContainer(
              duration: AppMotion.normal,
              curve: AppMotion.standard,
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: AtmosPressable(
                onTap: () => _selectCity(context, city),
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.outline, width: 0.7),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              city.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            if (city.subtitle.isNotEmpty)
                              Text(
                                city.subtitle,
                                style: Theme.of(context).textTheme.labelMedium,
                              ),
                          ],
                        ),
                      ),
                      AtmosChip(
                        label: isSaved ? 'ذخیرهشده' : 'افزودن',
                        icon: isSaved ? Icons.check_rounded : Icons.add_rounded,
                        color: isSaved ? AppColors.success : AppColors.primary,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _selectCity(BuildContext context, City city) {
    final container = ProviderScope.containerOf(context, listen: false);
    final isNew = !container
        .read(savedCitiesProvider.notifier)
        .contains(city.id);
    if (isNew) container.read(savedCitiesProvider.notifier).add(city);
    container.read(selectedCityProvider.notifier).select(city);
    onSelected(city);
  }
}
