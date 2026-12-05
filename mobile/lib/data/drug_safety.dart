import 'models/models.dart';

/// DR-S2: client-side prescribing safety checks. The backend re-runs the same
/// rules on submit; running them locally gives the doctor instant feedback.
class DrugSafety {
  DrugSafety._();

  static List<SafetyWarning> check(Drug drug, PatientChart chart) {
    final warnings = <SafetyWarning>[];
    for (final a in chart.allergies) {
      if (a.drugGroup != null && a.drugGroup == drug.allergyGroup) {
        warnings.add(SafetyWarning(
          kind: SafetyWarningKind.allergy,
          blocking: true,
          message: '${chart.name} has a recorded ${a.severity} allergy to ${a.substance} (${a.reaction}). '
              '${drug.name} is a ${drug.drugClass.toLowerCase()}.',
        ));
      }
    }
    for (final med in chart.currentMedications) {
      final m = med.toLowerCase();
      if (drug.interactsWith.any(m.contains)) {
        warnings.add(SafetyWarning(
          kind: SafetyWarningKind.interaction,
          blocking: false,
          message: '${drug.name} may interact with $med. Consider an alternative or monitor closely.',
        ));
      }
    }
    return warnings;
  }
}
