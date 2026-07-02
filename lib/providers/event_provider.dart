import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/event.dart';

class EventProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  List<Event> _events = [];
  List<Category> _categories = [];
  Event? _selectedEvent;
  
  bool _isLoading = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _totalPages = 0;
  
  String? _searchQuery;
  int? _categoryId;
  String? _city;
  String? _sortBy;

  List<Event> get events => _events;
  List<Category> get categories => _categories;
  Event? get selectedEvent => _selectedEvent;
  bool get isLoading => _isLoading;
  bool get hasMore => _hasMore;
  int? get categoryId => _categoryId;
  String? get searchQuery => _searchQuery;
  String? get city => _city;
  String? get sortBy => _sortBy;

  Future<void> loadCategories() async {
    try {
      final response = await _apiService.getCategories();
      _categories = response;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading categories: $e');
    }
  }

  Future<void> loadEvents({bool refresh = false}) async {
    if (_isLoading) return;
    if (!refresh && !_hasMore) return;

    _isLoading = true;
    if (refresh) {
      _currentPage = 1;
      _events = [];
      _hasMore = true;
    }
    notifyListeners();

    try {
      final response = await _apiService.getEvents(
        page: _currentPage,
        perPage: 10,
        search: _searchQuery,
        categoryId: _categoryId,
        city: _city,
        sort: _sortBy,
      );

      if (refresh) {
        _events = response.events;
      } else {
        _events.addAll(response.events);
      }

      _totalPages = response.meta.totalPages;
      _hasMore = _currentPage < _totalPages;
      _currentPage++;
      
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      throw Exception('Failed to load events: $e');
    }
  }

  Future<Event> loadEventDetail(int eventId) async {
    try {
      final event = await _apiService.getEventDetail(eventId);
      _selectedEvent = event;
      notifyListeners();
      return event;
    } catch (e) {
      throw Exception('Failed to load event detail: $e');
    }
  }

  void applyFilters({
    String? search,
    int? categoryId,
    String? city,
    String? sort,
  }) {
    _searchQuery = search;
    _categoryId = categoryId;
    _city = city;
    _sortBy = sort;
    loadEvents(refresh: true);
  }

  void clearFilters() {
    _searchQuery = null;
    _categoryId = null;
    _city = null;
    _sortBy = null;
    loadEvents(refresh: true);
  }
}