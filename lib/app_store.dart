import 'package:flutter/foundation.dart';

enum UserRole { customer, admin }

class CleaningService {
  const CleaningService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.rating,
    required this.duration,
    required this.image,
    required this.icon,
    required this.category,
  });

  final String id;
  final String name;
  final String description;
  final int price;
  final double rating;
  final String duration;
  final String image;
  final String category;
  final int icon;
}

class Booking {
  Booking({
    required this.id,
    required this.userId,
    required this.customerName,
    required this.phone,
    required this.service,
    required this.date,
    required this.time,
    required this.address,
    required this.notes,
    required this.totalPrice,
    required this.createdAt,
    this.status = BookingStatus.waiting,
    this.rejectionReason,
    this.isPaid = false,
    this.paymentMethod,
  });

  final String id;
  final String userId;
  final String customerName;
  final String phone;
  final CleaningService service;
  final DateTime date;
  final String time;
  final String address;
  final String notes;
  final int totalPrice;
  final DateTime createdAt;
  String status;
  String? rejectionReason;
  bool isPaid;
  String? paymentMethod;
}

class AppNotification {
  AppNotification({
    required this.title,
    required this.message,
    required this.createdAt,
    required this.userId,
    this.isRead = false,
  });

  final String title;
  final String message;
  final DateTime createdAt;
  final String userId;
  bool isRead;
}

abstract final class BookingStatus {
  static const waiting = 'Menunggu Konfirmasi';
  static const confirmed = 'Dikonfirmasi';
  static const working = 'Sedang Dikerjakan';
  static const completed = 'Selesai';
  static const rejected = 'Ditolak';
  static const cancelled = 'Dibatalkan';
}

