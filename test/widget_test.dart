// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yatrik/data/hotel_repository.dart';
import 'package:yatrik/main.dart';
import 'package:yatrik/screens/admin/admin_container_screen.dart';
import 'package:yatrik/screens/admin/admin_bookings_screen.dart';
import 'package:yatrik/screens/admin/admin_hotels_screen.dart';
import 'package:yatrik/screens/admin/admin_inventory_screen.dart';
import 'package:yatrik/screens/date_guest_picker_screen.dart';
import 'package:yatrik/screens/main_container_screen.dart';

Widget _mainContainerApp() {
  return MaterialApp(
    home: MainContainerScreen(hotelRepository: _FakeHotelRepository()),
  );
}

void main() {
  testWidgets('Yatrik app loads the welcome screen', (tester) async {
    await tester.pumpWidget(YatrikApp(authStateChanges: Stream.value(false)));
    await tester.pumpAndSettle();

    expect(find.text('Yatrik'), findsAtLeastNWidgets(1));
    expect(find.text('GET STARTED'), findsOneWidget);
  });

  testWidgets('Yatrik app restores and clears the signed-in session', (
    tester,
  ) async {
    final authStateChanges = StreamController<bool>();
    addTearDown(authStateChanges.close);

    await tester.pumpWidget(
      YatrikApp(
        authStateChanges: authStateChanges.stream,
        hotelRepository: _FakeHotelRepository(),
      ),
    );
    await tester.pump();

    authStateChanges.add(true);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('Recommended for You'), findsOneWidget);

    authStateChanges.add(false);
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('GET STARTED'), findsOneWidget);
  });

  testWidgets(
    'User navigation drawer opens and bookings tab shows sign-in gate',
    (tester) async {
      await tester.pumpWidget(_mainContainerApp());

      await tester.tap(find.byTooltip('Open navigation menu'));
      await tester.pumpAndSettle();
      expect(
        tester.state<ScaffoldState>(find.byType(Scaffold).first).isDrawerOpen,
        isTrue,
      );
      await tester.tapAt(const Offset(600, 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bookings'));
      await tester.pumpAndSettle();
      expect(find.text('Sign in to view your bookings.'), findsOneWidget);
    },
  );

  testWidgets('Admin navigation drawer opens', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AdminContainerScreen(hotelRepository: _FakeHotelRepository()),
      ),
    );

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard Overview'), findsAtLeastNWidgets(1));
  });

  testWidgets('Admin can filter bookings from the filter sheet', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AdminBookingsScreen(repository: _FakeHotelRepository()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Filter bookings'));
    await tester.pumpAndSettle();
    expect(find.text('Filter Bookings'), findsOneWidget);
    await tester.tap(find.text('Pending').last);
    await tester.tap(find.text('APPLY FILTERS'));
    await tester.pumpAndSettle();

    expect(find.text('No bookings for this filter.'), findsOneWidget);
  });

  testWidgets('Admin can add sample bookings', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeHotelRepository();
    await tester.pumpWidget(
      MaterialApp(home: AdminBookingsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Add sample bookings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add samples'));
    await tester.pumpAndSettle();

    expect(repository.seedDemoBookingsCalls, 1);
    expect(find.text('Added 3 sample bookings.'), findsOneWidget);
  });

  testWidgets('Admin can edit a booking record', (tester) async {
    tester.view.physicalSize = const Size(1000, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final booking = Booking(
      id: 'booking-123',
      userId: 'guest-1',
      guestName: 'Sample Guest',
      guestEmail: 'guest@example.test',
      hotelId: 'hotel-1',
      hotelTitle: 'Azure Vista Resort',
      hotelLocation: 'Oia, Greece',
      hotelImageUrl: '',
      roomId: 'room-1',
      roomTitle: 'Standard Room',
      checkIn: '2030-06-01',
      checkOut: '2030-06-03',
      adults: 2,
      children: 0,
      total: 4800,
      paymentMethod: 'Pay at Hotel',
      status: 'CONFIRMED',
    );
    final repository = _FakeHotelRepository(initialBookings: [booking]);
    await tester.pumpWidget(
      MaterialApp(home: AdminBookingsScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Booking actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Edit booking'));
    await tester.pumpAndSettle();

    expect(find.text('Edit Booking'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Guest Full Name'),
      'Updated Guest',
    );
    await tester.tap(find.text('SAVE BOOKING CHANGES'));
    await tester.pumpAndSettle();

    expect(repository.updatedBooking?.guestName, 'Updated Guest');
    expect(repository.updatedBooking?.id, booking.id);
  });

  testWidgets('Date and guest picker returns the selected stay details', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final start = DateTime.now().add(const Duration(days: 30));
    final end = start.add(const Duration(days: 3));
    DatePickerResult? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await Navigator.push<DatePickerResult>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DateGuestPickerScreen(
                      initialStartDate: start,
                      initialEndDate: end,
                    ),
                  ),
                );
              },
              child: const Text('Open picker'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open picker'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Increase Adults'));
    await tester.tap(find.byTooltip('Increase Children'));
    await tester.drag(find.byType(ListView), const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.tap(find.text('APPLY DATES & GUESTS'));
    await tester.pumpAndSettle();

    expect(result?.checkInDate, DateTime(start.year, start.month, start.day));
    expect(result?.checkOutDate, DateTime(end.year, end.month, end.day));
    expect(result?.adults, 3);
    expect(result?.children, 1);
  });

  testWidgets('Admin can submit a hotel listing', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeHotelRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AdminHotelsScreen(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add Hotel'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Hotel name'),
      'Demo Stay',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Location'),
      'Jaipur, India',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Price per night (INR)'),
      '2500',
    );
    await tester.tap(find.text('Save hotel'));
    await tester.pumpAndSettle();

    expect(repository.addedHotel?['title'], 'Demo Stay');
    expect(repository.addedHotel?['location'], 'Jaipur, India');
    expect(repository.addedHotel?['rating'], 4.5);
    expect(repository.addedHotel?['price'], 2500);
  });

  testWidgets('Admin can add the demo catalog', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeHotelRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AdminHotelsScreen(repository: repository)),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add demo hotels & rooms'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add demo data'));
    await tester.pumpAndSettle();

    expect(repository.seedDemoCatalogCalls, 1);
    expect(
      find.text('Added 10 demo catalog records (hotels and rooms).'),
      findsOneWidget,
    );
  });

  testWidgets('Admin can add room inventory for a hotel', (tester) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeHotelRepository();
    await tester.pumpWidget(
      MaterialApp(home: AdminInventoryScreen(repository: repository)),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add category').first);
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Room category'),
      'Standard',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Price per night (INR)'),
      '2800',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Available units'),
      '5',
    );
    await tester.tap(find.text('Save room'));
    await tester.pumpAndSettle();

    expect(repository.savedRoom?.hotelId, 'hotel-1');
    expect(repository.savedRoom?.title, 'Standard');
    expect(repository.savedRoom?.price, 2800);
    expect(repository.savedRoom?.units, 5);
  });

  testWidgets('Admin can add starter rooms for hotels without rooms', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final repository = _FakeHotelRepository();
    await tester.pumpWidget(
      MaterialApp(home: AdminInventoryScreen(repository: repository)),
    );
    await tester.pumpAndSettle();

    expect(find.text('2 hotels have no room category'), findsOneWidget);
    await tester.tap(find.text('Add missing rooms'));
    await tester.pumpAndSettle();

    expect(repository.addStarterRoomsCalls, 1);
    expect(find.text('Added starter rooms for 2 hotels.'), findsOneWidget);
  });

  testWidgets('Home shows recommendations and resort listings', (tester) async {
    await tester.pumpWidget(_mainContainerApp());
    await tester.pumpAndSettle();

    expect(find.text('Recommended for You'), findsOneWidget);
    expect(find.text('Azure Vista Resort'), findsOneWidget);
    expect(find.text('Azure Haven Resort'), findsOneWidget);
  });

  testWidgets('Hotel room selection carries guests and dates to review', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_mainContainerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book Now').first);
    await tester.pumpAndSettle();

    expect(find.text('Select your room'), findsOneWidget);
    expect(find.text('Standard Room'), findsOneWidget);
    await tester.ensureVisible(find.text('SELECT'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SELECT'));
    await tester.pumpAndSettle();

    expect(find.text('Choose Your\nSanctuary'), findsOneWidget);
    await tester.tap(find.text('SELECT ROOM'));
    await tester.pumpAndSettle();

    expect(find.text('Review Booking'), findsOneWidget);
    expect(find.text('2 Adults, 0 Children · 2 nights'), findsOneWidget);
    expect(find.text('₹4800.00'), findsOneWidget);
  });

  testWidgets('Saved escapes require a signed-in account', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(_mainContainerApp());
    await tester.tap(find.text('Wishlist'));
    await tester.pumpAndSettle();

    expect(find.text('Sign in to see saved stays.'), findsOneWidget);
  });

  testWidgets('Destination filter route has a working back control', (
    tester,
  ) async {
    await tester.pumpWidget(_mainContainerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('City, Landmark, or Name'));
    await tester.pumpAndSettle();

    expect(find.text('Filters'), findsOneWidget);
    await tester.tap(find.text('Villa'));
    await tester.ensureVisible(find.text('SHOW RESULTS'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SHOW RESULTS'));
    await tester.pumpAndSettle();
    expect(find.text('Alpine Glass Loft'), findsAtLeastNWidgets(1));
    expect(find.text('Azure Vista Resort'), findsNothing);
    await tester.ensureVisible(find.text('Reset All'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Reset All'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(ListView), const Offset(0, -900));
    await tester.pumpAndSettle();
    expect(find.text('Azure Vista Resort'), findsAtLeastNWidgets(1));

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Recommended for You'), findsOneWidget);
    expect(find.text('Azure Vista Resort'), findsOneWidget);
  });
}

class _FakeHotelRepository implements HotelRepository {
  _FakeHotelRepository({List<Booking> initialBookings = const []})
    : _bookingList = [...initialBookings];

  Map<String, Object?>? addedHotel;
  RoomType? savedRoom;
  int seedDemoCatalogCalls = 0;
  int seedDemoBookingsCalls = 0;
  int addStarterRoomsCalls = 0;
  Booking? updatedBooking;
  final List<Booking> _bookingList;
  final List<RoomType> _roomList = [
    const RoomType(
      id: 'room-1',
      hotelId: 'hotel-1',
      hotelTitle: 'Azure Vista Resort',
      title: 'Standard Room',
      price: 2400,
      units: 3,
      description: 'Courtyard view · King bed',
    ),
  ];
  final List<Hotel> _hotelList = [
    const Hotel(
      id: 'hotel-1',
      title: 'Azure Vista Resort',
      location: 'Oia, Santorini • 200m to Beach',
      rating: 4.9,
      price: 4500,
      imageUrl: '',
    ),
    const Hotel(
      id: 'hotel-2',
      title: 'Alpine Glass Loft',
      location: 'Zermatt, Switzerland • Ski-in Access',
      rating: 4.8,
      price: 3200,
      imageUrl: '',
      propertyType: 'Villa',
    ),
    const Hotel(
      id: 'hotel-3',
      title: 'Azure Haven Resort',
      location: 'Male Atoll, Maldives • Overwater Bungalow',
      rating: 4.9,
      price: 8500,
      imageUrl: '',
    ),
  ];

  @override
  Stream<List<Hotel>> watchHotels() => Stream.value(_hotelList);

  @override
  Future<void> addHotel(Hotel hotel) async {
    addedHotel = hotel.toMap();
    _hotelList.add(hotel);
  }

  @override
  Future<void> updateHotel(Hotel hotel) async {}

  @override
  Future<void> deleteHotel(String id) async {}

  @override
  Future<int> seedDemoCatalog() async {
    seedDemoCatalogCalls++;
    return demoHotels.length + demoRooms.length;
  }

  @override
  Future<int> addStarterRoomsForHotelsWithoutRooms() async {
    addStarterRoomsCalls++;
    final hotelsWithRooms = _roomList.map((room) => room.hotelId).toSet();
    final missingHotels = _hotelList
        .where((hotel) => !hotelsWithRooms.contains(hotel.id))
        .toList();
    for (final hotel in missingHotels) {
      _roomList.add(
        RoomType(
          id: 'starter-${hotel.id}',
          hotelId: hotel.id,
          hotelTitle: hotel.title,
          title: 'Standard Room',
          price: hotel.price,
          units: 3,
        ),
      );
    }
    return missingHotels.length;
  }

  @override
  Stream<List<RoomType>> watchRooms({String? hotelId}) => Stream.value(
    _roomList
        .where((room) => hotelId == null || room.hotelId == hotelId)
        .toList(),
  );

  @override
  Future<void> saveRoom(RoomType room) async {
    savedRoom = room;
    _roomList.add(room);
  }

  @override
  Future<void> deleteRoom(String id) async {}

  @override
  Stream<List<Booking>> watchBookings({String? userId}) => Stream.value(
    _bookingList
        .where((booking) => userId == null || booking.userId == userId)
        .toList(),
  );

  @override
  Future<String> createBooking(Booking booking) async {
    _bookingList.add(booking.withId('booking-1'));
    return 'booking-1';
  }

  @override
  Future<int> seedDemoBookings() async {
    seedDemoBookingsCalls++;
    return 3;
  }

  @override
  Future<void> updateBooking(Booking booking) async {
    updatedBooking = booking;
  }

  @override
  Future<void> updateBookingStatus(String id, String status) async {
    final index = _bookingList.indexWhere((booking) => booking.id == id);
    if (index >= 0) {
      final booking = _bookingList[index];
      _bookingList[index] = Booking(
        id: booking.id,
        userId: booking.userId,
        guestName: booking.guestName,
        guestEmail: booking.guestEmail,
        hotelId: booking.hotelId,
        hotelTitle: booking.hotelTitle,
        hotelLocation: booking.hotelLocation,
        hotelImageUrl: booking.hotelImageUrl,
        roomId: booking.roomId,
        roomTitle: booking.roomTitle,
        checkIn: booking.checkIn,
        checkOut: booking.checkOut,
        adults: booking.adults,
        children: booking.children,
        total: booking.total,
        paymentMethod: booking.paymentMethod,
        status: status,
        createdAt: booking.createdAt,
      );
    }
  }

  @override
  Future<void> deleteBooking(String id) async {
    _bookingList.removeWhere((booking) => booking.id == id);
  }

  @override
  Stream<List<Review>> watchReviews({String? hotelId}) =>
      Stream.value(const []);

  @override
  Future<void> addReview(Review review) async {}

  @override
  Future<void> deleteReview(String id) async {}

  @override
  Stream<UserProfile?> watchProfile(String uid) => Stream.value(null);

  @override
  Future<void> saveProfile(UserProfile profile) async {}

  @override
  Stream<List<Hotel>> watchSavedHotels(String uid) => Stream.value(const []);

  @override
  Future<void> setHotelSaved(String uid, String hotelId, bool saved) async {}
}
