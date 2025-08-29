import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:frontend/pages/map/waste_model.dart';
import 'package:latlong2/latlong.dart';
import 'dart:io';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:frontend/constants/constants.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class MapPage extends StatefulWidget {
  const MapPage({super.key});
  @override
  State<MapPage> createState() => _MapPageState();
}

class _MapPageState extends State<MapPage> {
  final MapController _mapController = MapController();
  final TextEditingController _searchController = TextEditingController();
  LatLng? _currentPosition;
  bool _isLoadingLocation = true;
  String _locationErrorMessage = '';
  String _selectedTileLayer = 'ESRI Satellite';
  bool _isMapReady = false;
  bool _isDarkMode = false;
  
  // Add waste records list
  List<WasteRecord> _wasteRecords = [];
  bool _isLoadingRecords = false;

  final Map<String, Map<String, dynamic>> _tileLayers = {
    'OpenStreetMap': {
      'url': 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      'maxZoom': 18,
      'icon': Icons.map,
    },
    'CartoDB Dark': {
      'url': 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}.png',
      'maxZoom': 19,
      'icon': Icons.dark_mode,
    },
    'ESRI Satellite': {
      'url': 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
      'maxZoom': 18,
      'icon': Icons.satellite,
    },
  };

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
    _fetchWasteRecords();
  }

  // Add method to fetch waste records
  Future<void> _fetchWasteRecords() async {
    setState(() {
      _isLoadingRecords = true;
    });

    try {
      final response = await http.get(Uri.parse("$apiURL/api/waste-records/"));
      
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
     
        setState(() {
          _wasteRecords = data.map((item) => WasteRecord.fromJson(item)).toList();
          _isLoadingRecords = false;
        });
      } else {
        throw Exception('Failed to load waste records');
      }
    } catch (e) {
      setState(() {
        _isLoadingRecords = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading waste records: $e')),
      );
    }
  }

  // Get marker color based on waste categories
  Color _getMarkerColor(Map<String, double> categoryPercent) {
    final hazardous = categoryPercent['hazardous'] ?? 0.0;
    final nonRecyclable = categoryPercent['non_recyclable'] ?? 0.0;
    
    if (hazardous >= 33.0) {
      return Colors.red;
    } else if (nonRecyclable >= 50.0) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }

  Future<void> _requestLocationPermission() async {
    final status = await Permission.location.request();
    if (status.isGranted) {
      _getCurrentLocation();
    } else {
      setState(() {
        _isLoadingLocation = false;
        _locationErrorMessage = 'Location permission denied';
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
        _isLoadingLocation = false;
      });

      if (_isMapReady) {
        _animateToCurrentLocation();
      }
    } catch (e) {
      setState(() {
        _isLoadingLocation = false;
        _locationErrorMessage = 'Could not get location: $e';
      });
    }
  }

  void _animateToCurrentLocation() {
    if (_currentPosition != null && _isMapReady) {
      _mapController.move(_currentPosition!, 18.0);
    }
  }

  void _onSearchSubmitted(String query) {
    _searchController.clear();
    FocusScope.of(context).unfocus();
  }

  void _toggleDarkMode() {
    setState(() {
      _isDarkMode = !_isDarkMode;
      _selectedTileLayer = _isDarkMode ? 'CartoDB Dark' : 'OpenStreetMap';
    });
  }

  void _showLayerSelector() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Select Map Layer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: _tileLayers.entries.map((entry) {
              return ListTile(
                leading: Icon(entry.value['icon'] as IconData),
                title: Text(entry.key),
                trailing: _selectedTileLayer == entry.key
                    ? const Icon(Icons.check, color: Colors.green)
                    : null,
                onTap: () {
                  setState(() {
                    _selectedTileLayer = entry.key;
                  });
                  Navigator.of(context).pop();
                },
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // Show waste record details
  void _showWasteDetails(WasteRecord record) {
    print('Record ID: ${record.id}');
  print('Points: ${record.metrics.points}');
  print('Categories: ${record.metrics.categoryPercent}');
  print('Category types: ${record.metrics.categoryPercent.map((key, value) => MapEntry(key, value.runtimeType))}');
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          minChildSize: 0.5,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 50,
                        height: 5,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    
                    // Image
                    ClipRRect(
                      borderRadius: BorderRadius.circular(15),
                      child: Image.memory(
                        base64Decode(record.image),
                        fit: BoxFit.cover,
                        height: 200,
                        width: double.infinity,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Points and Time
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.green[100],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 20),
                              const SizedBox(width: 4),
                              Text(
                                '${record.metrics.points} points',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          DateFormat('MMM d, yyyy • h:mm a').format(record.createdAt),
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Description
                    Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      record.description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[700],
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    // Categories
                    Text(
                      'Waste Categories',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildCategoryIndicator('Recyclable', record.metrics.categoryPercent['recyclable'] ?? 0, Colors.green),
                        const SizedBox(width: 8),
                        _buildCategoryIndicator('Non-recyclable', record.metrics.categoryPercent['non_recyclable'] ?? 0, Colors.orange),
                        const SizedBox(width: 8),
                        _buildCategoryIndicator('Hazardous', record.metrics.categoryPercent['hazardous'] ?? 0, Colors.red),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    // Detections
                    Text(
                      'Detected Items',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: record.metrics.detections.map((item) {
                        return Chip(
                          backgroundColor: Colors.grey[200],
                          label: Text(
                            item.replaceAll('_', ' '),
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[800],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    
                    // Clean It Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () => _uploadCleanedImage(record.id),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text('I\'ve Cleaned This!'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
  
  Widget _buildCategoryIndicator(String label, dynamic percentage, Color color) {
    // Convert percentage to double safely
    final double safePercentage = percentage is double 
        ? percentage 
        : (percentage is int ? percentage.toDouble() : 0.0);

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label (${safePercentage.toStringAsFixed(0)}%)',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: safePercentage / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 6,
            borderRadius: BorderRadius.circular(3),
          ),
        ],
      ),
    );
  }

  Future<void> _uploadCleanedImage(int wasteId) async {
    final picker = ImagePicker();
    try {
      final picked = await picker.pickImage(source: ImageSource.camera);
      if (picked != null) {
        File imageFile = File(picked.path);
        
        // Show loading indicator
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => Center(
            child: Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Colors.green),
                  SizedBox(height: 16),
                  Text('Evaluating cleanup quality...')
                ],
              ),
            ),
          ),
        );

        // First, evaluate the cleanup quality
        var evaluateUri = Uri.parse("$apiURL/api/waste-evaluate/$wasteId/");
        var evaluateRequest = http.MultipartRequest('POST', evaluateUri);
        evaluateRequest.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
        
        final evaluateResponse = await evaluateRequest.send();
        final evaluateResponseData = await evaluateResponse.stream.bytesToString();
        final evaluateResult = jsonDecode(evaluateResponseData);
        
        // Close loading dialog
        Navigator.of(context).pop();
        
        if (evaluateResponse.statusCode == 200) {
          // Success - show cleanliness score and confirm
          final cleanlinessScore = evaluateResult['cleanliness_score'];
          final cleanedMetrics = evaluateResult['cleaned_metrics'];
          
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Cleanup Evaluation'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 48,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'You get ${cleanlinessScore.toStringAsFixed(1)} points. Tadaaa!!!',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('You\'ve successfully cleaned this waste spot!'),
                  SizedBox(height: 16),
                  Text('Do you want to mark this spot as cleaned?'),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('CANCEL'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text('CONFIRM'),
                ),
              ],
            ),
          );
        } else if (evaluateResponse.statusCode == 400) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text('Cleanup Not Sufficient'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: Colors.orange,
                    size: 48,
                  ),
                  SizedBox(height: 16),
                  Text(
                    evaluateResult['alert'] ?? 'The waste was not properly cleaned.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
              actions: [
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text('OK'),
                ),
              ],
            ),
          );
        } else {
          // General error
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: ${evaluateResult['error'] ?? 'Failed to evaluate cleanup'}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      // Hide loading dialog if still showing
      Navigator.of(context, rootNavigator: true).pop();
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showAddTrashDialog() async {
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Spot trash here?'),
          content: const Text('Do you want to add a trash spot here?'),
          actions: [
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(false),
            ),
            ElevatedButton(
              child: const Text('Yes'),
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        );
      },
    );
    if (result == true) {
      _openCamera();
    }
  }

  Future<void> _openCamera() async {
    final picker = ImagePicker();
    try {
      final picked = await picker.pickImage(source: ImageSource.camera);
      if (picked != null) {
        File imageFile = File(picked.path);

        // Ask for a description
        String? description = await showDialog<String>(
          context: context,
          builder: (context) {
            final TextEditingController descController = TextEditingController();
            return AlertDialog(
              title: Text('Add description'),
              content: TextField(
                controller: descController,
                decoration: InputDecoration(hintText: 'Type something about this spot'),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(null),
                  child: Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(descController.text),
                  child: Text('Submit'),
                ),
              ],
            );
          },
        );

        if (description == null) return;

        await _uploadTrashImage(
          imageFile: imageFile,
          latitude: _currentPosition?.latitude ?? 0,
          longitude: _currentPosition?.longitude ?? 0,
          description: description,
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Camera error: $e')),
      );
    }
  }

  Future<void> _uploadTrashImage({
    required File imageFile,
    required double latitude,
    required double longitude,
    required String description,
  }) async {
    var uri = Uri.parse("$apiURL/api/detect/");
    var request = http.MultipartRequest('POST', uri);

    request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
    request.fields['latitude'] = latitude.toString();
    request.fields['longitude'] = longitude.toString();
    request.fields['description'] = description;

    final response = await request.send();
    if (response.statusCode == 201) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Trash spot added!')),
      );
      // Refresh waste records after adding a new one
      _fetchWasteRecords();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Upload failed!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingLocation) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: _isDarkMode ? Colors.greenAccent : Colors.green)));
    }

    if (_locationErrorMessage.isNotEmpty) {
      return Scaffold(
        backgroundColor: _isDarkMode ? Colors.grey[900] : Colors.white,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.location_off,
                  size: 64,
                  color: Colors.grey,
                ),
                const SizedBox(height: 16),
                Text(
                  _locationErrorMessage,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: _requestLocationPermission,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Try Again'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentPosition ?? const LatLng(28.6139, 77.2090), // Default to Delhi
              initialZoom: 18.0,
              minZoom: 3.0,
              maxZoom: (_tileLayers[_selectedTileLayer]!['maxZoom'] as int).toDouble(),
              onMapReady: () {
                setState(() {
                  _isMapReady = true;
                });
                if (_currentPosition != null) {
                  _animateToCurrentLocation();
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: _tileLayers[_selectedTileLayer]!['url'],
                userAgentPackageName: 'com.example.your_app',
                maxZoom: (_tileLayers[_selectedTileLayer]!['maxZoom'] as int).toDouble(),
                subdomains: const ['a', 'b', 'c'],
              ),
              // User location marker
              if (_currentPosition != null)
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _currentPosition!,
                      width: 80,
                      height: 80,
                      child: const Icon(
                        Icons.location_pin,
                        color: Colors.red,
                        size: 40,
                      ),
                    ),
                  ],
                ),
              // User location circle
              if (_currentPosition != null)
                CircleLayer(
                  circles: [
                    CircleMarker(
                      point: _currentPosition!,
                      radius: 100,
                      color: Colors.blue.withOpacity(0.2),
                      borderColor: Colors.blue,
                      borderStrokeWidth: 2,
                    ),
                  ],
                ),
              // Waste record markers
              if (_wasteRecords.isNotEmpty)
                MarkerLayer(
                  markers: _wasteRecords.map((record) {
                    // Fix the parsing of latitude and longitude
                    final lat = double.tryParse(record.latitude) ?? 0.0;
                    final lng = double.tryParse(record.longitude) ?? 0.0;
                    return Marker(
                      point: LatLng(lat, lng),
                      width: 40,
                      height: 40,
                      child: GestureDetector(
                        onTap: () => _showWasteDetails(record),
                        child: Icon(
                          Icons.delete,
                          color: _getMarkerColor(record.metrics.categoryPercent),
                          size: 30,
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),

          // Loading indicator for waste records
          if (_isLoadingRecords)
            Center(
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      color: Colors.green,
                    ),
                    SizedBox(height: 16),
                    Text('Loading waste records...'),
                  ],
                ),
              ),
            ),

          // Search Bar + Layer + Theme Toggle
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            left: 16,
            right: 76,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      onSubmitted: _onSearchSubmitted,
                      decoration: InputDecoration(
                        hintText: 'Search places...',
                        hintStyle: TextStyle(
                          color: Colors.grey[600],
                        ),
                        prefixIcon: Icon(
                          Icons.search,
                          color: Colors.grey[600],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      ),
                    ),
                  ),
                  Container(
                    margin: const EdgeInsets.only(right: 8),
                    child: IconButton(
                      icon: Icon(
                        Icons.layers,
                        color: Colors.grey[700],
                      ),
                      onPressed: _showLayerSelector,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Dark/Light mode button
          Positioned(
            top: MediaQuery.of(context).padding.top + 16,
            right: 16,
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: Icon(
                  _isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  color: _isDarkMode ? Colors.yellow : Colors.grey[700],
                ),
                onPressed: _toggleDarkMode,
              ),
            ),
          ),

          // Current Location Button
          Positioned(
            right: 16,
            bottom: 80, // Make room for the marker button below
            child: FloatingActionButton(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              heroTag: 'locationBtn',
              onPressed: _animateToCurrentLocation,
              child: const Icon(Icons.my_location),
            ),
          ),

          // Trash Marker Button (below location)
          Positioned(
            right: 16,
            bottom: 16, // Positioned below location button
            child: FloatingActionButton(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              heroTag: 'markerBtn',
              onPressed: _showAddTrashDialog,
              child: const Icon(Icons.delete), // You can use a custom trash image/icon here
            ),
          ),
          
          // Refresh button for waste records
          Positioned(
            right: 16,
            bottom: 144, // Above the location button
            child: FloatingActionButton(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              heroTag: 'refreshBtn',
              onPressed: _fetchWasteRecords,
              child: const Icon(Icons.refresh),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}