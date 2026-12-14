import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import 'service_flow_screen.dart';
import '../widgets/common_widgets.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  static const _filters = [
    'Semua',
    BookingStatus.waiting,
    BookingStatus.confirmed,
    BookingStatus.working,
    BookingStatus.completed,
    BookingStatus.rejected,
  ];
  String _filter = 'Semua';

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CleanupStore.instance,
      builder: (context, _) {
        final all = CleanupStore.instance.customerBookings;
        final bookings = _filter == 'Semua'
            ? all
            : all.where((booking) => booking.status == _filter).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: Text(
                'Pesanan Saya',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                children: _filters
                    .map(
                      (filter) => Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            filter,
                            style: const TextStyle(fontSize: 11),
                          ),
                          selected: _filter == filter,
                          onSelected: (_) => setState(() => _filter = filter),
                          selectedColor: const Color(0xFFE5F2EB),
                          side: BorderSide(
                            color: _filter == filter
                                ? cleanupGreen
                                : const Color(0xFFE4EAE6),
                          ),
                          labelStyle: TextStyle(
                            color: _filter == filter ? cleanupGreen : muted,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: bookings.isEmpty
                  ? const EmptyState(
                      title: 'Belum ada pesanan',
                      message: 'Pesanan layananmu akan muncul di sini.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 5, 20, 20),
                      itemCount: bookings.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 11),
                      itemBuilder: (context, index) =>
                          _CustomerBookingCard(booking: bookings[index]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _CustomerBookingCard extends StatelessWidget {
  const _CustomerBookingCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => _BookingDetails(booking: booking),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    booking.id,
                    style: const TextStyle(
                      fontSize: 11,
                      color: muted,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                StatusBadge(booking.status),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ServiceImage(
                  service: booking.service,
                  width: 65,
                  height: 65,
                  borderRadius: 13,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.service.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        dateTimeLabel(booking.date, booking.time),
                        style: const TextStyle(fontSize: 11, color: muted),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        rupiah(booking.totalPrice),
                        style: const TextStyle(
                          color: cleanupGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: muted),
              ],
            ),
            if (booking.status == BookingStatus.rejected &&
                booking.rejectionReason != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF0F0),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'Alasan penolakan: ${booking.rejectionReason}',
                  style: const TextStyle(
                    color: Color(0xFFB63D3D),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
            if (booking.status == BookingStatus.waiting) ...[
              const SizedBox(height: 9),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () async {
                    final cancel = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Batalkan pesanan?'),
                        content: const Text(
                          'Pesanan yang belum dikonfirmasi akan dibatalkan.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Kembali'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Batalkan'),
                          ),
                        ],
                      ),
                    );
                    if (cancel == true &&
                        CleanupStore.instance.cancelBooking(booking) &&
                        context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Pesanan dibatalkan.')),
                      );
                    }
                  },
                  child: const Text(
                    'Batalkan pesanan',
                    style: TextStyle(color: Color(0xFFD64B4B), fontSize: 12),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BookingDetails extends StatelessWidget {
  const _BookingDetails({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(21, 12, 21, 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFDDE3DF),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 19),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Detail ${booking.id}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: ink,
                    ),
                  ),
                ),
                StatusBadge(booking.status),
              ],
            ),
            const SizedBox(height: 18),
            ServiceImage(
              service: booking.service,
              width: double.infinity,
              height: 155,
            ),
            const SizedBox(height: 16),
            _DetailRow(label: 'Layanan', value: booking.service.name),
            _DetailRow(
              label: 'Jadwal',
              value: dateTimeLabel(booking.date, booking.time),
            ),
            _DetailRow(label: 'Alamat', value: booking.address),
            _DetailRow(
              label: 'Catatan',
              value: booking.notes.isEmpty ? '—' : booking.notes,
            ),
            _DetailRow(label: 'Total', value: rupiah(booking.totalPrice)),
            if (booking.rejectionReason != null)
              _DetailRow(
                label: 'Alasan ditolak',
                value: booking.rejectionReason!,
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: ink,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CleanupStore.instance,
      builder: (context, _) {
        final bookings = CleanupStore.instance.customerBookings
            .where(
              (booking) =>
                  booking.status != BookingStatus.rejected &&
                  booking.status != BookingStatus.cancelled,
            )
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Text(
                'Pembayaran',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ),
            Expanded(
              child: bookings.isEmpty
                  ? const EmptyState(
                      title: 'Belum ada tagihan',
                      message: 'Tagihan dari pesanan yang dikonfirmasi akan muncul di sini.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: bookings.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final booking = bookings[index];
                        final isPaid = booking.isPaid;

                        return Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      booking.service.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: ink,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isPaid
                                          ? const Color(0xFFE5F2EB)
                                          : const Color(0xFFFFF3D6),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      isPaid ? 'Lunas' : 'Belum dibayar',
                                      style: TextStyle(
                                        color: isPaid
                                            ? cleanupGreen
                                            : const Color(0xFF9A6A00),
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${booking.id} • ${dateTimeLabel(booking.date, booking.time)}',
                                style: const TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                              if (booking.paymentMethod != null) ...[
                                const SizedBox(height: 5),
                                Text(
                                  'Metode: ${booking.paymentMethod}',
                                  style: const TextStyle(
                                    color: muted,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      rupiah(booking.totalPrice),
                                      style: const TextStyle(
                                        color: cleanupGreen,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (!isPaid)
                                    FilledButton(
                                      onPressed: () => Navigator.of(context)
                                          .push(
                                        MaterialPageRoute<void>(
                                          builder: (_) =>
                                              PaymentCheckoutScreen(
                                            booking: booking,
                                          ),
                                        ),
                                      ),
                                      style: FilledButton.styleFrom(
                                        backgroundColor: cleanupGreen,
                                      ),
                                      child: const Text('Bayar Sekarang'),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) CleanupStore.instance.markAllNotificationsRead();
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CleanupStore.instance,
      builder: (context, _) {
        final notifications = CleanupStore.instance.customerNotifications;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
              child: Text(
                'Riwayat',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ),
            Expanded(
              child: notifications.isEmpty
                  ? const EmptyState(
                      title: 'Belum ada riwayat',
                      message: 'Pembaruan dan aktivitas pesanan akan muncul di halaman ini.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                      itemCount: notifications.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final item = notifications[index];
                        return Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(17),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE5F2EB),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  _notificationIcon(item.title),
                                  size: 20,
                                  color: cleanupGreen,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13,
                                        color: ink,
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      item.message,
                                      style: const TextStyle(
                                        color: muted,
                                        height: 1.4,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 7),
                                    Text(
                                      dateTimeLabel(
                                        item.createdAt,
                                        '${item.createdAt.hour.toString().padLeft(2, '0')}:${item.createdAt.minute.toString().padLeft(2, '0')}',
                                      ),
                                      style: const TextStyle(
                                        color: Color(0xFF9AA49F),
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  IconData _notificationIcon(String title) {
    if (title.contains('ditolak')) return Icons.cancel_outlined;
    if (title.contains('diterima')) return Icons.check_circle_outline;
    if (title.contains('dikirim')) return Icons.receipt_long_outlined;
    if (title.contains('Status')) return Icons.sync_rounded;
    return Icons.notifications_none;
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CleanupStore.instance,
      builder: (context, _) {
        final store = CleanupStore.instance;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
          children: [
            const Text(
              'Profil Saya',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(19),
              decoration: BoxDecoration(
                color: cleanupGreen,
                borderRadius: BorderRadius.circular(21),
                gradient: const LinearGradient(
                  colors: [Color(0xFF2E9D68), Color(0xFF227B51)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 31,
                    backgroundColor: Colors.white.withValues(alpha: .2),
                    child: Text(
                      store.name.isEmpty ? 'C' : store.name[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 24,
                      ),
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          store.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          store.email,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => _editProfile(context),
                    icon: const Icon(Icons.edit_outlined, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            _ProfileInfo(
              icon: Icons.phone_outlined,
              label: 'Nomor telepon',
              value: store.phone,
            ),
            const SizedBox(height: 10),
            _ProfileInfo(
              icon: Icons.location_on_outlined,
              label: 'Alamat',
              value: store.address,
            ),
            const SizedBox(height: 20),
            const Text(
              'Bantuan & informasi',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.info_outline, color: cleanupGreen),
              title: const Text('Tentang CleanUp'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoScreen(contact: false),
                ),
              ),
            ),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.support_agent_outlined,
                color: cleanupGreen,
              ),
              title: const Text('Hubungi kami'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const InfoScreen(contact: true),
                ),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () async {
                final logout = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Keluar dari akun?'),
                    content: const Text(
                      'Kamu perlu masuk lagi untuk melihat pesanan.',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Batal'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Keluar'),
                      ),
                    ],
                  ),
                );
                if (logout == true) store.signOut();
              },
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar'),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFFD64B4B),
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: Color(0xFFF0DADA)),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _editProfile(BuildContext context) async {
    final store = CleanupStore.instance;
    final name = TextEditingController(text: store.name);
    final phone = TextEditingController(text: store.phone);
    final address = TextEditingController(text: store.address);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit profil'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: 'Nama'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: phone,
                decoration: const InputDecoration(labelText: 'Nomor telepon'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: address,
                decoration: const InputDecoration(labelText: 'Alamat'),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              if (name.text.trim().isEmpty ||
                  phone.text.trim().isEmpty ||
                  address.text.trim().isEmpty) {
                return;
              }
              store.updateProfile(
                newName: name.text,
                newPhone: phone.text,
                newAddress: address.text,
              );
              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    name.dispose();
    phone.dispose();
    address.dispose();
  }
}

class _ProfileInfo extends StatelessWidget {
  const _ProfileInfo({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: cleanupGreen, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: muted, fontSize: 11)),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class InfoScreen extends StatefulWidget {
  const InfoScreen({required this.contact, super.key});
  final bool contact;

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _message = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.contact ? 'Contact' : 'About CleanUp')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 5, 20, 25),
        children: widget.contact ? _contactContent(context) : _aboutContent(),
      ),
    );
  }

  List<Widget> _aboutContent() => [
    Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F3EC),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.cleaning_services_rounded, color: cleanupGreen, size: 34),
          SizedBox(height: 13),
          Text(
            'Ruang bersih, hidup lebih baik.',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
          SizedBox(height: 9),
          Text(
            'CleanUp menghubungkan kamu dengan tenaga kebersihan profesional untuk rumah, kost, apartemen, dan kantor.',
            style: TextStyle(color: muted, height: 1.5),
          ),
        ],
      ),
    ),
    const SizedBox(height: 22),
    const SectionHeading('Kenapa memilih CleanUp?'),
    const SizedBox(height: 8),
    const _Benefit(
      icon: Icons.verified_user_outlined,
      title: 'Tenaga terverifikasi',
      body: 'Setiap petugas diseleksi dan dilatih untuk memberikan layanan yang aman.',
    ),
    const _Benefit(
      icon: Icons.schedule_outlined,
      title: 'Jadwal fleksibel',
      body: 'Pilih waktu layanan sesuai kebutuhan dan aktivitas harianmu.',
    ),
    const _Benefit(
      icon: Icons.thumb_up_alt_outlined,
      title: 'Kualitas terjaga',
      body: 'Standar kerja profesional dengan fokus pada kepuasan pelanggan.',
    ),
    const SizedBox(height: 18),
    const SectionHeading('Visi & misi'),
    const SizedBox(height: 8),
    const Text(
      'Visi kami adalah membuat layanan kebersihan berkualitas mudah dijangkau semua orang. Kami berkomitmen menghadirkan pengalaman pemesanan yang praktis, transparan, dan dapat dipercaya.',
      style: TextStyle(color: muted, height: 1.6),
    ),
  ];

  List<Widget> _contactContent(BuildContext context) => [
    const Text(
      'Kami siap membantu',
      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: ink),
    ),
    const SizedBox(height: 7),
    const Text(
      'Hubungi tim CleanUp melalui kanal berikut.',
      style: TextStyle(color: muted),
    ),
    const SizedBox(height: 19),
    const _ContactLine(
      icon: Icons.chat_outlined,
      label: 'WhatsApp',
      value: '+62 812-3456-7890',
    ),
    const _ContactLine(
      icon: Icons.email_outlined,
      label: 'Email',
      value: 'halo@cleanup.id',
    ),
    const _ContactLine(
      icon: Icons.location_on_outlined,
      label: 'Alamat kantor',
      value: 'Jl. Merdeka No. 21, Bandung',
    ),
    const _ContactLine(
      icon: Icons.access_time,
      label: 'Jam operasional',
      value: 'Setiap hari, 08.00–20.00 WIB',
    ),
    const SizedBox(height: 18),
    const Text(
      'Kirim pesan',
      style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: ink),
    ),
    const SizedBox(height: 11),
    TextField(
      controller: _name,
      decoration: const InputDecoration(labelText: 'Nama'),
    ),
    const SizedBox(height: 10),
    TextField(
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      decoration: const InputDecoration(labelText: 'Email'),
    ),
    const SizedBox(height: 10),
    TextField(
      controller: _message,
      maxLines: 4,
      decoration: const InputDecoration(
        labelText: 'Pesan',
        alignLabelWithHint: true,
      ),
    ),
    const SizedBox(height: 14),
    FilledButton(
      onPressed: () {
        if (_name.text.trim().isEmpty ||
            !_email.text.contains('@') ||
            _message.text.trim().isEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Lengkapi nama, email, dan pesan terlebih dahulu.'),
            ),
          );
          return;
        }
        _name.clear();
        _email.clear();
        _message.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Pesan berhasil disiapkan. Tim kami akan menghubungi Anda.',
            ),
          ),
        );
      },
      style: FilledButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
      child: const Text('Kirim pesan'),
    ),
  ];
}

class _Benefit extends StatelessWidget {
  const _Benefit({required this.icon, required this.title, required this.body});
  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: const Color(0xFFE5F2EB),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 19, color: cleanupGreen),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ContactLine extends StatelessWidget {
  const _ContactLine({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 9),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Icon(icon, color: cleanupGreen, size: 19),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(color: muted, fontSize: 10)),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
