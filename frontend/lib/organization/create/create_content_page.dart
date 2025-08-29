import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import 'widgets/billing_dialog.dart';
import 'widgets/reward_item_form.dart';

class CreateContentPage extends StatefulWidget {
  final String organizationName;
  final String organizationId;

  const CreateContentPage({
    super.key,
    required this.organizationName,
    required this.organizationId,
  });

  @override
  State<CreateContentPage> createState() => _CreateContentPageState();
}



class _CreateContentPageState extends State<CreateContentPage> {
  int _selectedTab = 0; // 0 for Campaign, 1 for Quiz
  final _campaignFormKey = GlobalKey<FormState>();
  final _quizFormKey = GlobalKey<FormState>();

  // Campaign form controllers
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  final List<String> _locations = const [
    'Mumbai',
    'Delhi',
    'Bengaluru',
    'Hyderabad',
    'Chennai',
    'Kolkata',
    'Pune',
    'Ahmedabad',
  ];
  String? _selectedLocation;

  DateTime? _startDate;
  DateTime? _endDate;
  DateTime? _registrationDeadline;

  // Keep original time picker if needed for event time
  TimeOfDay? _selectedTime;

  final _imagePicker = ImagePicker();
  XFile? _posterImage;

  final List<RewardItemData> _rewards = [];

  // Quiz form controllers (unchanged)
  final _quizTitleController = TextEditingController();
  final _questionController = TextEditingController();
  final List<TextEditingController> _optionControllers = [
    TextEditingController(),
    TextEditingController(),
  ];
  int _correctAnswerIndex = 0;
  final _pointsController = TextEditingController(text: '10');

  PointsPackage? _selectedPointsPackage;
  final List<PointsPackage> _packages = [
    PointsPackage(10, 50),
    PointsPackage(50, 200),
    PointsPackage(100, 350),
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _quizTitleController.dispose();
    _questionController.dispose();
    for (var c in _optionControllers) {
      c.dispose();
    }
    _pointsController.dispose();
    for (var r in _rewards) {
      r.nameController.dispose();
      r.descriptionController.dispose();
      r.pointsController.dispose();
    }
    super.dispose();
  }

