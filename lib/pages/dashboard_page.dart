import 'package:flutter/material.dart';

// Dashboard page. StatefulWidget because the selected dates and guest
// count change while the user interacts with the page.
class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Booking state, with default values: check-in tomorrow, check-out in
  // 3 days, 2 guests.
  DateTime _checkInDate = DateTime.now().add(const Duration(days: 1));
  DateTime _checkOutDate = DateTime.now().add(const Duration(days: 3));
  int _guests = 2;

  // Converts a DateTime into readable text, e.g. "5 Dec 2026".
  // months[date.month - 1] because month numbers start at 1 but lists start at 0.
  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  // Opens the Date Picker dialog. One method serves both buttons:
  // isCheckIn = true for check-in, false for check-out.
  Future<void> _selectDate({required bool isCheckIn}) async {
    final initialDate = isCheckIn ? _checkInDate : _checkOutDate;

    // Earliest selectable date: today for check-in, and the day after
    // check-in for check-out (so check-out can't come before check-in).
    final firstDate = isCheckIn
        ? DateTime.now()
        : _checkInDate.add(const Duration(days: 1));

    // showDatePicker is the required "Date Picker" widget. await pauses until
    // the user picks a date or cancels (picked is null on cancel).
    final picked = await showDatePicker(
      context: context,
      // initialDate must not be earlier than firstDate, or Flutter throws
      // an error, so we clamp it here.
      initialDate: initialDate.isBefore(firstDate) ? firstDate : initialDate,
      firstDate: firstDate,
      lastDate: DateTime.now().add(const Duration(days: 365)), // Up to 1 year ahead
    );

    // Only update if the user actually picked a date (didn't cancel)
    if (picked != null) {
      setState(() {
        if (isCheckIn) {
          _checkInDate = picked;
          // If the new check-in is on/after the current check-out,
          // push check-out to the next day to keep the dates valid.
          if (!_checkOutDate.isAfter(_checkInDate)) {
            _checkOutDate = _checkInDate.add(const Duration(days: 1));
          }
        } else {
          _checkOutDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // Shortcut to the app theme defined in main.dart.
    final theme = Theme.of(context);

    // Number of nights = gap between check-in and check-out.
    final nights = _checkOutDate.difference(_checkInDate).inDays;

    return Scaffold(
      // Top bar: hotel name plus two action icons
      appBar: AppBar(
        title: const Text(
          'Hera Palace Hotel',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          // Shortcut to the Room List page (back button returns here)
          IconButton(
            tooltip: 'Browse Rooms',
            icon: const Icon(Icons.bedroom_parent_outlined),
            onPressed: () => Navigator.pushNamed(context, '/rooms'),
          ),
          // Logout returns to Login and removes the dashboard from the stack
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
          ),
        ],
      ),

      // Scrollable so the content never overflows on small screens
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- Welcome Header ----------
            // Avatar with initials, then greeting and hotel info
            Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: theme.colorScheme.secondary,
                  child: const Text(
                    'RR',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Expanded lets the text use the remaining width and wrap
                // instead of overflowing
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome back, Reselda!',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Kuching Waterfront, Sarawak • 5-Star Resort',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ---------- Hero Hotel Banner ----------
            // ClipRRect rounds the corners of everything inside it.
            // Stack layers: photo, gradient, rating badge, text.
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  // Layer 1: hotel photo, with a plain blue fallback if offline
                  Image.network(
                    'https://images.unsplash.com/photo-1542314831-068cd1dbfeeb?auto=format&fit=crop&w=1000&q=80',
                    height: 210,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 210,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  // Layer 2: dark gradient so the white text stays readable
                  Container(
                    height: 210,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.1),
                          Colors.black.withValues(alpha: 0.75),
                        ],
                      ),
                    ),
                  ),
                  // Layer 3: rating badge pinned to the top-right corner
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min, // Shrink to fit content
                        children: [
                          Icon(Icons.star, color: Color(0xFFF472B6), size: 16),
                          SizedBox(width: 4),
                          Text(
                            '4.9 (1,280 reviews)',
                            style: TextStyle(color: Colors.white, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  // Layer 4: banner title and tagline pinned to the bottom
                  const Positioned(
                    bottom: 16,
                    left: 16,
                    right: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Skyline & Riverfront Retreat',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Infinity sky pool, blossom lounge, and panoramic suites.',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // ---------- Date Picker Booking Card ----------
            Card(
              elevation: 2,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Card title on the left, night counter chip on the right
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Plan Your Stay',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        // Chip styled by chipTheme in main.dart.
                        // Handles singular/plural: "1 Night" vs "2 Nights".
                        Chip(
                          label: Text(
                              '$nights ${nights == 1 ? 'Night' : 'Nights'}'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Check-in and check-out boxes side by side.
                    // Each box is tappable and opens the Date Picker.
                    Row(
                      children: [
                        // --- Check-In box ---
                        Expanded(
                          child: InkWell(
                            // InkWell adds the tap ripple effect
                            onTap: () => _selectDate(isCheckIn: true),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: theme.colorScheme.primary
                                        .withValues(alpha: 0.3)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today,
                                          size: 16,
                                          color: theme.colorScheme.secondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Check-In',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  // Shows the currently selected check-in date
                                  Text(
                                    _formatDate(_checkInDate),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // --- Check-Out box (same layout, isCheckIn: false) ---
                        Expanded(
                          child: InkWell(
                            onTap: () => _selectDate(isCheckIn: false),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                border: Border.all(
                                    color: theme.colorScheme.primary
                                        .withValues(alpha: 0.3)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.event_available,
                                          size: 16,
                                          color: theme.colorScheme.secondary),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Check-Out',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _formatDate(_checkOutDate),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Guest counter: label on the left, - count + on the right
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Guests',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                        Row(
                          children: [
                            // Minus button. A null onPressed disables it
                            // (minimum 1 guest).
                            IconButton(
                              onPressed: _guests > 1
                                  ? () => setState(() => _guests--)
                                  : null,
                              icon: Icon(Icons.remove_circle_outline,
                                  color: theme.colorScheme.primary),
                            ),
                            Text(
                              '$_guests Adults',
                              style:
                              const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            // Plus button, disabled at the maximum of 6 guests
                            IconButton(
                              onPressed: _guests < 6
                                  ? () => setState(() => _guests++)
                                  : null,
                              icon: Icon(Icons.add_circle_outline,
                                  color: theme.colorScheme.secondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Main call-to-action: go to the Room List page
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, '/rooms');
                      },
                      icon: const Icon(Icons.search),
                      label: const Text('Explore Available Rooms'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ---------- Hotel Highlights Section ----------
            Text(
              'Hotel Highlights',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            // Three equal-width cards built with the helper method below
            Row(
              children: [
                _buildHighlightCard(
                    context, Icons.pool, 'Hera Oasis Pool', 'Level 18'),
                const SizedBox(width: 10),
                _buildHighlightCard(
                    context, Icons.spa, 'Hera Relaxing Spa', 'Open 9AM–10PM'),
                const SizedBox(width: 10),
                _buildHighlightCard(context, Icons.restaurant,
                    'Hera Royal Dining', 'Halal & Fine'),
              ],
            ),
          ],
        ),
      ),

      // ---------- Bottom Navigation Bar ----------
      // currentIndex: 0 highlights "Dashboard" because we're on this page.
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: theme.colorScheme.secondary,
        unselectedItemColor: theme.colorScheme.primary,
        backgroundColor: Colors.white,
        // index 0 = Dashboard (already here), 1 = Rooms, 2 = Account
        onTap: (index) {
          if (index == 1) {
            Navigator.pushNamed(context, '/rooms');
          } else if (index == 2) {
            Navigator.pushReplacementNamed(context, '/login');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard_rounded),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bed_rounded),
            label: 'Rooms',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: 'Account',
          ),
        ],
      ),
    );
  }

  // Reusable helper that builds one highlight card (icon, title, subtitle).
  // Writing it once avoids repeating the same layout three times.
  Widget _buildHighlightCard(
      BuildContext context, IconData icon, String title, String subtitle) {
    final theme = Theme.of(context);
    // Expanded makes each card take an equal share of the Row's width
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: theme.colorScheme.primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Icon(icon, color: theme.colorScheme.primary, size: 28),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}