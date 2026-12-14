import 'package:material_ui/material_ui.dart';

import 'app_store.dart';
import 'screens/admin_screen.dart';
import 'screens/customer_screens.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const CleanUpApp());
}

class CleanUpApp extends StatelessWidget {
  const CleanUpApp({super.key});

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF2E9D68);
    return MaterialApp(
      title: 'CleanUp',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          primary: green,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F9F8),
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF7F9F8),
          foregroundColor: Color(0xFF18352A),
          elevation: 0,
          centerTitle: false,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF5F7F6),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 15,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE8EEEB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: green, width: 1.5),
          ),
        ),
      ),
      home: const _AppGate(),
    );
  }
}

class _AppGate extends StatelessWidget {
  const _AppGate();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: CleanupStore.instance,
      builder: (context, _) {
        final store = CleanupStore.instance;
        if (store.role == UserRole.admin) return const AdminScreen();
        if (store.role == UserRole.customer) return const CustomerShell();
        return const LoginScreen();
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    final email = _email.text.trim();
    final password = _password.text;
    if (email.isEmpty || !email.contains('@') || password.length < 6) {
      setState(
        () =>
            _error = 'Masukkan email valid dan kata sandi minimal 6 karakter.',
      );
      return;
    }
    if (_register && email.toLowerCase() == CleanupStore.adminEmail) {
      setState(
        () => _error =
            'Email khusus Admin tidak dapat didaftarkan sebagai pelanggan.',
      );
      return;
    }
    CleanupStore.instance.signIn(email, password, register: _register);
  }

  @override
  Widget build(BuildContext context) {
    final store = CleanupStore.instance;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 18),
                  const _BrandMark(size: 66),
                  const SizedBox(height: 22),
                  Text(
                    _register
                        ? 'Mulai hidup lebih bersih.'
                        : 'Rumah bersih, hati tenang.',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF18352A),
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    _register ? 'Buat akun pelanggan CleanUp gratis.' : 'Pesan layanan kebersihan terpercaya dalam beberapa langkah.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF78847F),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Kata sandi',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _submit,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      _register ? 'Daftar sebagai pelanggan' : 'Masuk',
                    ),
                  ),
                  TextButton(
                    onPressed: () => setState(() {
                      _register = !_register;
                      _error = null;
                    }),
                    child: Text(
                      _register
                          ? 'Sudah punya akun? Masuk'
                          : 'Belum punya akun? Daftar',
                      style: const TextStyle(color: Color(0xFF2E9D68)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Row(
                    children: [
                      Expanded(child: Divider()),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'COBA DEMO',
                          style: TextStyle(fontSize: 11, letterSpacing: 1.2),
                        ),
                      ),
                      Expanded(child: Divider()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  OutlinedButton.icon(
                    onPressed: () =>
                        store.signIn('pelanggan@cleanup.id', 'demo123'),
                    icon: const Icon(Icons.person_outline),
                    label: const Text('Lanjut sebagai pelanggan demo'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF2E9D68),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: const BorderSide(color: Color(0xFFDCE9E2)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => store.signIn(
                      CleanupStore.adminEmail,
                      CleanupStore.adminPassword,
                    ),
                    child: const Text('Masuk sebagai Admin demo'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Demo lokal • Admin: admin@cleanup.id / admin123',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Color(0xFF9AA49F), fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class CustomerShell extends StatefulWidget {
  const CustomerShell({super.key});

  @override
  State<CustomerShell> createState() => _CustomerShellState();
}

class _CustomerShellState extends State<CustomerShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onOpenTab: (index) => setState(() => _index = index)),
      const OrdersScreen(),
      const PaymentScreen(),
      const HistoryScreen(),
      const ProfileScreen(),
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
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_wallet_outlined),
            selectedIcon: Icon(Icons.account_balance_wallet),
            label: 'Pembayaran',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Riwayat',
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

class _BrandMark extends StatelessWidget {
  const _BrandMark({this.size = 42});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF2E9D68),
        borderRadius: BorderRadius.circular(size * .3),
      ),
      child: Icon(
        Icons.cleaning_services_rounded,
        color: Colors.white,
        size: size * .53,
      ),
    );
  }
}