  Future<void> _selectDate({
    required String type, // 'start' | 'end' | 'deadline'
  }) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now,
      lastDate: DateTime(2100),
    );
    if (picked == null) return;

    setState(() {
      if (type == 'start') _startDate = picked;
      if (type == 'end') _endDate = picked;
      if (type == 'deadline') _registrationDeadline = picked;
    });
  }

  Future<void> _selectTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );
    if (picked != null && picked != _selectedTime) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _pickPoster() async {
    final img = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (img != null) {
      setState(() => _posterImage = img);
    }
  }

  void _addReward() {
    setState(() {
      _rewards.add(
        RewardItemData(
          nameController: TextEditingController(),
          descriptionController: TextEditingController(),
          pointsController: TextEditingController(),
        ),
      );
    });
  }

  void _removeReward(int index) {
    if (index < 0 || index >= _rewards.length) return;
    setState(() {
      _rewards[index].nameController.dispose();
      _rewards[index].descriptionController.dispose();
      _rewards[index].pointsController.dispose();
      _rewards.removeAt(index);
    });
  }

  Future<void> _openBilling() async {
    final result = await showDialog<PointsPackage>(
      context: context,
      builder: (_) => BillingDialog(packages: _packages),
    );
    if (result != null) {
      setState(() => _selectedPointsPackage = result);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Selected ${result.points} points for ₹${result.priceInRupees}'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  void _submitCampaign() {
    // Validate basic fields
    final valid = _campaignFormKey.currentState?.validate() ?? false;

    // Additional validations
    String? dateError;
    if (_startDate == null) {
      dateError = 'Please select a start date';
    } else if (_endDate == null) {
      dateError = 'Please select an end date';
    } else if (_startDate!.isAfter(_endDate!)) {
      dateError = 'Start date must be before end date';
    } else if (_registrationDeadline == null) {
      dateError = 'Please select a registration deadline';
    } else if (_registrationDeadline!.isAfter(_startDate!)) {
      dateError = 'Registration deadline must be on/before start date';
    }
    if (!valid || dateError != null || _selectedLocation == null) {
      final msg = dateError ??
          (_selectedLocation == null ? 'Please select a location' : 'Please fill all required fields');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: Colors.red),
      );
      return;
    }

    // Here you would send data to backend. For now, just success.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Campaign created successfully!'),
        backgroundColor: Colors.green,
      ),
    );
    Navigator.pop(context);
  }

  void _submitQuiz() {
    if (_quizFormKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Quiz created successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Content'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedTab = 0),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTab == 0 ? Colors.green : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Create Campaign',
                            style: TextStyle(
                              color: _selectedTab == 0 ? Colors.white : Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: InkWell(
                      onTap: () => setState(() => _selectedTab = 1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _selectedTab == 1 ? Colors.green : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            'Create Quiz',
                            style: TextStyle(
                              color: _selectedTab == 1 ? Colors.white : Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: _selectedTab == 0 ? _buildCampaignForm() : _buildQuizForm(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignForm() {
    return Form(
      key: _campaignFormKey,
      child: ListView(
        children: [
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'Campaign Title',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.title),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a title';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _descriptionController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Description',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a description';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _selectedLocation,
            decoration: const InputDecoration(
              labelText: 'Location',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.location_on),
            ),
            items: _locations
                .map((loc) => DropdownMenuItem<String>(
                      value: loc,
                      child: Text(loc),
                    ))
                .toList(),
            onChanged: (val) => setState(() => _selectedLocation = val),
            validator: (v) => v == null ? 'Please select a location' : null,
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: () => _selectDate(type: 'start'),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Start Date',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    child: Text(
                      _startDate != null
                          ? '${_startDate!.day}/${_startDate!.month}/${_startDate!.year}'
                          : 'Select start date',
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: InkWell(
                  onTap: () => _selectDate(type: 'end'),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'End Date',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.calendar_month),
                    ),
                    child: Text(
                      _endDate != null
                          ? '${_endDate!.day}/${_endDate!.month}/${_endDate!.year}'
                          : 'Select end date',
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          InkWell(
            onTap: () => _selectDate(type: 'deadline'),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Registration Deadline',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.event_busy),
              ),
              child: Text(
                _registrationDeadline != null
                    ? '${_registrationDeadline!.day}/${_registrationDeadline!.month}/${_registrationDeadline!.year}'
                    : 'Select deadline',
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Keep optional time field
          InkWell(
            onTap: () => _selectTime(context),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Event Time (optional)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.access_time),
              ),
              child: Text(
                _selectedTime != null ? _selectedTime!.format(context) : 'Select time',
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            children: [
              ElevatedButton.icon(
                onPressed: _pickPoster,
                icon: const Icon(Icons.image),
                label: const Text('Upload Poster'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              if (_posterImage != null)
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: SizedBox(
                      height: 90,
                      child: Image.file(File(_posterImage!.path), fit: BoxFit.cover),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Rewards', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
              TextButton.icon(
                onPressed: _addReward,
                icon: const Icon(Icons.add, color: Colors.green),
                label: const Text('Add Reward', style: TextStyle(color: Colors.green)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_rewards.isEmpty)
            Material(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(12),
              child: const Padding(
                padding: EdgeInsets.all(12),
                child: Text('No rewards added yet. Click "Add Reward" to create one.'),
              ),
            ),
          const SizedBox(height: 8),
          
          const SizedBox(height: 16),

          Material(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _selectedPointsPackage == null
                          ? 'Select points package for campaign rewards/payouts'
                          : 'Selected: ${_selectedPointsPackage!.points} points (₹${_selectedPointsPackage!.priceInRupees})',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _openBilling,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_selectedPointsPackage == null ? 'Choose' : 'Change'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _submitCampaign,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Create Campaign',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuizForm() {
    return Form(
      key: _quizFormKey,
      child: ListView(
        children: [
          TextFormField(
            controller: _quizTitleController,
            decoration: const InputDecoration(
              labelText: 'Quiz Title',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.quiz),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a quiz title';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _questionController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Question',
              border: OutlineInputBorder(),
              alignLabelWithHint: true,
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter a question';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _pointsController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Points',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.star),
              hintText: 'Points awarded for correct answer',
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Please enter points value';
              }
              if (int.tryParse(value) == null) {
                return 'Please enter a valid number';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          const Text(
            'Options (Select the correct answer):',
            style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _optionControllers.length,
            itemBuilder: (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Radio<int>(
                      value: index,
                      groupValue: _correctAnswerIndex,
                      onChanged: (value) {
                        setState(() {
                          _correctAnswerIndex = value!;
                        });
                      },
                      activeColor: Colors.green,
                    ),
                    Expanded(
                      child: TextFormField(
                        controller: _optionControllers[index],
                        decoration: InputDecoration(
                          labelText: 'Option ${index + 1}',
                          border: const OutlineInputBorder(),
                          suffixIcon: _optionControllers.length > 2
                              ? IconButton(
                                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                                  onPressed: () {
                                    if (_optionControllers.length > 2) {
                                      setState(() {
                                        _optionControllers.removeAt(index);
                                        if (_correctAnswerIndex >= index && _correctAnswerIndex > 0) {
                                          _correctAnswerIndex--;
                                        }
                                      });
                                    }
                                  },
                                )
                              : null,
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter option text';
                          }
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _optionControllers.add(TextEditingController());
              });
            },
            icon: const Icon(Icons.add, color: Colors.green),
            label: const Text('Add Option', style: TextStyle(color: Colors.green)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Colors.green),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _submitQuiz,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text(
              'Create Quiz',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}



class RewardItemData {
  final TextEditingController nameController;
  final TextEditingController descriptionController;
  final TextEditingController pointsController;

  RewardItemData({
    required this.nameController,
    required this.descriptionController,
    required this.pointsController,
  });
}
