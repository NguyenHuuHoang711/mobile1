import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../services/trip_service.dart';

class CreateNewTripScreen extends StatefulWidget {
  const CreateNewTripScreen({super.key});

  @override
  State<CreateNewTripScreen> createState() => _CreateNewTripScreenState();
}

class _CreateNewTripScreenState extends State<CreateNewTripScreen> {
  int _travelerCount = 1;
  bool _isSaving = false;

  // Form controllers
  late TextEditingController _locationController;
  late TextEditingController _dateController;
  late TextEditingController _startTimeController;
  late TextEditingController _endTimeController;
  late TextEditingController _feeController;
  late TextEditingController _languageController;
  late TextEditingController _titleController;

  @override
  void initState() {
    super.initState();
    _locationController = TextEditingController();
    _dateController = TextEditingController();
    _startTimeController = TextEditingController();
    _endTimeController = TextEditingController();
    _feeController = TextEditingController();
    _languageController = TextEditingController();
    _titleController = TextEditingController();
  }

  @override
  void dispose() {
    _locationController.dispose();
    _dateController.dispose();
    _startTimeController.dispose();
    _endTimeController.dispose();
    _feeController.dispose();
    _languageController.dispose();
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _handleCreateTrip() async {
    final tripService = Provider.of<TripService>(context, listen: false);

    final selectedAttractions = _attractions
        .where((attr) => attr['selected'] == true)
        .map((attr) => attr['name'] as String)
        .toList();

    final title = _titleController.text.trim();
    final location = _locationController.text.trim();
    final rawDate = _dateController.text.trim();
    final rawStartTime = _startTimeController.text.trim();
    final rawEndTime = _endTimeController.text.trim();
    final feeValue = double.tryParse(_feeController.text) ?? 0.0;
    final language = _languageController.text.trim();
    final date = _normalizeDate(rawDate);
    final startTime = _normalizeTime(rawStartTime);
    final endTime = _normalizeTime(rawEndTime);

    if (title.isEmpty ||
        location.isEmpty ||
        date.isEmpty ||
        startTime.isEmpty ||
        endTime.isEmpty ||
        language.isEmpty ||
        selectedAttractions.isEmpty) {
      final errorMessage = title.isEmpty || location.isEmpty
          ? 'Please fill in the trip title and location.'
          : date.isEmpty
          ? 'Please enter a valid date in YYYY-MM-DD format.'
          : startTime.isEmpty || endTime.isEmpty
          ? 'Please enter valid times in HH:mm or HH:mm:ss format.'
          : selectedAttractions.isEmpty
          ? 'Please select at least one attraction.'
          : 'Please complete all trip fields.';

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
      return;
    }

    final body = {
      'title': title,
      'location': location,
      'date': date,
      'start_time': startTime,
      'end_time': endTime,
      'traveler_count': _travelerCount,
      'fee': feeValue,
      'language': language,
      'attractions': selectedAttractions,
    };

    setState(() => _isSaving = true);

    try {
      debugPrint('========== CREATE TRIP REQUEST ==========');
      debugPrint(body.toString());

      final trip = await tripService.createTrip(
        title: body['title'] as String,
        location: body['location'] as String,
        date: body['date'] as String,
        startTime: body['start_time'] as String,
        endTime: body['end_time'] as String,
        travelerCount: body['traveler_count'] as int,
        fee: body['fee'] as double,
        language: body['language'] as String,
        attractions: body['attractions'] as List<String>,
      );

      debugPrint('========== CREATE TRIP RESPONSE ==========');
      debugPrint(trip.toJson().toString());

      setState(() => _isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip created successfully')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('========== CREATE TRIP ERROR ==========');
      debugPrint(e.toString());

      setState(() => _isSaving = false);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
      }
    }
  }

  String _normalizeDate(String value) {
    if (value.isEmpty) return '';

    // Accepts yyyy-MM-dd, MM/dd/yyyy, dd/MM/yyyy
    String normalized = value;

    if (value.contains('/')) {
      final parts = value.split('/');
      if (parts.length == 3) {
        // guess mm/dd/yyyy or dd/MM/yyyy by first part length
        if (parts[0].length == 4) {
          normalized = value;
        } else {
          final month = parts[0].padLeft(2, '0');
          final day = parts[1].padLeft(2, '0');
          final year = parts[2];
          normalized = '$year-$month-$day';
        }
      }
    } else if (value.contains('.')) {
      final parts = value.split('.');
      if (parts.length == 3) {
        final month = parts[0].padLeft(2, '0');
        final day = parts[1].padLeft(2, '0');
        final year = parts[2];
        normalized = '$year-$month-$day';
      }
    }

    final parsed = DateTime.tryParse(normalized);
    return parsed != null
        ? '${parsed.year.toString().padLeft(4, '0')}-${parsed.month.toString().padLeft(2, '0')}-${parsed.day.toString().padLeft(2, '0')}'
        : '';
  }

  String _normalizeTime(String value) {
    if (value.isEmpty) return '';

    final cleaned = value.replaceAll(RegExp(r'\s+'), '');
    final parts = cleaned.split(':');
    if (parts.length < 2 || parts.length > 3) return '';

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    final second = parts.length == 3 ? int.tryParse(parts[2]) : 0;
    if (hour == null || minute == null || second == null) return '';
    if (hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59 ||
        second < 0 ||
        second > 59)
      return '';

    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}:${second.toString().padLeft(2, '0')}';
  }

