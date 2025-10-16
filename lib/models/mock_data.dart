import 'user.dart';
import 'event.dart';
import 'venue.dart';
import 'review.dart';
import 'ticket.dart';

class MockData {
  static List<User> users = [
    User(
      id: 'user-1',
      name: 'Jordan Smith',
      email: 'jordan@example.com',
      phone: '+1 (555) 100-0001',
      avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Jordan',
      createdAt: DateTime(2024, 1, 10),
      eventsAttended: ['evt-1', 'evt-2', 'evt-3', 'evt-4'],
      ticketIds: ['ticket-1', 'ticket-2', 'ticket-3', 'ticket-4'],
    ),
    User(
      id: 'user-2',
      name: 'Alex Chen',
      email: 'alex@example.com',
      phone: '+1 (555) 100-0002',
      avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Alex',
      createdAt: DateTime(2023, 11, 5),
      eventsAttended: ['evt-1'],
      ticketIds: ['ticket-5'],
    ),
    User(
      id: 'user-3',
      name: 'Sarah Johnson',
      email: 'sarah@example.com',
      phone: '+1 (555) 100-0003',
      avatar: 'https://api.dicebear.com/7.x/avataaars/svg?seed=Sarah',
      createdAt: DateTime(2024, 3, 15),
      eventsAttended: [],
      ticketIds: [],
    ),
  ];

  static List<Venue> venues = [
    Venue(
      id: 'ven-1',
      name: 'Tech Hub Convention Center',
      address: '123 Innovation Drive',
      city: 'San Francisco',
      country: 'USA',
      timezone: 'America/Los_Angeles',
      geoLat: 37.7749,
      geoLng: -122.4194,
      capacity: 500,
      images: [
        'https://images.unsplash.com/photo-1657673985908-949e0d79cb48?w=1080',
      ],
      amenities: [
        'WiFi',
        'Projectors',
        'Catering Available',
        'Parking',
        'Accessibility',
        'Live Streaming',
      ],
      contactEmail: 'events@techhub.com',
      contactPhone: '+1 (555) 123-4567',
      createdAt: DateTime(2024, 1, 15),
      updatedAt: DateTime(2025, 6, 10),
    ),
    Venue(
      id: 'ven-2',
      name: 'Creative Space Co-working',
      address: '456 Design Boulevard',
      city: 'Austin',
      country: 'USA',
      timezone: 'America/Chicago',
      geoLat: 30.2672,
      geoLng: -97.7431,
      capacity: 150,
      images: [
        'https://images.unsplash.com/photo-1653463173471-a8230f38b3f1?w=1080',
      ],
      amenities: [
        'WiFi',
        'Coffee Bar',
        'Breakout Rooms',
        'Whiteboards',
        'Natural Lighting',
      ],
      contactEmail: 'hello@creativespace.com',
      contactPhone: '+1 (555) 234-5678',
      createdAt: DateTime(2023, 8, 20),
      updatedAt: DateTime(2025, 5, 15),
    ),
    Venue(
      id: 'ven-3',
      name: 'Pacific Northwest Event Hall',
      address: '789 Conference Street',
      city: 'Seattle',
      country: 'USA',
      timezone: 'America/Los_Angeles',
      geoLat: 47.6062,
      geoLng: -122.3321,
      capacity: 300,
      images: [
        'https://images.unsplash.com/photo-1696766984569-a33d52748dba?w=1080',
      ],
      amenities: [
        'WiFi',
        'Audio System',
        'Stage',
        'Green Room',
        'Coat Check',
        'Bar Service',
      ],
      contactEmail: 'info@pnweventhall.com',
      contactPhone: '+1 (555) 345-6789',
      createdAt: DateTime(2023, 3, 10),
      updatedAt: DateTime(2025, 7, 1),
    ),
  ];

  static List<Event> events = [
    Event(
      id: 'evt-1',
      title: 'React Summit 2025',
      date: DateTime(2025, 10, 15),
      location: 'San Francisco, CA',
      latitude: 37.7749,
      longitude: -122.4194,
      description:
          'Annual conference for React developers featuring the latest in React ecosystem',
      organizerId: 'user-2',
      price: 299,
      category: EventCategory.conference,
      venueId: 'ven-1',
      imageUrl:
          'https://images.unsplash.com/photo-1657673985908-949e0d79cb48?w=1080',
    ),
    Event(
      id: 'evt-2',
      title: 'Design Systems Meetup',
      date: DateTime(2025, 9, 20),
      location: 'Austin, TX',
      latitude: 30.2672,
      longitude: -97.7431,
      description:
          'Monthly meetup for design system enthusiasts to share best practices',
      organizerId: 'user-3',
      price: 0,
      category: EventCategory.meetup,
      venueId: 'ven-2',
      imageUrl:
          'https://images.unsplash.com/photo-1653463173471-a8230f38b3f1?w=1080',
    ),
    Event(
      id: 'evt-3',
      title: 'TypeScript Workshop',
      date: DateTime(2025, 8, 10),
      location: 'Seattle, WA',
      latitude: 47.6062,
      longitude: -122.3321,
      description:
          'Hands-on workshop covering advanced TypeScript patterns and best practices',
      organizerId: 'user-2',
      price: 149,
      category: EventCategory.workshop,
      venueId: 'ven-3',
      imageUrl:
          'https://images.unsplash.com/photo-1562939651-9359f291c988?w=1080',
    ),
    Event(
      id: 'evt-4',
      title: 'Summer Music Festival',
      date: DateTime(2025, 11, 1),
      location: 'Los Angeles, CA',
      latitude: 34.0522,
      longitude: -118.2437,
      description:
          'Three-day outdoor music festival featuring top artists from around the world',
      organizerId: 'user-3',
      price: 199,
      category: EventCategory.concert,
      imageUrl:
          'https://images.unsplash.com/photo-1656283384093-1e227e621fad?w=1080',
    ),
    Event(
      id: 'evt-5',
      title: 'AI Hackathon 2025',
      date: DateTime(2025, 12, 5),
      location: 'Boston, MA',
      latitude: 42.3601,
      longitude: -71.0589,
      description:
          '48-hour hackathon focused on building innovative AI applications',
      organizerId: 'user-2',
      price: 50,
      category: EventCategory.hackathon,
      imageUrl:
          'https://images.unsplash.com/photo-1638029202288-451a89e0d55f?w=1080',
    ),
    Event(
      id: 'evt-6',
      title: 'Championship Finals',
      date: DateTime(2025, 10, 25),
      location: 'Chicago, IL',
      latitude: 41.8781,
      longitude: -87.6298,
      description: 'Watch the championship finals live with thousands of fans',
      organizerId: 'user-3',
      price: 85,
      category: EventCategory.sports,
      imageUrl:
          'https://images.unsplash.com/photo-1565483276060-e6730c0cc6a1?w=1080',
    ),
  ];

