import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../widgets/common_widgets.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _AdminDashboard(onOpenOrders: () => setState(() => _index = 1)),
      const _AdminOrders(),
      const _AdminServices(),
      const _AdminCustomers(),
      const _AdminProfile(),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (index) => setState(() => _index = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.cleaning_services_outlined),
            selectedIcon: Icon(Icons.cleaning_services),
            label: 'Layanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Pelanggan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}

class _AdminDashboard extends StatelessWidget {
  const _AdminDashboard({required this.onOpenOrders});
  final VoidCallback onOpenOrders;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CleanupStore.instance,
      builder: (context, _) {
        final store = CleanupStore.instance;
        final pending = store.bookings
            .where((booking) => booking.status == BookingStatus.waiting)
            .toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          children: [
            Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: cleanupGreen,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.cleaning_services_rounded,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 11),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'CleanUp Admin',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 19,
                          color: ink,
                        ),
                      ),
                      Text(
                        'Ringkasan operasional',
                        style: TextStyle(fontSize: 11, color: muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {},
                  icon: const Icon(Icons.more_horiz, color: ink),
                ),
              ],
            ),
            const SizedBox(height: 22),
            const Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Pantau pesanan dan aktivitas layanan.',
              style: TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 17),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _StatCard(
                  label: 'Total pesanan',
                  value: store.bookings.length,
                  icon: Icons.receipt_long_outlined,
                  color: const Color(0xFF3878C2),
                ),
                _StatCard(
                  label: 'Menunggu',
                  value: store.countByStatus(BookingStatus.waiting),
                  icon: Icons.hourglass_top_rounded,
                  color: const Color(0xFFE0A12D),
                ),
                _StatCard(
                  label: 'Dikonfirmasi',
                  value: store.countByStatus(BookingStatus.confirmed),
                  icon: Icons.check_circle_outline,
                  color: cleanupGreen,
                ),
                _StatCard(
                  label: 'Dikerjakan',
                  value: store.countByStatus(BookingStatus.working),
                  icon: Icons.autorenew_rounded,
                  color: const Color(0xFF478ED2),
                ),
                _StatCard(
                  label: 'Selesai',
                  value: store.countByStatus(BookingStatus.completed),
                  icon: Icons.task_alt,
                  color: const Color(0xFF7C8781),
                ),
                _StatCard(
                  label: 'Ditolak',
                  value: store.countByStatus(BookingStatus.rejected),
                  icon: Icons.highlight_off,
                  color: const Color(0xFFD64B4B),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SectionHeading(
              'Perlu konfirmasi',
              action: 'Lihat semua',
              onAction: onOpenOrders,
            ),
            const SizedBox(height: 7),
            if (pending.isEmpty)
              const EmptyState(
                title: 'Semua sudah ditinjau',
                message: 'Pesanan baru yang menunggu konfirmasi akan tampil di sini.',
              )
            else
              ...pending
                  .take(3)
                  .map(
                    (booking) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _AdminBookingCard(booking: booking),
                    ),
                  ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String label;
  final int value;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: (MediaQuery.sizeOf(context).width - 50) / 2,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: .12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(icon, size: 17, color: color),
                ),
                const Spacer(),
                Text(
                  '$value',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 11),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                color: muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminOrders extends StatefulWidget {
  const _AdminOrders();

  @override
  State<_AdminOrders> createState() => _AdminOrdersState();
}

class _AdminOrdersState extends State<_AdminOrders> {
  String _filter = 'Semua';
  static const _filters = [
    'Semua',
    BookingStatus.waiting,
    BookingStatus.confirmed,
    BookingStatus.working,
    BookingStatus.completed,
    BookingStatus.rejected,
  ];

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CleanupStore.instance,
      builder: (context, _) {
        final all = CleanupStore.instance.bookings;
        final bookings = _filter == 'Semua'
            ? all
            : all.where((booking) => booking.status == _filter).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 19, 20, 12),
              child: Text(
                'Daftar Pesanan',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: ink,
                ),
              ),
            ),
            SizedBox(
              height: 47,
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
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            Expanded(
              child: bookings.isEmpty
                  ? const EmptyState(
                      title: 'Belum ada pesanan',
                      message: 'Pesanan pelanggan akan tampil di halaman ini.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 9, 20, 20),
                      itemCount: bookings.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (_, index) =>
                          _AdminBookingCard(booking: bookings[index]),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _AdminBookingCard extends StatelessWidget {
  const _AdminBookingCard({required this.booking});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _showOrderDetail(context, booking),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(15),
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
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                      color: ink,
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
                  width: 59,
                  height: 59,
                  borderRadius: 12,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        booking.customerName,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 13,
                          color: ink,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        booking.service.name,
                        style: const TextStyle(fontSize: 11, color: muted),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        dateTimeLabel(booking.date, booking.time),
                        style: const TextStyle(fontSize: 10, color: muted),
                      ),
                    ],
                  ),
                ),
                Text(
                  rupiah(booking.totalPrice),
                  style: const TextStyle(
                    fontSize: 12,
                    color: cleanupGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            if (booking.status == BookingStatus.waiting) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _rejectBooking(context, booking),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFD64B4B),
                        side: const BorderSide(color: Color(0xFFF0DADA)),
                      ),
                      child: const Text('Tolak'),
                    ),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _confirmBooking(context, booking),
                      style: FilledButton.styleFrom(
                        backgroundColor: cleanupGreen,
                      ),
                      child: const Text('Terima pesanan'),
                    ),
                  ),
                ],
              ),
            ] else if ([
              BookingStatus.confirmed,
              BookingStatus.working,
            ].contains(booking.status)) ...[
              const SizedBox(height: 9),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _advanceStatus(context, booking),
                  icon: const Icon(Icons.sync_rounded, size: 17),
                  label: Text(
                    booking.status == BookingStatus.confirmed
                        ? 'Mulai pengerjaan'
                        : 'Tandai selesai',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _confirmBooking(BuildContext context, Booking booking) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Terima pesanan?'),
        content: Text(
          'Konfirmasi ${booking.id} untuk ${booking.customerName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Periksa lagi'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya, terima'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      CleanupStore.instance.confirmBooking(booking);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pesanan berhasil dikonfirmasi.')),
        );
      }
    }
  }

  Future<void> _rejectBooking(BuildContext context, Booking booking) async {
    final reason = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tolak pesanan'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: reason,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Alasan penolakan',
              hintText: 'Jelaskan alasan kepada pelanggan',
            ),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Alasan wajib diisi.'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD64B4B),
            ),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, true);
              }
            },
            child: const Text('Kirim penolakan'),
          ),
        ],
      ),
    );
    if (submitted == true) {
      CleanupStore.instance.rejectBooking(booking, reason.text);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan ditolak dan pelanggan diberi tahu.'),
          ),
        );
      }
    }
    reason.dispose();
  }

  Future<void> _advanceStatus(BuildContext context, Booking booking) async {
    final nextStatus = booking.status == BookingStatus.confirmed
        ? BookingStatus.working
        : BookingStatus.completed;
    final approved = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Perbarui status pesanan'),
        content: Text('Ubah status ${booking.id} menjadi "$nextStatus"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Perbarui'),
          ),
        ],
      ),
    );
    if (approved == true) {
      CleanupStore.instance.updateBookingStatus(booking, nextStatus);
    }
  }
}

