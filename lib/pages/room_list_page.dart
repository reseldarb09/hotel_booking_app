import 'package:flutter/material.dart';

// Data model for one hotel room. A plain class holds all the info for a
// room so the UI can be built from a list of these objects.
class HotelRoom {
  final String name;
  final String type;               // Standard / Deluxe / Suite
  final double price;              // Price per night in RM
  final String imageUrl;
  final String shortDesc;          // One-line summary
  final String detailedInfo;       // Longer description shown when expanded
  final List<String> includedFacilities;
  bool isExpanded;                 // Not final: ExpansionPanel needs to toggle it

  HotelRoom({
    required this.name,
    required this.type,
    required this.price,
    required this.imageUrl,
    required this.shortDesc,
    required this.detailedInfo,
    required this.includedFacilities,
    this.isExpanded = false, // Panels start collapsed unless told otherwise
  });
}

// Room List page. StatefulWidget because the slider, radio buttons,
// checkboxes and expansion panels all change state.
class RoomListPage extends StatefulWidget {
  const RoomListPage({super.key});

  @override
  State<RoomListPage> createState() => _RoomListPageState();
}

class _RoomListPageState extends State<RoomListPage> {
  // 1. Slider state: the maximum price the user is willing to pay per night
  double _maxPrice = 650;

  // 2. Radio Button state: which room type is selected.
  // Only one value can be selected at a time (that's what makes it a radio group).
  String _selectedRoomType = 'All';
  final List<String> _roomTypes = ['All', 'Standard', 'Deluxe', 'Suite'];

  // 3. Checkbox state: each facility maps to true (ticked) or false.
  // A Map keeps the label and its state together.
  final Map<String, bool> _facilities = {
    'Wi-Fi': true,
    'Breakfast': false,
    'Parking': false,
    'Swimming Pool': true,
  };

