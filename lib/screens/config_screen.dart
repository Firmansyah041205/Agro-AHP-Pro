import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/ahp_data.dart';
import 'comparison_screen.dart';

class ConfigScreen extends StatefulWidget {
  const ConfigScreen({super.key});

  @override
  State<ConfigScreen> createState() => _ConfigScreenState();
}

class _ConfigScreenState extends State<ConfigScreen> {
  final TextEditingController _gistController = TextEditingController(text: "https://gist.githubusercontent.com/..."); 
  // Default values for "Pabrik Kelapa Sawit"
  final List<TextEditingController> _criteriaControllers = [
    TextEditingController(text: "OER (Oil Extraction Rate)"),
    TextEditingController(text: "FFA (Free Fatty Acid)"),
    TextEditingController(text: "Safety Risk"),
  ];
  final List<TextEditingController> _alternativeControllers = [
    TextEditingController(text: "Boiler"),
    TextEditingController(text: "Conveyor"),
    TextEditingController(text: "Mesin Packaging"),
    TextEditingController(text: "Sterilizer"),
  ];

  final ApiService _apiService = ApiService();
  bool _isLoading = false;

  void _addCriterion() {
    setState(() {
      _criteriaControllers.add(TextEditingController());
    });
  }

  void _addAlternative() {
    setState(() {
      _alternativeControllers.add(TextEditingController());
    });
  }

  Future<void> _startAssessment() async {
    setState(() => _isLoading = true);
    
    // 1. Fetch Config
    String gistUrl = _gistController.text.trim();
    bool success = await _apiService.fetchConfig(gistUrl);
    
    setState(() => _isLoading = false);

    if (success) {
      // 2. Prepare Data
      List<String> criteria = _criteriaControllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
      List<String> alternatives = _alternativeControllers.map((c) => c.text.trim()).where((t) => t.isNotEmpty).toList();
      
      if (criteria.length < 2 || alternatives.length < 2) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Minimal 2 kriteria dan 2 alternatif.")));
        return;
      }

      AhpData ahpData = AhpData(criteria: criteria, alternatives: alternatives);

      // 3. Navigate
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ComparisonScreen(
            apiService: _apiService,
            ahpData: ahpData,
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Gagal mengambil konfigurasi Gist.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agro-AHP Pro Setup")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("1. Configuration Bridge", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            TextField(
              controller: _gistController,
              decoration: const InputDecoration(
                labelText: "GitHub Gist Raw URL",
                hintText: "https://gist.githubusercontent.com/user/id/raw/config.json",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            
            const Text("2. Criteria Setup", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ..._criteriaControllers.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: TextField(controller: c, decoration: const InputDecoration(labelText: "Nama Kriteria")),
            )),
            TextButton.icon(onPressed: _addCriterion, icon: const Icon(Icons.add), label: const Text("Tambah Kriteria")),
             const SizedBox(height: 20),

            const Text("3. Alternatives Setup", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ..._alternativeControllers.map((c) => Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: TextField(controller: c, decoration: const InputDecoration(labelText: "Nama Mesin / Alternatif")),
            )),
            TextButton.icon(onPressed: _addAlternative, icon: const Icon(Icons.add), label: const Text("Tambah Alternatif")),
            
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _startAssessment,
                child: _isLoading ? const CircularProgressIndicator() : const Text("Mulai Penilaian (Start)"),
              ),
            )
          ],
        ),
      ),
    );
  }
}