Future<void> _showOrderDetail(BuildContext context, Booking booking) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(21, 14, 21, 25),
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
            const SizedBox(height: 16),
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
            const SizedBox(height: 15),
            ServiceImage(
              service: booking.service,
              width: double.infinity,
              height: 145,
            ),
            const SizedBox(height: 15),
            _AdminDetailLine(label: 'Pelanggan', value: booking.customerName),
            _AdminDetailLine(label: 'Telepon', value: booking.phone),
            _AdminDetailLine(label: 'Layanan', value: booking.service.name),
            _AdminDetailLine(
              label: 'Jadwal',
              value: dateTimeLabel(booking.date, booking.time),
            ),
            _AdminDetailLine(label: 'Alamat', value: booking.address),
            _AdminDetailLine(
              label: 'Catatan',
              value: booking.notes.isEmpty ? '—' : booking.notes,
            ),
            _AdminDetailLine(label: 'Total', value: rupiah(booking.totalPrice)),
            if (booking.rejectionReason != null)
              _AdminDetailLine(
                label: 'Alasan ditolak',
                value: booking.rejectionReason!,
              ),
          ],
        ),
      ),
    ),
  );
}

class _AdminDetailLine extends StatelessWidget {
  const _AdminDetailLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 83,
            child: Text(
              label,
              style: const TextStyle(fontSize: 11, color: muted),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12,
                color: ink,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdminServices extends StatelessWidget {
  const _AdminServices();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
      children: [
        const Text(
          'Layanan',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Katalog layanan yang tersedia bagi pelanggan.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 17),
        ...CleanupStore.services.map(
          (service) => Container(
            margin: const EdgeInsets.only(bottom: 11),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              children: [
                ServiceImage(
                  service: service,
                  width: 64,
                  height: 64,
                  borderRadius: 13,
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          color: ink,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${service.duration} • ★ ${service.rating}',
                        style: const TextStyle(color: muted, fontSize: 11),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        rupiah(service.price),
                        style: const TextStyle(
                          color: cleanupGreen,
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AdminCustomers extends StatelessWidget {
  const _AdminCustomers();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CleanupStore.instance,
      builder: (context, _) {
        final customers = <String, Booking>{};
        for (final booking in CleanupStore.instance.bookings) {
          customers.putIfAbsent(booking.userId, () => booking);
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
          children: [
            const Text(
              'Pelanggan',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              '${customers.length} pelanggan terdaftar dari pesanan masuk',
              style: const TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 17),
            if (customers.isEmpty)
              const EmptyState(
                title: 'Belum ada pelanggan',
                message: 'Data pelanggan akan tersedia setelah ada pesanan.',
              )
            else
              ...customers.entries.map(
                (entry) => Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFE5F2EB),
                        child: Text(
                          entry.value.customerName.isEmpty
                              ? '?'
                              : entry.value.customerName[0],
                          style: const TextStyle(
                            color: cleanupGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry.value.customerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              entry.key,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11,
                              ),
                            ),
                            Text(
                              entry.value.phone,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '${CleanupStore.instance.bookings.where((b) => b.userId == entry.key).length} pesanan',
                        style: const TextStyle(
                          fontSize: 10,
                          color: cleanupGreen,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _AdminProfile extends StatelessWidget {
  const _AdminProfile();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 25),
      children: [
        const Text(
          'Profil Admin',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cleanupGreen,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white24,
                child: Icon(
                  Icons.admin_panel_settings_outlined,
                  color: Colors.white,
                  size: 29,
                ),
              ),
              SizedBox(width: 13),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Admin CleanUp',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'admin@cleanup.id',
                    style: TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.shield_outlined, color: cleanupGreen),
          title: Text('Akses administrator'),
          subtitle: Text('Admin demo memiliki hak konfirmasi pesanan.'),
        ),
        const SizedBox(height: 15),
        OutlinedButton.icon(
          onPressed: () => CleanupStore.instance.signOut(),
          icon: const Icon(Icons.logout),
          label: const Text('Keluar dari Admin'),
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xFFD64B4B),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ],
    );
  }
}
