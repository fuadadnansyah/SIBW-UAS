import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../widgets/common_widgets.dart';

class ServiceDetailScreen extends StatelessWidget {
  const ServiceDetailScreen({required this.service, super.key});
  final CleaningService service;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail layanan')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Hero(
            tag: 'service-${service.id}',
            child: ServiceImage(
              service: service,
              height: 245,
              width: double.infinity,
            ),
          ),
          const SizedBox(height: 19),
          Row(
            children: [
              Expanded(
                child: Text(
                  service.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: ink,
                  ),
                ),
              ),
              const Icon(Icons.star_rounded, color: Color(0xFFFFB547)),
              const SizedBox(width: 4),
              Text(
                service.rating.toStringAsFixed(1),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 9),
          Text(
            service.description,
            style: const TextStyle(color: muted, height: 1.6),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _DetailMetric(
                  icon: Icons.schedule_outlined,
                  label: 'Durasi',
                  value: service.duration,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _DetailMetric(
                  icon: Icons.verified_user_outlined,
                  label: 'Profesional',
                  value: 'Terverifikasi',
                ),
              ),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'Yang kamu dapatkan',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 17,
              color: ink,
            ),
          ),
          const SizedBox(height: 12),
          ...[
            'Petugas kebersihan profesional dan berpengalaman',
            'Peralatan dan bahan pembersih berkualitas',
            'Pengerjaan sesuai standar kebersihan CleanUp',
            'Garansi kepuasan pelanggan',
          ].map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 11),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    color: cleanupGreen,
                    size: 19,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item,
                      style: const TextStyle(
                        color: Color(0xFF526159),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Harga mulai dari',
                    style: TextStyle(color: muted),
                  ),
                ),
                Text(
                  rupiah(service.price),
                  style: const TextStyle(
                    fontSize: 18,
                    color: cleanupGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => BookingScreen(service: service),
              ),
            ),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            child: const Text('Pesan Sekarang'),
          ),
        ],
      ),
    );
  }
}

class _DetailMetric extends StatelessWidget {
  const _DetailMetric({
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
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: cleanupGreen, size: 20),
          const SizedBox(height: 11),
          Text(label, style: const TextStyle(fontSize: 11, color: muted)),
          const SizedBox(height: 3),
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
        ],
      ),
    );
  }
}

class BookingScreen extends StatefulWidget {
  const BookingScreen({required this.service, super.key});
  final CleaningService service;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _address;
  final _notes = TextEditingController();
  DateTime _date = DateTime.now().add(const Duration(days: 1));
  String _time = '09:00';
  bool _sending = false;
  static const _times = ['08:00', '09:00', '10:00', '13:00', '14:00', '16:00'];

  @override
  void initState() {
    super.initState();
    final store = CleanupStore.instance;
    _name = TextEditingController(text: store.name);
    _phone = TextEditingController(text: store.phone);
    _address = TextEditingController(text: store.address);
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _address.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _chooseDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 180)),
    );
    if (selected != null) setState(() => _date = selected);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    final store = CleanupStore.instance;
    store.updateProfile(
      newName: _name.text.trim(),
      newPhone: _phone.text.trim(),
      newAddress: _address.text.trim(),
    );
    final booking = store.createBooking(
      service: widget.service,
      phoneNumber: _phone.text.trim(),
      date: _date,
      time: _time,
      fullAddress: _address.text.trim(),
      notes: _notes.text.trim(),
    );
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => BookingSummaryScreen(booking: booking)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Formulir pemesanan')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 5, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4EE),
                borderRadius: BorderRadius.circular(17),
              ),
              child: Row(
                children: [
                  ServiceImage(
                    service: widget.service,
                    width: 75,
                    height: 75,
                    borderRadius: 13,
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.service.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          widget.service.duration,
                          style: const TextStyle(fontSize: 12, color: muted),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          rupiah(widget.service.price),
                          style: const TextStyle(
                            color: cleanupGreen,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const Text(
              'Informasi pelanggan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 12),
            _field(_name, 'Nama pelanggan', Icons.person_outline),
            const SizedBox(height: 12),
            _field(
              _phone,
              'Nomor telepon',
              Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 21),
            const Text(
              'Jadwal layanan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _chooseDate,
              borderRadius: BorderRadius.circular(14),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Tanggal pemesanan',
                  prefixIcon: Icon(Icons.calendar_today_outlined),
                ),
                child: Text(shortDate(_date)),
              ),
            ),
            const SizedBox(height: 15),
            const Text(
              'Pilih jam',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
            const SizedBox(height: 9),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _times
                  .map(
                    (time) => ChoiceChip(
                      label: Text(time),
                      selected: _time == time,
                      onSelected: (_) => setState(() => _time = time),
                      selectedColor: const Color(0xFFE5F2EB),
                      labelStyle: TextStyle(
                        color: _time == time ? cleanupGreen : muted,
                        fontSize: 12,
                      ),
                      side: BorderSide(
                        color: _time == time
                            ? cleanupGreen
                            : const Color(0xFFE5EAE7),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 21),
            const Text(
              'Lokasi layanan',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 12),
            _field(
              _address,
              'Alamat lengkap',
              Icons.location_on_outlined,
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Catatan tambahan (opsional)',
                prefixIcon: Icon(Icons.notes_rounded, size: 20),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Total harga',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  Text(
                    rupiah(widget.service.price),
                    style: const TextStyle(
                      color: cleanupGreen,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Pesanan akan menunggu pemeriksaan dan konfirmasi Admin.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 12),
            ),
            const SizedBox(height: 13),
            FilledButton(
              onPressed: _sending ? null : _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: _sending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Kirim Pesanan'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20),
        alignLabelWithHint: maxLines > 1,
      ),
      validator: (value) =>
          value == null || value.trim().isEmpty ? '$label wajib diisi.' : null,
    );
  }
}

class BookingSummaryScreen extends StatelessWidget {
  const BookingSummaryScreen({required this.booking, super.key});
  final Booking booking;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ringkasan pesanan'),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 35),
            Container(
              width: 82,
              height: 82,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Color(0xFFE5F2EB),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                color: cleanupGreen,
                size: 42,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Pesanan berhasil dikirim!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Admin akan memeriksa pesananmu. Status belum diterima sampai Admin mengonfirmasi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, height: 1.5),
            ),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  _SummaryLine(label: 'ID Pesanan', value: booking.id),
                  _SummaryLine(label: 'Layanan', value: booking.service.name),
                  _SummaryLine(
                    label: 'Jadwal',
                    value: dateTimeLabel(booking.date, booking.time),
                  ),
                  _SummaryLine(
                    label: 'Total harga',
                    value: rupiah(booking.totalPrice),
                  ),
                  const SizedBox(height: 9),
                  const StatusBadge(BookingStatus.waiting),
                ],
              ),
            ),
            const Spacer(),
            FilledButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PaymentCheckoutScreen(booking: booking),
                ),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Bayar Sekarang'),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              child: const Text('Bayar nanti'),
            ),
          ],
        ),
      ),
    );
  }
}

