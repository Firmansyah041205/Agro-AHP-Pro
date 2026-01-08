class AhpData {
  List<String> criteria = [];
  List<String> alternatives = [];
  
  // Matrices
  // Criteria comparison: N x N
  List<List<double>> criteriaMatrix = [];
  
  // Alternatives comparison: Map<CriterionName, Matrix>
  Map<String, List<List<double>>> alternativesMatrices = {};

  AhpData({
    required this.criteria,
    required this.alternatives,
  }) {
    // Initialize matrices with 1.0
    int nC = criteria.length;
    criteriaMatrix = List.generate(nC, (i) => List.generate(nC, (j) => i == j ? 1.0 : 1.0));
    
    int nA = alternatives.length;
    for (var c in criteria) {
      alternativesMatrices[c] = List.generate(nA, (i) => List.generate(nA, (j) => i == j ? 1.0 : 1.0));
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'criteria_matrix': criteriaMatrix,
      'alternatives_matrices': alternativesMatrices,
    };
  }
}
