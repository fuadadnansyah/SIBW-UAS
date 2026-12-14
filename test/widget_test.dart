import 'package:flutter_application_1/app_store.dart';
import 'package:flutter_application_1/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    CleanupStore.instance.signOut();
  });

  testWidgets('CleanUp opens with customer and admin demo entry points', (
    tester,
  ) async {
    await tester.pumpWidget(const CleanUpApp());

    expect(find.text('Rumah bersih, hati tenang.'), findsOneWidget);
    expect(find.text('Lanjut sebagai pelanggan demo'), findsOneWidget);
    expect(find.text('Masuk sebagai Admin demo'), findsOneWidget);
  });

  testWidgets('customer demo opens service catalog and order navigation', (
    tester,
  ) async {
    await tester.pumpWidget(const CleanUpApp());
    final demoButton = find.text('Lanjut sebagai pelanggan demo');
    await tester.ensureVisible(demoButton);
    await tester.tap(demoButton);
    await tester.pumpAndSettle(const Duration(milliseconds: 100));

    expect(find.text('Halo, Nadia 👋'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Pesanan Saya'), findsOneWidget);
    expect(find.text('CU-24001'), findsOneWidget);
  });

  test('only an admin can accept a customer booking', () {
    final store = CleanupStore.instance;
    store.signIn('pelanggan@cleanup.id', 'demo123');
    final booking = store.customerBookings.first;

    expect(() => store.confirmBooking(booking), throwsStateError);
    expect(booking.status, BookingStatus.waiting);

    store.signIn(CleanupStore.adminEmail, CleanupStore.adminPassword);
    store.confirmBooking(booking);
    expect(booking.status, BookingStatus.confirmed);

    store.updateBookingStatus(booking, BookingStatus.working);
    expect(booking.status, BookingStatus.working);
    store.updateBookingStatus(booking, BookingStatus.confirmed);
    expect(booking.status, BookingStatus.working);
    store.updateBookingStatus(booking, BookingStatus.completed);
    expect(booking.status, BookingStatus.completed);
  });
}