class CleanupStore extends ChangeNotifier {
  CleanupStore._() {
    final now = DateTime.now();
    bookings.add(
      Booking(
        id: 'CU-24001',
        userId: 'pelanggan@cleanup.id',
        customerName: 'Nadia Putri',
        phone: '0812 3456 7890',
        service: services.first,
        date: now.add(const Duration(days: 1)),
        time: '09:00',
        address: 'Jl. Melati No. 18, Bandung',
        notes: 'Mohon hubungi sebelum tiba.',
        totalPrice: services.first.price,
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
    );
    notifications.add(
      AppNotification(
        title: 'Pesanan berhasil dikirim',
        message: 'Pesanan CU-24001 sedang menunggu konfirmasi Admin.',
        createdAt: now.subtract(const Duration(hours: 2)),
        userId: 'pelanggan@cleanup.id',
      ),
    );
  }

  static final instance = CleanupStore._();
  static const adminEmail = 'admin@cleanup.id';
  static const adminPassword = 'admin123';

  static const services = <CleaningService>[
    CleaningService(
      id: 'home',
      name: 'Home Cleaning',
      description: 'Bersihkan seluruh bagian rumah dengan teliti dan nyaman.',
      price: 180000,
      rating: 4.9,
      duration: '2–3 jam',
      image: 'https://images.unsplash.com/photo-1581578731548-c64695cc6952?auto=format&fit=crop&w=1000&q=85',
      icon: 0xe318,
      category: 'Rumah',
    ),
    CleaningService(
      id: 'room',
      name: 'Room Cleaning',
      description: 'Kamar kost dan kamar pribadi kembali rapi dan segar.',
      price: 85000,
      rating: 4.8,
      duration: '1–2 jam',
      image: 'https://images.unsplash.com/photo-1618221195710-dd6b41faaea6?auto=format&fit=crop&w=1000&q=85',
      icon: 0xe318,
      category: 'Kamar',
    ),
    CleaningService(
      id: 'office',
      name: 'Office Cleaning',
      description: 'Ruang kerja bersih untuk tim yang lebih produktif.',
      price: 250000,
      rating: 4.9,
      duration: '3–4 jam',
      image: 'https://images.unsplash.com/photo-1497366754035-f200968a6e72?auto=format&fit=crop&w=1000&q=85',
      icon: 0xe8f9,
      category: 'Kantor',
    ),
    CleaningService(
      id: 'deep',
      name: 'Deep Cleaning',
      description: 'Pembersihan menyeluruh hingga sudut yang sulit dijangkau.',
      price: 320000,
      rating: 5.0,
      duration: '4–5 jam',
      image: 'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?auto=format&fit=crop&w=1000&q=85',
      icon: 0xe8b6,
      category: 'Rumah',
    ),
    CleaningService(
      id: 'bathroom',
      name: 'Bathroom Cleaning',
      description: 'Kamar mandi higienis, bebas kerak dan bau tak sedap.',
      price: 95000,
      rating: 4.7,
      duration: '1–2 jam',
      image: 'https://images.unsplash.com/photo-1620626011761-996317b8d101?auto=format&fit=crop&w=1000&q=85',
      icon: 0xe8f9,
      category: 'Area khusus',
    ),
    CleaningService(
      id: 'kitchen',
      name: 'Kitchen Cleaning',
      description: 'Area dapur bersih dan nyaman untuk menyiapkan hidangan.',
      price: 125000,
      rating: 4.8,
      duration: '2 jam',
      image: 'https://images.unsplash.com/photo-1556911220-bff31c812dba?auto=format&fit=crop&w=1000&q=85',
      icon: 0xe56c,
      category: 'Area khusus',
    ),
  ];

  UserRole? role;
  String email = 'pelanggan@cleanup.id';
  String name = 'Nadia Putri';
  String phone = '0812 3456 7890';
  String address = 'Jl. Melati No. 18, Bandung';
  final List<Booking> bookings = [];
  final List<AppNotification> notifications = [];
  int _nextBookingNumber = 24002;

  List<Booking> get customerBookings =>
      bookings.where((booking) => booking.userId == email).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  List<AppNotification> get customerNotifications => notifications
      .where((notification) => notification.userId == email)
      .toList();

  int countByStatus(String status) =>
      bookings.where((booking) => booking.status == status).length;

  void signIn(String userEmail, String password, {bool register = false}) {
    final normalizedEmail = userEmail.trim().toLowerCase();
    if (normalizedEmail == adminEmail &&
        password == adminPassword &&
        !register) {
      role = UserRole.admin;
      email = normalizedEmail;
      name = 'Admin CleanUp';
    } else {
      role = UserRole.customer;
      email = normalizedEmail;
      name = normalizedEmail
          .split('@')
          .first
          .split(RegExp(r'[._-]'))
          .where((part) => part.isNotEmpty)
          .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
          .join(' ');
      if (email == 'pelanggan@cleanup.id') {
        name = 'Nadia Putri';
        phone = '0812 3456 7890';
        address = 'Jl. Melati No. 18, Bandung';
      }
    }
    notifyListeners();
  }

  void signOut() {
    role = null;
    notifyListeners();
  }

  Booking createBooking({
    required CleaningService service,
    required String phoneNumber,
    required DateTime date,
    required String time,
    required String fullAddress,
    required String notes,
  }) {
    if (role != UserRole.customer) {
      throw StateError('Hanya pelanggan yang dapat membuat pesanan.');
    }
    final booking = Booking(
      id: 'CU-${_nextBookingNumber++}',
      userId: email,
      customerName: name,
      phone: phoneNumber,
      service: service,
      date: date,
      time: time,
      address: fullAddress,
      notes: notes,
      totalPrice: service.price,
      createdAt: DateTime.now(),
    );
    bookings.insert(0, booking);
    notifications.insert(
      0,
      AppNotification(
        title: 'Pesanan berhasil dikirim',
        message: '${booking.service.name} sedang menunggu konfirmasi Admin.',
        createdAt: DateTime.now(),
        userId: email,
      ),
    );
    notifyListeners();
    return booking;
  }

  void confirmBooking(Booking booking) {
    _requireAdmin();
    if (booking.status != BookingStatus.waiting) return;
    booking.status = BookingStatus.confirmed;
    _notifyCustomer(
      booking,
      'Pesanan diterima Admin',
      '${booking.id} telah dikonfirmasi.',
    );
    notifyListeners();
  }

  void rejectBooking(Booking booking, String reason) {
    _requireAdmin();
    if (booking.status != BookingStatus.waiting || reason.trim().isEmpty) {
      return;
    }
    booking.status = BookingStatus.rejected;
    booking.rejectionReason = reason.trim();
    _notifyCustomer(
      booking,
      'Pesanan ditolak Admin',
      'Alasan: ${booking.rejectionReason}',
    );
    notifyListeners();
  }

  void updateBookingStatus(Booking booking, String status) {
    _requireAdmin();
    final isValidTransition =
        (booking.status == BookingStatus.confirmed &&
            status == BookingStatus.working) ||
        (booking.status == BookingStatus.working &&
            status == BookingStatus.completed);
    if (!isValidTransition) {
      return;
    }
    booking.status = status;
    _notifyCustomer(
      booking,
      'Status pesanan diperbarui',
      '${booking.id}: $status.',
    );
    notifyListeners();
  }

  bool cancelBooking(Booking booking) {
    if (role != UserRole.customer ||
        booking.userId != email ||
        booking.status != BookingStatus.waiting) {
      return false;
    }
    booking.status = BookingStatus.cancelled;
    notifyListeners();
    return true;
  }

  void completePayment(Booking booking, String paymentMethod) {
    if (role != UserRole.customer || booking.userId != email) {
      throw StateError('Pembayaran hanya dapat dilakukan pemilik pesanan.');
    }
    if (booking.status == BookingStatus.rejected ||
        booking.status == BookingStatus.cancelled) {
      throw StateError('Pesanan ini tidak dapat dibayar.');
    }
    if (booking.isPaid) return;
    booking.isPaid = true;
    booking.paymentMethod = paymentMethod;
    notifications.insert(
      0,
      AppNotification(
        title: 'Pembayaran berhasil',
        message: '${booking.id} dibayar dengan $paymentMethod.',
        createdAt: DateTime.now(),
        userId: booking.userId,
      ),
    );
    notifyListeners();
  }

  void updateProfile({
    required String newName,
    required String newPhone,
    required String newAddress,
  }) {
    name = newName.trim();
    phone = newPhone.trim();
    address = newAddress.trim();
    notifyListeners();
  }

  void markAllNotificationsRead() {
    for (final notification in notifications) {
      notification.isRead = true;
    }
    notifyListeners();
  }

  void _requireAdmin() {
    if (role != UserRole.admin) {
      throw StateError('Perubahan status pesanan hanya dapat dilakukan Admin.');
    }
  }

  void _notifyCustomer(Booking booking, String title, String message) {
    notifications.insert(
      0,
      AppNotification(
        title: title,
        message: message,
        createdAt: DateTime.now(),
        userId: booking.userId,
      ),
    );
  }
}