  // 4. Room data used by the Expansion Panel list (sample data, no database)
  final List<HotelRoom> _rooms = [
    HotelRoom(
      name: 'Standard Sky View Room',
      type: 'Standard',
      price: 220,
      imageUrl:
      'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?auto=format&fit=crop&w=800&q=80',
      shortDesc: 'Cozy 28 sqm room with queen bed and city skyline view.',
      detailedInfo:
      'Equipped with a plush Queen-size orthopedic bed, 50-inch Smart TV, rain shower, work desk, and soundproof windows. Ideal for solo travelers or couples.',
      includedFacilities: ['Wi-Fi', 'Parking'],
      isExpanded: true, // Expanded initially so screenshot shows ExpansionPanel
    ),
    HotelRoom(
      name: 'Deluxe Palace Riverfront',
      type: 'Deluxe',
      price: 380,
      imageUrl:
      'https://images.unsplash.com/photo-1590490360182-c33d57733427?auto=format&fit=crop&w=800&q=80',
      shortDesc: 'Spacious 40 sqm room with private balcony facing the river.',
      detailedInfo:
      'Features a King-size bed, private riverfront balcony, Nespresso coffee machine, deep soaking bathtub, and complimentary access to the Level 18 sky pool.',
      includedFacilities: ['Wi-Fi', 'Breakfast', 'Swimming Pool'],
    ),
    HotelRoom(
      name: 'Hera Imperial Suite',
      type: 'Suite',
      price: 580,
      imageUrl:
      'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=800&q=80',
      shortDesc: 'Luxury 68 sqm suite with separate lounge and club access.',
      detailedInfo:
      'Includes separate living and dining areas, panoramic floor-to-ceiling windows, Executive Lounge access, valet parking, buffet breakfast for two, and priority spa booking.',
      includedFacilities: ['Wi-Fi', 'Breakfast', 'Parking', 'Swimming Pool'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Shortcut to the app theme defined in main.dart.
    final theme = Theme.of(context);

    // Apply the slider and radio selections to the room list.
    // .where() keeps only rooms that pass BOTH checks. It is recalculated
    // on every rebuild, so the list updates as soon as a filter changes.
    final filteredRooms = _rooms.where((room) {
      final matchesPrice = room.price <= _maxPrice;
      final matchesType =
          _selectedRoomType == 'All' || room.type == _selectedRoomType;
      return matchesPrice && matchesType;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Select Your Room',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      // Scrollable so the filters and room list fit on any screen size
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- FILTER CARD: Slider, Radio Buttons, Checkboxes ----------
            Card(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. SLIDER: Room Price Preference
                    // Label on the left, live price value on the right
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Max Price Per Night',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'RM ${_maxPrice.round()}',
                          style: TextStyle(
                            color: theme.colorScheme.secondary,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _maxPrice,
                      min: 150,
                      max: 700,
                      // (700 - 150) / 11 = steps of RM 50
                      divisions: 11,
                      // Bubble shown above the thumb while dragging
                      label: 'RM ${_maxPrice.round()}',
                      // setState rebuilds the page, which re-runs the filter
                      onChanged: (value) {
                        setState(() => _maxPrice = value);
                      },
                    ),
                    const Divider(height: 20),

                    // 2. RADIO BUTTONS: Room Type Selection
                    Text(
                      'Room Type',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Wrap moves radios to the next line if there isn't enough width
                    Wrap(
                      spacing: 4,
                      // Builds one radio + label for each entry in _roomTypes
                      children: _roomTypes.map((type) {
                        return Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Radio<String>(
                              value: type,                    // This button's value
                              groupValue: _selectedRoomType,  // Currently selected value
                              // The button is selected when value == groupValue
                              onChanged: (value) {
                                if (value != null) {
                                  setState(() => _selectedRoomType = value);
                                }
                              },
                            ),
                            // Tapping the label also selects the radio
                            GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedRoomType = type),
                              child: Text(type),
                            ),
                            const SizedBox(width: 8),
                          ],
                        );
                      }).toList(),
                    ),
                    const Divider(height: 20),

                    // 3. CHECKBOXES: Additional Facilities
                    Text(
                      'Additional Facilities & Services',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    // 2-column grid of checkboxes.
                    // shrinkWrap + NeverScrollableScrollPhysics let the grid sit
                    // inside the page's scroll view without scrolling on its own.
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 3.6, // Wide, short cells
                      // One checkbox per facility in the map
                      children: _facilities.keys.map((facility) {
                        return CheckboxListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          // Checkbox on the left of the label
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            facility,
                            style: const TextStyle(fontSize: 13),
                          ),
                          value: _facilities[facility], // Ticked or not
                          onChanged: (checked) {
                            setState(() {
                              // checked can be null, so fall back to false
                              _facilities[facility] = checked ?? false;
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ---------- ROOM LIST HEADER ----------
            // Shows how many rooms match the current filters
            Text(
              'Available Rooms (${filteredRooms.length})',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            // ---------- 4. EXPANSION PANEL LIST FOR ROOMS ----------
            // If the filters match nothing, show a friendly message instead
            if (filteredRooms.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text('No rooms match your selected price or type.'),
                ),
              )
            else
              ExpansionPanelList(
                elevation: 2,
                expandedHeaderPadding: EdgeInsets.zero,
                // Called when the user taps a panel. index = which panel.
                // Updates that room's isExpanded flag, and the rebuild
                // then opens or closes the panel.
                expansionCallback: (int index, bool isExpanded) {
                  setState(() {
                    filteredRooms[index].isExpanded = isExpanded;
                  });
                },
                // Builds one ExpansionPanel for each filtered room
                children: filteredRooms.map<ExpansionPanel>((HotelRoom room) {
                  return ExpansionPanel(
                    backgroundColor: Colors.white,
                    canTapOnHeader: true, // Tapping anywhere on the header toggles it
                    isExpanded: room.isExpanded,

                    // HEADER: always visible (image, type badge, name, price)
                    headerBuilder: (BuildContext context, bool isExpanded) {
                      return Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            // Room thumbnail with rounded corners and an
                            // offline fallback (grey box with a bed icon)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                room.imageUrl,
                                width: 84,
                                height: 84,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  width: 84,
                                  height: 84,
                                  color: Colors.grey.shade300,
                                  child: const Icon(Icons.bed),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            // Expanded lets the text use the remaining width
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Small pink badge showing the room type
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.secondary
                                          .withValues(alpha: 0.15),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      room.type.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: theme.colorScheme.secondary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Room name
                                  Text(
                                    room.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  // Price per night (no decimals)
                                  Text(
                                    'RM ${room.price.toStringAsFixed(0)} / night',
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },

                    // BODY: only visible when the panel is expanded
                    body: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Divider(),
                          // Short description (bold)
                          Text(
                            room.shortDesc,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          // Detailed description (grey, smaller)
                          Text(
                            room.detailedInfo,
                            style: TextStyle(
                              color: Colors.grey.shade700,
                              fontSize: 13,
                              height: 1.4, // Line spacing
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Facilities shown as chips (styled by chipTheme in main.dart).
                          // Wrap moves chips to the next line when they run out of space.
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: room.includedFacilities
                                .map(
                                  (f) => Chip(
                                label: Text(f,
                                    style: const TextStyle(fontSize: 11)),
                                visualDensity: VisualDensity.compact,
                              ),
                            )
                                .toList(),
                          ),
                          const SizedBox(height: 12),
                          // Select button. UI only, so it shows a SnackBar
                          // instead of making a real booking.
                          ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('Selected: ${room.name}'),
                                ),
                              );
                            },
                            child: const Text('Select Room'),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}