import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../services/trip_service.dart';
import '../models/index.dart';

class TripDetailScreen extends StatefulWidget {
  final String tripId;

  const TripDetailScreen({super.key, required this.tripId});

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  Trip? _trip;
  bool _isLoading = true;
  String? _error;
  bool _isFinishing = false;

  @override
  void initState() {
    super.initState();
    _fetchTripDetails();
  }

  Future<void> _fetchTripDetails() async {
    final tripService = Provider.of<TripService>(context, listen: false);

    try {
      debugPrint('========== FETCH TRIP DETAIL ==========');
      final trip = await tripService.getTripById(widget.tripId);
      debugPrint(trip.toJson().toString());

      debugPrint('========== FETCH OFFERS ==========');
      debugPrint('Getting offers for trip: ${widget.tripId}');

      setState(() {
        _trip = trip;
        _isLoading = false;
        _error = null;
      });
    } catch (e) {
      debugPrint('========== TRIP DETAIL ERROR ==========');
      debugPrint(e.toString());
      setState(() {
        _isLoading = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _handleMarkFinished() async {
    setState(() => _isFinishing = true);

    try {
      debugPrint('========== MARK FINISHED ==========');
      debugPrint('Marking trip ${widget.tripId} as finished');

      setState(() => _isFinishing = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Trip marked as finished')),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      debugPrint('========== TRIP DETAIL ERROR ==========');
      debugPrint(e.toString());

      setState(() => _isFinishing = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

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
          'Trip Detail',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Text(
                    'Error: $_error',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderImage(),
                      const SizedBox(height: 30),
                      _buildInfoRow('Date', _trip?.date ?? 'N/A'),
                      _buildInfoRow(
                        'Time',
                        '${_trip?.startTime ?? ''} - ${_trip?.endTime ?? ''}',
                      ),
                      _buildInfoRow(
                        'Guide',
                        _trip?.guide?.firstName ?? 'N/A',
                        isGuide: true,
                      ),
                      _buildInfoRow(
                        'Number of Travelers',
                        '${_trip?.travelerCount ?? 0}',
                      ),
                      const SizedBox(height: 10),
                      if (_trip?.attractions.isNotEmpty ?? false)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Attractions',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: [
                                for (var attraction in _trip!.attractions)
                                  _buildAttractionChip(attraction),
                              ],
                            ),
                          ],
                        ),
                      const SizedBox(height: 40),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Fee',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          Text(
                            '\$${_trip?.fee ?? '0.00'}',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: primaryColor,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                      _buildMarkFinishedButton(),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderImage() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.network(
            'https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?auto=format&fit=crop&q=80&w=800',
            height: 180,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        Positioned(
          bottom: 12,
          left: 12,
          child: Row(
            children: [
              const Icon(Icons.location_on, color: Colors.white, size: 18),
              const SizedBox(width: 4),
              Text(
                _trip?.location ?? 'N/A',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
        Positioned(
          bottom: -20,
          right: 20,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: CircleAvatar(
              radius: 40,
              backgroundImage: NetworkImage(
                _trip?.guide?.avatarUrl ??
                    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?auto=format&fit=crop&q=80&w=200',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isGuide = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: isGuide ? primaryColor : hintColor,
              fontSize: 15,
              fontWeight: isGuide ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttractionChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.location_on, color: primaryColor, size: 16),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: textColor, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildMarkFinishedButton() {
    return Center(
      child: InkWell(
        onTap: _isFinishing ? null : _handleMarkFinished,
        borderRadius: BorderRadius.circular(25),
        child: Container(
          width: 180,
          height: 45,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check,
                color: _isFinishing ? Colors.grey : textColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                _isFinishing ? 'Finishing...' : 'Mark Finished',
                style: TextStyle(
                  color: _isFinishing ? Colors.grey : textColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
