import 'package:intl/intl.dart';
import 'package:flutter/material.dart';

class OrderItem {
  final int id;
  final int ticketTypeId;
  final String ticketTypeName;
  final String eventTitle;
  final int quantity;
  final double pricePerTicket;
  final double subtotal;

  OrderItem({
    required this.id,
    required this.ticketTypeId,
    required this.ticketTypeName,
    required this.eventTitle,
    required this.quantity,
    required this.pricePerTicket,
    required this.subtotal,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['id'] ?? 0,
      ticketTypeId: json['ticket_type_id'] ?? 0,
      ticketTypeName: json['ticket_type_name'] ?? '',
      eventTitle: json['event_title'] ?? '',
      quantity: json['quantity'] ?? 0,
      pricePerTicket: (json['price_per_ticket'] ?? 0).toDouble(),
      subtotal: (json['subtotal'] ?? 0).toDouble(),
    );
  }
}

class Order {
  final int id;
  final String orderCode;
  final String status;
  final double totalAmount;
  final DateTime expiredAt;
  final DateTime? paidAt;
  final DateTime? cancelledAt;
  final DateTime createdAt;
  final List<OrderItem> items;

  Order({
    required this.id,
    required this.orderCode,
    required this.status,
    required this.totalAmount,
    required this.expiredAt,
    this.paidAt,
    this.cancelledAt,
    required this.createdAt,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? 0,
      orderCode: json['order_code'] ?? '',
      status: json['status'] ?? 'pending',
      totalAmount: (json['total_amount'] ?? 0).toDouble(),
      expiredAt: DateTime.parse(json['expired_at'] ?? DateTime.now().toIso8601String()),
      paidAt: json['paid_at'] != null 
          ? DateTime.parse(json['paid_at']) 
          : null,
      cancelledAt: json['cancelled_at'] != null 
          ? DateTime.parse(json['cancelled_at']) 
          : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
      items: json['items'] != null
          ? (json['items'] as List).map((e) => OrderItem.fromJson(e)).toList()
          : [],
    );
  }

  String get statusDisplay {
    switch (status) {
      case 'pending':
        return 'Menunggu Pembayaran';
      case 'paid':
        return 'Dibayar';
      case 'cancelled':
        return 'Dibatalkan';
      case 'expired':
        return 'Kadaluarsa';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'paid':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      case 'expired':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String get formattedTotal => NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  ).format(totalAmount);
}