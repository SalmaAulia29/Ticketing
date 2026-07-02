import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/event_provider.dart';
import '../../screens/tickets/ticket_list_screen.dart';
import '../../widgets/event_card.dart';
import '../../widgets/loading_widget.dart';
import '../../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  final int initialIndex;

  const HomeScreen({super.key, this.initialIndex = 0});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    final eventProvider = Provider.of<EventProvider>(context, listen: false);
    await eventProvider.loadCategories();
    await eventProvider.loadEvents(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final eventProvider = Provider.of<EventProvider>(context);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomeContent(eventProvider),
          _buildEventsContent(eventProvider),
          _buildTicketsContent(),
          _buildProfileContent(authProvider),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search_outlined),
            activeIcon: Icon(Icons.search),
            label: 'Event',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.confirmation_number_outlined),
            activeIcon: Icon(Icons.confirmation_number),
            label: 'Tiket',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outlined),
            activeIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }

  Widget _buildHomeContent(EventProvider eventProvider) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          expandedHeight: 120,
          floating: true,
          flexibleSpace: FlexibleSpaceBar(
            title: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Halo, ${eventProvider.events.isNotEmpty ? "Pengguna" : "Pengguna"}',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  'Temukan Event Menarik',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            titlePadding: const EdgeInsets.symmetric(horizontal: 24),
          ),
          backgroundColor: Colors.transparent,
        ),
        if (eventProvider.isLoading && eventProvider.events.isEmpty)
          const SliverFillRemaining(
            child: LoadingWidget(message: 'Memuat event...'),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= eventProvider.events.length) {
                    if (eventProvider.hasMore && !eventProvider.isLoading) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        eventProvider.loadEvents();
                      });
                    }
                    return const SizedBox.shrink();
                  }
                  return EventCard(event: eventProvider.events[index]);
                },
                childCount: eventProvider.events.length +
                    (eventProvider.isLoading && eventProvider.events.isNotEmpty
                        ? 1
                        : 0),
              ),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 360,
                childAspectRatio: 0.9,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildEventsContent(EventProvider eventProvider) {
    return CustomScrollView(
      slivers: [
        const SliverAppBar(
          title: Text('Cari Event'),
          floating: true,
          centerTitle: true,
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Cari event...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.filter_list),
                      onPressed: () =>
                          _showFilterDialog(context, eventProvider),
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onSubmitted: (value) {
                    eventProvider.applyFilters(
                        search: value.isNotEmpty ? value : null);
                  },
                ),
                const SizedBox(height: 16),
                if (eventProvider.categories.isNotEmpty)
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: eventProvider.categories.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final category = eventProvider.categories[index];
                        return FilterChip(
                          label: Text(category.name),
                          selected: eventProvider.categoryId == category.id,
                          onSelected: (selected) {
                            eventProvider.applyFilters(
                              categoryId: selected ? category.id : null,
                            );
                          },
                          selectedColor: AppColors.primary.withOpacity(0.2),
                          backgroundColor: Colors.white,
                          checkmarkColor: AppColors.primary,
                        );
                      },
                    ),
                  ),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
        if (eventProvider.isLoading && eventProvider.events.isEmpty)
          const SliverFillRemaining(
            child: LoadingWidget(message: 'Memuat event...'),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.all(16),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  if (index >= eventProvider.events.length) {
                    if (eventProvider.hasMore && !eventProvider.isLoading) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        eventProvider.loadEvents();
                      });
                    }
                    return const SizedBox.shrink();
                  }
                  return EventCard(event: eventProvider.events[index]);
                },
                childCount: eventProvider.events.length +
                    (eventProvider.isLoading && eventProvider.events.isNotEmpty
                        ? 1
                        : 0),
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.72,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTicketsContent() {
    return TicketListScreen(
      key: ValueKey('tickets-${_currentIndex == 2 ? 'active' : 'inactive'}'),
      showAppBar: false,
    );
  }

  Widget _buildProfileContent(AuthProvider authProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 50,
            backgroundColor: AppColors.primary.withOpacity(0.1),
            child: Text(
              authProvider.userName.isNotEmpty
                  ? authProvider.userName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            authProvider.userName,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            authProvider.user?.email ?? '',
            style: GoogleFonts.inter(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () {
              showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Konfirmasi Logout'),
                  content: const Text('Apakah Anda yakin ingin keluar?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Batal'),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        Navigator.pop(context);
                        await authProvider.logout();
                        if (mounted) {
                          Navigator.pushReplacementNamed(context, '/login');
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('Keluar'),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              minimumSize: const Size(200, 48),
            ),
            child: const Text('Keluar', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  void _showFilterDialog(BuildContext context, EventProvider eventProvider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Filter Event',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Urutkan',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Default')),
                  DropdownMenuItem(
                      value: 'event_at_asc', child: Text('Terdekat')),
                  DropdownMenuItem(
                      value: 'event_at_desc', child: Text('Terjauh')),
                  DropdownMenuItem(value: 'price_asc', child: Text('Termurah')),
                  DropdownMenuItem(
                      value: 'price_desc', child: Text('Termahal')),
                ],
                onChanged: (value) {
                  Navigator.pop(context);
                  eventProvider.applyFilters(sort: value);
                },
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  eventProvider.clearFilters();
                },
                child: const Text('Reset Filter'),
              ),
            ],
          ),
        );
      },
    );
  }
}
