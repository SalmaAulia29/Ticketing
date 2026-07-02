import 'package:flutter/material.dart';

class TicketEventSummary {
  final int id;
  final String title;
  final String venueName;
  final String city;
  final DateTime eventAt;

  TicketEventSummary({
    required this.id,
    required this.title,
    required this.venueName,
    required this.city,
    required this.eventAt,
  });

  factory TicketEventSummary.fromJson(Map<String, dynamic> json) {
    return TicketEventSummary(
      id: json['id'] ?? 0,
      title: json['title'] ?? '',
      venueName: json['venue_name'] ?? '',
      city: json['city'] ?? '',
      eventAt: DateTime.parse(json['event_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class Ticket {
  final int id;
  final String ticketCode;
  final String status;
  final TicketEventSummary event;
  final String? qrCodeValue;
  final String? holderName;
  final String? holderEmail;
  final String? ticketTypeName;
  final double? ticketTypePrice;

  Ticket({
    required this.id,
    required this.ticketCode,
    required this.status,
    required this.event,
    this.qrCodeValue,
    this.holderName,
    this.holderEmail,
    this.ticketTypeName,
    this.ticketTypePrice,
  });

  factory Ticket.fromJson(Map<String, dynamic> json, {bool isDetail = false}) {
    return Ticket(
      id: json['id'] ?? 0,
      ticketCode: json['ticket_code'] ?? '',
      status: json['status'] ?? 'active',
      event: TicketEventSummary.fromJson(json['event'] ?? {}),
      qrCodeValue: json['qr_code_value'],
      holderName: json['holder'] != null ? json['holder']['name'] : null,
      holderEmail: json['holder'] != null ? json['holder']['email'] : null,
      ticketTypeName: json['ticket_type'] != null ? json['ticket_type']['name'] : null,
      ticketTypePrice: json['ticket_type'] != null 
          ? (json['ticket_type']['price'] ?? 0).toDouble() 
          : null,
    );
  }

  String get statusDisplay {
    switch (status) {
      case 'active':
        return 'Aktif';
      case 'used':
        return 'Digunakan';
      case 'cancelled':
        return 'Dibatalkan';
      default:
        return status;
    }
  }

  Color get statusColor {
    switch (status) {
      case 'active':
        return Colors.green;
      case 'used':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}