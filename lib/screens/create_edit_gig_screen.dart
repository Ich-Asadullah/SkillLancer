import 'package:flutter/material.dart';
import '../services/json_service.dart';
import '../widgets/custom_textfield.dart';
import '../widgets/custom_button.dart';

class CreateEditGigScreen extends StatefulWidget {
  final String freelancerUsername;
  final Map<String, dynamic>? gig;

  const CreateEditGigScreen({super.key, required this.freelancerUsername, this.gig});

  @override
  State<CreateEditGigScreen> createState() => _CreateEditGigScreenState();
}

class _CreateEditGigScreenState extends State<CreateEditGigScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _keywordsController;
  late TextEditingController _descriptionController;
  late TextEditingController _minPriceController;
  late TextEditingController _maxPriceController;

  bool get _isEditing => widget.gig != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.gig?['title'] ?? '');
    _descriptionController = TextEditingController(text: widget.gig?['description'] ?? '');
    _keywordsController = TextEditingController(text: (widget.gig?['keywords'] as List<dynamic>? ?? []).join(', '));
    _minPriceController = TextEditingController(text: widget.gig?['min_price']?.toString() ?? '');
    _maxPriceController = TextEditingController(text: widget.gig?['max_price']?.toString() ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _keywordsController.dispose();
    _descriptionController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  void _saveGig() async {
    if (_formKey.currentState!.validate()) {
      List<String> keywords = _keywordsController.text
          .split(',')
          .map((e) => e.trim().toLowerCase())
          .toList();
      
      final gigData = {
        'title': _titleController.text,
        'description': _descriptionController.text,
        'keywords': keywords,
        'min_price': int.parse(_minPriceController.text),
        'max_price': int.parse(_maxPriceController.text),
      };

      if (_isEditing) {
        gigData['id'] = widget.gig!['id'];
        gigData['freelancer_username'] = widget.gig!['freelancer_username'];
        gigData['image_url'] = widget.gig!['image_url'];
        await JsonService.updateGig(gigData);
      } else {
        await JsonService.createGig(widget.freelancerUsername, gigData);
      }
      
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text(_isEditing ? "Edit Gig" : "Create Gig", style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.grey[900],
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              CustomTextField(controller: _titleController, hintText: 'Gig Title', icon: Icons.title, keyboardType: TextInputType.text,),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _descriptionController,
                hintText: 'Gig Description',
                icon: Icons.description,
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: 16),
              CustomTextField(controller: _keywordsController, hintText: 'Keywords (comma-separated)', icon: Icons.vpn_key, keyboardType: TextInputType.text,),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: CustomTextField(controller: _minPriceController, hintText: 'Min Price (\$)', icon: Icons.attach_money, keyboardType: TextInputType.number)),
                  const SizedBox(width: 16),
                  Expanded(child: CustomTextField(controller: _maxPriceController, hintText: 'Max Price (\$)', icon: Icons.attach_money, keyboardType: TextInputType.number)),
                ],
              ),
              const SizedBox(height: 40),
              CustomButton(text: _isEditing ? "SAVE CHANGES" : "CREATE GIG", onPressed: _saveGig),
            ],
          ),
        ),
      ),
    );
  }
}