  // Danh sách giả lập cho phần Attractions
  final List<Map<String, dynamic>> _attractions = [
    {
      'name': 'Dragon Bridge',
      'img':
          'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?auto=format&fit=crop&q=80&w=400',
      'selected': true,
    },
    {
      'name': 'Cham Museum',
      'img':
          'https://images.unsplash.com/photo-1542314831-c6a4d14b83cc?auto=format&fit=crop&q=80&w=400',
      'selected': false,
    },
    {
      'name': 'My Khe Beach',
      'img':
          'https://images.unsplash.com/photo-1552465011-b4e21bf6e79a?auto=format&fit=crop&q=80&w=400',
      'selected': true,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: textColor, size: 28),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Create New Trip',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabeledTextField(
              label: 'Where you want to explore',
              hint: 'Danang, Vietnam',
              icon: Icons.location_on_outlined,
              controller: _locationController,
            ),
            const SizedBox(height: 20),

            _buildLabeledTextField(
              label: 'Date',
              hint: 'mm/dd/yy',
              icon: Icons.calendar_today_outlined,
              controller: _dateController,
            ),
            const SizedBox(height: 20),

            // Time Row (From - To)
            const Text(
              'Time',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: textColor,
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _buildTextFieldOnly(
                    hint: 'From',
                    icon: Icons.access_time,
                    controller: _startTimeController,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _buildTextFieldOnly(
                    hint: 'To',
                    icon: Icons.access_time,
                    controller: _endTimeController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 25),

            // Number of travelers
            const Text(
              'Number of travelers',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: textColor,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                _buildCounterButton(Icons.arrow_drop_down, () {
                  if (_travelerCount > 1) setState(() => _travelerCount--);
                }),
                Container(
                  width: 50,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: Colors.grey, width: 1),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Text(
                      '$_travelerCount',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                ),
                _buildCounterButton(Icons.arrow_drop_up, () {
                  setState(() => _travelerCount++);
                }),
              ],
            ),
            const SizedBox(height: 25),

            // Fee
            const Text(
              'Fee',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: textColor,
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _buildTextFieldOnly(
                    hint: 'Fee',
                    icon: Icons.monetization_on_outlined,
                    controller: _feeController,
                  ),
                ),
                const SizedBox(width: 15),
                const Padding(
                  padding: EdgeInsets.only(bottom: 8.0),
                  child: Text(
                    '(\$/hour)',
                    style: TextStyle(color: textColor, fontSize: 14),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Guide's Language
            _buildLabeledTextField(
              label: "Guide's Language",
              hint: 'Korean, English',
              icon: Icons.public,
              controller: _languageController,
            ),
            const SizedBox(height: 25),

            // Attractions Grid
            const Text(
              'Attractions',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: textColor,
              ),
            ),
            const SizedBox(height: 15),
            _buildAttractionsGrid(),
            const SizedBox(height: 30),
          ],
        ),
      ),
      // Nút DONE cố định ở dưới
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _handleCreateTrip,
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: Text(
                _isSaving ? 'SAVING...' : 'DONE',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Helper 1: Label + TextField có gạch dưới
  Widget _buildLabeledTextField({
    required String label,
    required String hint,
    required IconData icon,
    TextEditingController? controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: textColor,
          ),
        ),
        _buildTextFieldOnly(hint: hint, icon: icon, controller: controller),
      ],
    );
  }

  // Helper 2: Chỉ vẽ TextField có gạch dưới
  Widget _buildTextFieldOnly({
    required String hint,
    required IconData icon,
    TextEditingController? controller,
  }) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: textColor),
        prefixIcon: Icon(icon, color: hintColor, size: 20),
        prefixIconConstraints: const BoxConstraints(minWidth: 30, minHeight: 0),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Colors.grey, width: 0.5),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: primaryColor, width: 2),
        ),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 10),
      ),
    );
  }

  // Helper 3: Nút tăng giảm số lượng
  Widget _buildCounterButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Icon(icon, color: primaryColor, size: 24),
      ),
    );
  }

  // Helper 4: Lưới Attractions
  Widget _buildAttractionsGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 1.5, // Tỉ lệ khung hình chữ nhật ngang
      ),
      itemCount: _attractions.length + 1, // +1 cho nút Add New
      itemBuilder: (context, index) {
        if (index == 0) {
          // Nút Add New
          return GestureDetector(
            onTap: () {},
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(Icons.add, color: primaryColor),
                  SizedBox(height: 5),
                  Text(
                    'Add New',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // Các thẻ Attraction
        final attr = _attractions[index - 1];
        return GestureDetector(
          onTap: () {
            setState(() {
              attr['selected'] = !attr['selected'];
            });
          },
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    attr['img'],
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: Colors.grey.shade200,
                      child: const Center(
                        child: Icon(
                          Icons.broken_image,
                          size: 40,
                          color: Colors.black26,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.7),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  left: 10,
                  right: 10,
                  child: Text(
                    attr['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: attr['selected']
                          ? primaryColor
                          : Colors.black.withOpacity(0.3),
                    ),
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.check,
                      size: 14,
                      color: attr['selected'] ? Colors.white : Colors.white54,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
