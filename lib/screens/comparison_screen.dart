import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/ahp_data.dart';
import 'result_screen.dart';

class ComparisonScreen extends StatefulWidget {
  final ApiService apiService;
  final AhpData ahpData;

  const ComparisonScreen({super.key, required this.apiService, required this.ahpData});

  @override
  State<ComparisonScreen> createState() => _ComparisonScreenState();
}

class _ComparisonScreenState extends State<ComparisonScreen> {
  // We need to generate a list of checking steps
  // 1. Criteria comparisons
  // 2. Alternative comparisons for EACH criterion
  
  late List<ComparisonStep> _steps;
  int _currentStepIndex = 0;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _generateSteps();
  }

  void _generateSteps() {
    _steps = [];
    
    // Criteria Steps
    int nC = widget.ahpData.criteria.length;
    for (int i = 0; i < nC; i++) {
      for (int j = i + 1; j < nC; j++) {
        _steps.add(ComparisonStep(
          type: StepType.criteria,
          itemA: widget.ahpData.criteria[i],
          itemB: widget.ahpData.criteria[j],
          indexA: i,
          indexB: j,
          title: "Perbandingan Kriteria",
        ));
      }
    }

    // Alternative Steps
    int nA = widget.ahpData.alternatives.length;
    for (var crit in widget.ahpData.criteria) {
      for (int i = 0; i < nA; i++) {
        for (int j = i + 1; j < nA; j++) {
           _steps.add(ComparisonStep(
            type: StepType.alternative,
            criterionName: crit,
            itemA: widget.ahpData.alternatives[i],
            itemB: widget.ahpData.alternatives[j],
            indexA: i,
            indexB: j,
            title: "Alternatif untuk ${crit}",
          ));
        }
      }
    }
  }

  void _nextStep() {
    if (_currentStepIndex < _steps.length - 1) {
      setState(() {
        _currentStepIndex++;
      });
    } else {
      _submit();
    }
  }

  Future<void> _submit() async {
    setState(() => _isLoading = true);
    try {
      final result = await widget.apiService.submitAhpData(widget.ahpData.toJson());
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (_) => ResultScreen(
          resultData: result, 
          alternativeNames: widget.ahpData.alternatives
        ))
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _updateMatrix(double value, bool aIsDominant) {
    // Value is 1-9
    // If aIsDominant: Matrix[i][j] = value, Matrix[j][i] = 1/value
    // If !aIsDominant: Matrix[i][j] = 1/value, Matrix[j][i] = value
    
    final step = _steps[_currentStepIndex];
    double finalVal = aIsDominant ? value : (1.0 / value);
    
    if (step.type == StepType.criteria) {
      widget.ahpData.criteriaMatrix[step.indexA][step.indexB] = finalVal;
      widget.ahpData.criteriaMatrix[step.indexB][step.indexA] = 1.0 / finalVal;
    } else {
      // Alternatives
      var matrix = widget.ahpData.alternativesMatrices[step.criterionName]!;
      matrix[step.indexA][step.indexB] = finalVal;
      matrix[step.indexB][step.indexA] = 1.0 / finalVal;
    }
  }

  // UI State for current slider
  double _sliderValue = 1.0;
  bool _aAppsDominant = true; 

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final step = _steps[_currentStepIndex];

    return Scaffold(
      appBar: AppBar(title: Text("Langkah ${_currentStepIndex + 1}/${_steps.length}")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(step.title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 Expanded(child: Text(step.itemA, textAlign: TextAlign.center, style: TextStyle(fontWeight: _aAppsDominant ? FontWeight.bold : FontWeight.normal))),
                 const Text(" VS "),
                 Expanded(child: Text(step.itemB, textAlign: TextAlign.center, style: TextStyle(fontWeight: !_aAppsDominant ? FontWeight.bold : FontWeight.normal))),
              ],
            ),
            const SizedBox(height: 20),
            const Text("Mana yang lebih penting?"),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Radio<bool>(value: true, groupValue: _aAppsDominant, onChanged: (v) => setState(() => _aAppsDominant = v!)),
                Text(step.itemA),
                const SizedBox(width: 20),
                Radio<bool>(value: false, groupValue: _aAppsDominant, onChanged: (v) => setState(() => _aAppsDominant = v!)),
                Text(step.itemB),
              ],
            ),
            const SizedBox(height: 20),
            Text("Seberapa penting? Level: ${_sliderValue.toInt()}"),
            Slider(
              value: _sliderValue,
              min: 1,
              max: 9,
              divisions: 8,
              label: _sliderValue.round().toString(),
              onChanged: (v) {
                setState(() => _sliderValue = v);
                _updateMatrix(v, _aAppsDominant); // Live update model
              },
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () {
                _updateMatrix(_sliderValue, _aAppsDominant); // Ensure saved
                _nextStep();
                // Reset defaults for next step
                setState(() {
                  _sliderValue = 1.0;
                  _aAppsDominant = true;
                });
              },
              child: Text(_currentStepIndex == _steps.length - 1 ? "Selesai & Hitung" : "Lanjut"),
            )
          ],
        ),
      ),
    );
  }
}

enum StepType { criteria, alternative }

class ComparisonStep {
  final StepType type;
  final String title;
  final String itemA;
  final String itemB;
  final int indexA;
  final int indexB;
  final String? criterionName; // For alternative comparisons

  ComparisonStep({
    required this.type,
    required this.title,
    required this.itemA,
    required this.itemB,
    required this.indexA,
    required this.indexB,
    this.criterionName,
  });
}
