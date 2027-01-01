import 'dart:convert';

class BoqItem {
  final String id;
  final String category;
  final String title;
  final String details;
  final double quantity;
  final String unit;
  final double unitPrice;

  BoqItem({
    required this.id,
    required this.category,
    required this.title,
    required this.details,
    required this.quantity,
    required this.unit,
    required this.unitPrice,
  });

  double get totalPrice => quantity * unitPrice;

  Map<String, dynamic> toMap() => {
        'id': id,
        'category': category,
        'title': title,
        'details': details,
        'quantity': quantity,
        'unit': unit,
        'unitPrice': unitPrice,
      };

  factory BoqItem.fromMap(Map<String, dynamic> map) => BoqItem(
        id: map['id'] ?? '',
        category: map['category'] ?? 'عام',
        title: map['title'] ?? '',
        details: map['details'] ?? '',
        quantity: (map['quantity'] ?? 0).toDouble(),
        unit: map['unit'] ?? 'م3',
        unitPrice: (map['unitPrice'] ?? 0).toDouble(),
      );
}

class DiaryEntry {
  final String id;
  final String date;
  final String note;
  final double expense;

  DiaryEntry({
    required this.id,
    required this.date,
    required this.note,
    this.expense = 0,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'date': date,
        'note': note,
        'expense': expense,
      };

  factory DiaryEntry.fromMap(Map<String, dynamic> map) => DiaryEntry(
        id: map['id'] ?? '',
        date: map['date'] ?? '',
        note: map['note'] ?? '',
        expense: (map['expense'] ?? 0).toDouble(),
      );
}

class ProjectModel {
  final String id;
  final String name;
  final String clientName;
  final String location;
  final double area;
  final String currency; // 'IQD' or 'USD'
  final double exchangeRate; // IQD per 1 USD
  final double contingencyPercent;
  final String createdAt;
  final List<BoqItem> items;
  final List<DiaryEntry> diary;

  ProjectModel({
    required this.id,
    required this.name,
    required this.clientName,
    required this.location,
    required this.area,
    this.currency = 'IQD',
    this.exchangeRate = 1500,
    this.contingencyPercent = 10,
    required this.createdAt,
    List<BoqItem>? items,
    List<DiaryEntry>? diary,
  })  : items = items ?? [],
        diary = diary ?? [];

  double get subtotal => items.fold(0.0, (sum, item) => sum + item.totalPrice);
  double get contingencyAmount => subtotal * (contingencyPercent / 100.0);
  double get grandTotal => subtotal + contingencyAmount;
  double get totalDiaryExpenses => diary.fold(0.0, (sum, e) => sum + e.expense);

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'clientName': clientName,
        'location': location,
        'area': area,
        'currency': currency,
        'exchangeRate': exchangeRate,
        'contingencyPercent': contingencyPercent,
        'createdAt': createdAt,
        'items': items.map((e) => e.toMap()).toList(),
        'diary': diary.map((e) => e.toMap()).toList(),
      };

  factory ProjectModel.fromMap(Map<String, dynamic> map) => ProjectModel(
        id: map['id'] ?? '',
        name: map['name'] ?? '',
        clientName: map['clientName'] ?? '',
        location: map['location'] ?? '',
        area: (map['area'] ?? 0).toDouble(),
        currency: map['currency'] ?? 'IQD',
        exchangeRate: (map['exchangeRate'] ?? 1500).toDouble(),
        contingencyPercent: (map['contingencyPercent'] ?? 10).toDouble(),
        createdAt: map['createdAt'] ?? '',
        items: (map['items'] as List<dynamic>? ?? [])
            .map((e) => BoqItem.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
        diary: (map['diary'] as List<dynamic>? ?? [])
            .map((e) => DiaryEntry.fromMap(Map<String, dynamic>.from(e)))
            .toList(),
      );

  String toJson() => jsonEncode(toMap());
  factory ProjectModel.fromJson(String source) =>
      ProjectModel.fromMap(jsonDecode(source));
}
