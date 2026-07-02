import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/event_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/loading_widget.dart';
import '../../widgets/event_card.dart';
import '../../utils/constants.dart';

class EventListScreen extends StatefulWidget {
  const EventListScreen({super.key});

  @override
  State<EventListScreen> createState() => _EventListScreenState();
}

class _EventListScreenState extends State<EventListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedSort;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<EventProvider>(context, listen: false);
      provider.loadCategories();
      provider.loadEvents(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<EventProvider>(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const CustomAppBar(
        title: 'Semua Event',
        showBackButton: false,
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Cari event...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchController.clear();
                                _applyFilters(provider);
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    onSubmitted: (value) {
                      _applyFilters(provider);
                    },
                    onChanged: (value) {
                      if (value.isEmpty) {
                        _applyFilters(provider);
                      }
                      setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: () {
                    _showSortDialog(provider);
                  },
                  icon: const Icon(Icons.sort),
                  color: _selectedSort != null ? AppColors.primary : null,
                ),
              ],
            ),
          ),

          // Categories Filter
          if (provider.categories.isNotEmpty)
            Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: provider.categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = provider.categories[index];
                  final isSelected = provider.categoryId == category.id;
                  return FilterChip(
                    label: Text(category.name),
                    selected: isSelected,
                    onSelected: (selected) {
                      provider.applyFilters(
                        categoryId: selected ? category.id : null,
                      );
                    },
                    selectedColor: AppColors.primary.withOpacity(0.2),
                    backgroundColor: Colors.white,
                    checkmarkColor: AppColors.primary,
                    side: BorderSide(
                      color: isSelected ? AppColors.primary : Colors.grey[300]!,
                      width: isSelected ? 2 : 1,
                    ),
                  );
                },
              ),
            ),

          // Results
          Expanded(
            child: _buildContent(provider),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(EventProvider provider) {
    if (provider.isLoading && provider.events.isEmpty) {
      return const LoadingWidget(message: 'Memuat event...');
    }

    if (provider.events.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 64,
              color: AppColors.textLight,
            ),
            SizedBox(height: 16),
            Text(
              'Tidak ada event ditemukan',
              style: TextStyle(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 360,
        childAspectRatio: 0.9,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: provider.events.length + (provider.hasMore ? 1 : 0),
      itemBuilder: (context, index) {
        if (index == provider.events.length) {
          if (!provider.isLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              provider.loadEvents();
            });
          }
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: CircularProgressIndicator(),
            ),
          );
        }
        return EventCard(event: provider.events[index]);
      },
    );
  }

  void _applyFilters(EventProvider provider) {
    provider.applyFilters(
      search: _searchController.text.isNotEmpty ? _searchController.text : null,
      sort: _selectedSort,
    );
  }

  void _showSortDialog(EventProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Urutkan',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _buildSortOption(
                    context,
                    provider,
                    null,
                    'Default',
                    setState,
                  ),
                  _buildSortOption(
                    context,
                    provider,
                    'event_at_asc',
                    'Terdekat',
                    setState,
                  ),
                  _buildSortOption(
                    context,
                    provider,
                    'event_at_desc',
                    'Terjauh',
                    setState,
                  ),
                  _buildSortOption(
                    context,
                    provider,
                    'price_asc',
                    'Termurah',
                    setState,
                  ),
                  _buildSortOption(
                    context,
                    provider,
                    'price_desc',
                    'Termahal',
                    setState,
                  ),
                  const SizedBox(height: 16),
                  if (_selectedSort != null)
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedSort = null;
                        });
                        provider.applyFilters(sort: null);
                        Navigator.pop(context);
                      },
                      child: const Text('Reset'),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSortOption(
    BuildContext context,
    EventProvider provider,
    String? value,
    String label,
    StateSetter setState,
  ) {
    final isSelected = _selectedSort == value;
    return ListTile(
      leading: Radio<String>(
        value: value ?? '',
        groupValue: _selectedSort ?? '',
        onChanged: (newValue) {
          setState(() {
            _selectedSort = newValue?.isEmpty ?? true ? null : newValue;
          });
          provider.applyFilters(sort: _selectedSort);
          Navigator.pop(context);
        },
        activeColor: AppColors.primary,
      ),
      title: Text(
        label,
        style: TextStyle(
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        ),
      ),
      trailing: isSelected
          ? const Icon(Icons.check, color: AppColors.primary)
          : null,
      onTap: () {
        setState(() {
          _selectedSort = value?.isEmpty ?? true ? null : value;
        });
        provider.applyFilters(sort: _selectedSort);
        Navigator.pop(context);
      },
    );
  }
}