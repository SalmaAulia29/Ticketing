class Category {
  final int id;
  final String name;
  final String slug;

  Category({
    required this.id,
    required this.name,
    required this.slug,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      slug: json['slug'] ?? '',
    );
  }
}

class Venue {
  final int id;
  final String name;
  final String? address;
  final String city;

  Venue({
    required this.id,
    required this.name,
    this.address,
    required this.city,
  });

  factory Venue.fromJson(Map<String, dynamic> json) {
    return Venue(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      address: json['address'],
      city: json['city'] ?? '',
    );
  }
}

class TicketType {
  final int id;
  final String name;
  final double price;
  final int quota;
  final int soldQuantity;
  final int remainingQuantity;

  TicketType({
    required this.id,
    required this.name,
    required this.price,
    required this.quota,
    required this.soldQuantity,
    required this.remainingQuantity,
  });

  factory TicketType.fromJson(Map<String, dynamic> json) {
    return TicketType(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      quota: json['quota'] ?? 0,
      soldQuantity: json['sold_quantity'] ?? 0,
      remainingQuantity: json['remaining_quantity'] ?? 0,
    );
  }

  bool get isAvailable => remainingQuantity > 0;
}

class Event {
  final int id;
  final String title;
  final String slug;
  final String? description;
  final String? posterUrl;
  final Category category;
  final Venue venue;
  final DateTime eventAt;
  final DateTime? salesStartAt;
  final DateTime? salesEndAt;
  final String status;
  final double? minPrice;
  final bool isAvailable;
  final List<TicketType>? ticketTypes;

  Event({
    required this.id,
    required this.title,
    required this.slug,
    this.description,
    this.posterUrl,
    required this.category,
    required this.venue,
    required this.eventAt,
    this.salesStartAt,
    this.salesEndAt,
    required this.status,
    this.minPrice,
    required this.isAvailable,
    this.ticketTypes,
  });

  factory Event.fromJson(Map<String, dynamic> json, {bool isDetail = false}) {
    return Event(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'],
      posterUrl: json['poster_url'],
      category: Category.fromJson(json['category'] ?? {}),
      venue: Venue.fromJson(json['venue'] ?? {}),
      eventAt: DateTime.parse(json['event_at'] ?? DateTime.now().toIso8601String()),
      salesStartAt: json['sales_start_at'] != null 
          ? DateTime.parse(json['sales_start_at']) 
          : null,
      salesEndAt: json['sales_end_at'] != null 
          ? DateTime.parse(json['sales_end_at']) 
          : null,
      status: json['status'] ?? 'draft',
      minPrice: json['min_price']?.toDouble(),
      isAvailable: json['is_available'] ?? false,
      ticketTypes: isDetail && json['ticket_types'] != null
          ? (json['ticket_types'] as List)
              .map((e) => TicketType.fromJson(e))
              .toList()
          : null,
    );
  }
}

class PaginationMeta {
  final int page;
  final int perPage;
  final int total;
  final int totalPages;

  PaginationMeta({
    required this.page,
    required this.perPage,
    required this.total,
    required this.totalPages,
  });

  factory PaginationMeta.fromJson(Map<String, dynamic> json) {
    return PaginationMeta(
      page: json['page'] ?? 1,
      perPage: json['per_page'] ?? 10,
      total: json['total'] ?? 0,
      totalPages: json['total_pages'] ?? 0,
    );
  }
}