  static List<Ticket> tickets = [
    Ticket(
      id: 'ticket-1',
      eventId: 'evt-1',
      userId: 'user-1',
      price: 299,
      status: TicketStatus.paid,
      paymentMethod: PaymentMethod.stripe,
      purchasedAt: DateTime(2025, 9, 1),
      qrCode: 'QR-EVT1-USER1-2025',
    ),
    Ticket(
      id: 'ticket-2',
      eventId: 'evt-2',
      userId: 'user-1',
      price: 0,
      status: TicketStatus.paid,
      paymentMethod: PaymentMethod.other,
      purchasedAt: DateTime(2025, 8, 15),
      qrCode: 'QR-EVT2-USER1-2025',
    ),
    Ticket(
      id: 'ticket-3',
      eventId: 'evt-3',
      userId: 'user-1',
      price: 149,
      status: TicketStatus.paid,
      paymentMethod: PaymentMethod.paypal,
      purchasedAt: DateTime(2025, 7, 20),
      qrCode: 'QR-EVT3-USER1-2025',
    ),
    Ticket(
      id: 'ticket-4',
      eventId: 'evt-4',
      userId: 'user-1',
      price: 199,
      status: TicketStatus.paid,
      paymentMethod: PaymentMethod.stripe,
      purchasedAt: DateTime(2025, 10, 1),
      qrCode: 'QR-EVT4-USER1-2025',
    ),
    Ticket(
      id: 'ticket-5',
      eventId: 'evt-1',
      userId: 'user-2',
      price: 299,
      status: TicketStatus.paid,
      paymentMethod: PaymentMethod.stripe,
      purchasedAt: DateTime(2025, 8, 28),
      qrCode: 'QR-EVT1-USER2-2025',
    ),
  ];

  static List<Review> reviews = [
    Review(
      id: 'rev-1',
      eventId: 'evt-1',
      attendeeId: 'user-2',
      rating: 5,
      comment:
          'Absolutely fantastic event! The speakers were top-notch and I learned so much about the latest React features.',
      createdAt: DateTime(2025, 10, 5),
    ),
    Review(
      id: 'rev-2',
      eventId: 'evt-1',
      attendeeId: 'user-3',
      rating: 4,
      comment:
          'Great content overall, but the venue was a bit crowded. Would still recommend!',
      createdAt: DateTime(2025, 10, 6),
    ),
    Review(
      id: 'rev-3',
      eventId: 'evt-2',
      attendeeId: 'user-1',
      rating: 5,
      comment:
          'Perfect intimate setting for deep discussions about design systems.',
      createdAt: DateTime(2025, 9, 22),
    ),
  ];

  static List<Payment> payments = [
    Payment(
      id: 'pay-1',
      ticketId: 'ticket-1',
      transactionId: 'TXN-STRIPE-001',
      amount: 299,
      currency: 'USD',
      paymentDate: DateTime(2025, 9, 1),
      paymentStatus: 'completed',
    ),
    Payment(
      id: 'pay-2',
      ticketId: 'ticket-2',
      transactionId: 'TXN-FREE-001',
      amount: 0,
      currency: 'USD',
      paymentDate: DateTime(2025, 8, 15),
      paymentStatus: 'completed',
    ),
    Payment(
      id: 'pay-3',
      ticketId: 'ticket-3',
      transactionId: 'TXN-PAYPAL-001',
      amount: 149,
      currency: 'USD',
      paymentDate: DateTime(2025, 7, 20),
      paymentStatus: 'completed',
    ),
    Payment(
      id: 'pay-4',
      ticketId: 'ticket-4',
      transactionId: 'TXN-STRIPE-002',
      amount: 199,
      currency: 'USD',
      paymentDate: DateTime(2025, 10, 1),
      paymentStatus: 'completed',
    ),
    Payment(
      id: 'pay-5',
      ticketId: 'ticket-5',
      transactionId: 'TXN-STRIPE-003',
      amount: 299,
      currency: 'USD',
      paymentDate: DateTime(2025, 8, 28),
      paymentStatus: 'completed',
    ),
  ];
}