class PaymentCheckoutScreen extends StatefulWidget {
  const PaymentCheckoutScreen({required this.booking, super.key});
  final Booking booking;

  @override
  State<PaymentCheckoutScreen> createState() => _PaymentCheckoutScreenState();
}

class _PaymentCheckoutScreenState extends State<PaymentCheckoutScreen> {
  static const _methods = [
    ('QRIS', Icons.qr_code_2_rounded, 'Scan dengan aplikasi pembayaran apa pun'),
    ('Transfer Bank', Icons.account_balance_outlined, 'Virtual account bank'),
    ('E-Wallet', Icons.account_balance_wallet_outlined, 'GoPay, OVO, DANA, ShopeePay'),
  ];

  String _selectedMethod = 'QRIS';
  bool _processing = false;

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  booking.service.name,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(booking.id, style: const TextStyle(color: muted)),
                const Divider(height: 24),
                Row(
                  children: [
                    const Expanded(child: Text('Total pembayaran')),
                    Text(
                      rupiah(booking.totalPrice),
                      style: const TextStyle(
                        color: cleanupGreen,
                        fontWeight: FontWeight.w800,
                        fontSize: 17,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Pilih metode pembayaran',
            style: TextStyle(
              color: ink,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          ..._methods.map((method) {
            final selected = _selectedMethod == method.$1;
            return Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: InkWell(
                onTap: () => setState(() => _selectedMethod = method.$1),
                borderRadius: BorderRadius.circular(15),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: selected ? cleanupGreen : const Color(0xFFE4EAE6),
                      width: selected ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(method.$2, color: cleanupGreen),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              method.$1,
                              style: const TextStyle(
                                color: ink,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              method.$3,
                              style: const TextStyle(
                                color: muted,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        selected
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        color: selected ? cleanupGreen : muted,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
          if (_selectedMethod == 'QRIS') ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF4EE),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.qr_code_2_rounded, color: cleanupGreen, size: 30),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'QRIS tersedia pada pilihan metode. Kode QR pembayaran asli perlu dibuat oleh payment gateway.',
                      style: TextStyle(
                        color: Color(0xFF526159),
                        height: 1.45,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3D6),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              'Mode demo: pembayaran tidak memotong saldo dan tidak memproses transaksi nyata. Integrasikan payment gateway untuk mengaktifkan pembayaran asli.',
              style: TextStyle(
                color: Color(0xFF795A16),
                fontSize: 11,
                height: 1.45,
              ),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _processing || booking.isPaid ? null : _pay,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: cleanupGreen,
            ),
            child: Text(
              booking.isPaid
                  ? 'Pembayaran sudah lunas'
                  : _processing
                  ? 'Memproses...'
                  : 'Simulasikan pembayaran ${rupiah(booking.totalPrice)}',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pay() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Simulasi pembayaran'),
        content: Text(
          'Tandai pesanan sebagai lunas dengan metode $_selectedMethod? '
          'Ini hanya simulasi, bukan transaksi nyata.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Kembali'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    setState(() => _processing = true);
    CleanupStore.instance.completePayment(widget.booking, _selectedMethod);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Simulasi pembayaran berhasil.')),
    );
    Navigator.of(context).popUntil((route) => route.isFirst);
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: muted, fontSize: 12),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
