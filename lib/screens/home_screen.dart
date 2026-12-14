import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../app_store.dart';
import '../widgets/common_widgets.dart';
import 'customer_screens.dart';
import 'service_flow_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({required this.onOpenTab, super.key});
  final ValueChanged<int> onOpenTab;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _search = TextEditingController();
  final _banners = PageController(viewportFraction: .9);
  Timer? _timer;
  int _bannerIndex = 0;
  String _category = 'Semua';

  static const _promos = [
    (
      'Diskon 20%',
      'Rumah bersih, harga lebih bersahabat.',
      'Untuk pengguna baru',
      Color(0xFF1E8054),
    ),
    (
      'Akhir tahun makin nyaman',
      'Nikmati momen bersama keluarga, biar kami yang bersihkan.',
      'Promo spesial',
      Color(0xFF316C87),
    ),
    (
      'Gratis biaya layanan',
      'Pesan jasa favoritmu hari ini.',
      'Terbatas untuk minggu ini',
      Color(0xFF8A7052),
    ),
    (
      'Paket hemat Home Cleaning',
      'Perawatan rumah praktis mulai dari Rp180.000.',
      'Paling banyak dipilih',
      Color(0xFF556F51),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!_banners.hasClients) return;
      _bannerIndex = (_bannerIndex + 1) % _promos.length;
      _banners.animateToPage(
        _bannerIndex,
        duration: const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _search.dispose();
    _banners.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = CleanupStore.instance;
    final filtered = CleanupStore.services.where((service) {
      final matchesSearch =
          service.name.toLowerCase().contains(_search.text.toLowerCase()) ||
          service.description.toLowerCase().contains(
            _search.text.toLowerCase(),
          );
      final matchesCategory =
          _category == 'Semua' ||
          service.category == _category ||
          (_category == 'Deep Clean' && service.id == 'deep');
      return matchesSearch && matchesCategory;
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
                    'CleanUp',
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 20,
                      color: ink,
                    ),
                  ),
                  Text(
                    'Jasa bersih, hidup lebih nyaman',
                    style: TextStyle(fontSize: 11, color: muted),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => widget.onOpenTab(3),
              icon: Badge(
                isLabelVisible: store.customerNotifications.any(
                  (n) => !n.isRead,
                ),
                child: const Icon(Icons.history_outlined, color: ink),
              ),
            ),
            IconButton(
              onPressed: () => widget.onOpenTab(4),
              icon: const Icon(Icons.account_circle_outlined, color: ink),
            ),
          ],
        ),
        const SizedBox(height: 25),
        Text(
          'Halo, ${store.name.split(' ').first} 👋',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: ink,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Siap menikmati ruang yang lebih bersih?',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _search,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: 'Cari layanan kebersihan...',
            prefixIcon: const Icon(Icons.search_rounded, color: cleanupGreen),
            suffixIcon: _search.text.isEmpty
                ? null
                : IconButton(
                    onPressed: () {
                      _search.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close),
                  ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            const Expanded(child: SectionHeading('Promo spesial')),
            Text(
              '${_bannerIndex + 1}/${_promos.length}',
              style: const TextStyle(fontSize: 12, color: muted),
            ),
          ],
        ),
        const SizedBox(height: 7),
        SizedBox(
          height: 158,
          child: PageView.builder(
            controller: _banners,
            itemCount: _promos.length,
            onPageChanged: (index) => setState(() => _bannerIndex = index),
            itemBuilder: (context, index) {
              final promo = _promos[index];
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.only(right: 11),
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [promo.$4, promo.$4.withValues(alpha: .75)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            promo.$3.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.1,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            promo.$1,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              height: 1.15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            promo.$2,
                            maxLines: 2,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white70,
                      size: 37,
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 11),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            _promos.length,
            (index) => AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: index == _bannerIndex ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: index == _bannerIndex
                    ? cleanupGreen
                    : const Color(0xFFDCE4DF),
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        const SizedBox(height: 23),
        const SectionHeading('Kategori layanan'),
        const SizedBox(height: 10),
        SizedBox(
          height: 90,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _CategoryTile(
                title: 'Semua',
                icon: Icons.grid_view_rounded,
                selected: _category == 'Semua',
                onTap: () => _selectCategory('Semua'),
              ),
              _CategoryTile(
                title: 'Rumah',
                icon: Icons.home_outlined,
                selected: _category == 'Rumah',
                onTap: () => _selectCategory('Rumah'),
              ),
              _CategoryTile(
                title: 'Kamar',
                icon: Icons.bed_outlined,
                selected: _category == 'Kamar',
                onTap: () => _selectCategory('Kamar'),
              ),
              _CategoryTile(
                title: 'Kantor',
                icon: Icons.business_outlined,
                selected: _category == 'Kantor',
                onTap: () => _selectCategory('Kantor'),
              ),
              _CategoryTile(
                title: 'Deep Clean',
                icon: Icons.cleaning_services_outlined,
                selected: _category == 'Deep Clean',
                onTap: () => _selectCategory('Deep Clean'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SectionHeading(
          _search.text.isNotEmpty || _category != 'Semua'
              ? 'Hasil layanan'
              : 'Layanan populer',
        ),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: EmptyState(
              title: 'Layanan tidak ditemukan',
              message: 'Coba kata kunci atau kategori lainnya.',
            ),
          )
        else
          ...filtered.map(
            (service) => Padding(
              padding: const EdgeInsets.only(bottom: 15),
              child: ServiceCard(
                service: service,
                onDetails: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ServiceDetailScreen(service: service),
                  ),
                ),
                onBook: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => BookingScreen(service: service),
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        const SectionHeading('Kenali CleanUp'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _InfoShortcut(
                icon: Icons.favorite_border,
                title: 'Tentang kami',
                onTap: () => _openInfo(context, false),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _InfoShortcut(
                icon: Icons.chat_bubble_outline,
                title: 'Hubungi kami',
                onTap: () => _openInfo(context, true),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _selectCategory(String category) => setState(() => _category = category);

  void _openInfo(BuildContext context, bool contact) {
    Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => InfoScreen(contact: contact)));
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 73,
        margin: const EdgeInsets.only(right: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFE5F2EB) : Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? cleanupGreen : const Color(0xFFEEF1EF),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 22,
              color: selected ? cleanupGreen : const Color(0xFF66736C),
            ),
            const SizedBox(height: 7),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? cleanupGreen : muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoShortcut extends StatelessWidget {
  const _InfoShortcut({
    required this.icon,
    required this.title,
    required this.onTap,
  });
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 17),
      label: Text(title, style: const TextStyle(fontSize: 12)),
      style: OutlinedButton.styleFrom(
        foregroundColor: cleanupGreen,
        padding: const EdgeInsets.symmetric(vertical: 13),
        side: const BorderSide(color: Color(0xFFDCE9E2)),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(13)),
      ),
    );
  }
}
