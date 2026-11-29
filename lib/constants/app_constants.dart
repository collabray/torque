class AppConstants {
  static const List<String> priorities = ['Urgent', 'High', 'Regular', 'Low'];

  static const Map<String, int> targetDays = {
    'Urgent': 1,
    'High': 3,
    'Regular': 7,
    'Low': 14,
  };

  static const List<String> statuses = [
    'Pending',
    'Scheduled',
    'In process',
    'On hold',
    'Completed',
  ];

  static const List<String> types = [
    'Repair',
    'Replacement',
    'Service',
    'Preventive',
    'Inspection',
    'Calibration',
    'New install',
    'Clean and lubricate',
  ];

  static const Set<String> breakdownTypes = {'Repair', 'Replacement'};

  static const Set<String> plannedTypes = {
    'Preventive',
    'Service',
    'Inspection',
    'Calibration',
    'Clean and lubricate',
  };

  static const Map<String, int> frequencies = {
    'Daily': 1,
    'Weekly': 7,
    'Monthly': 30,
    'Quarterly': 90,
    'Six-monthly': 182,
    'Yearly': 365,
  };

  static const List<String> criticalities = ['A', 'B', 'C'];

  static const Map<String, String> criticalityMeanings = {
    'A': 'Production stops if it fails',
    'B': 'Production slows or needs a workaround',
    'C': 'Little effect on production',
  };

  static const List<String> machineStatuses = [
    'Running',
    'Under repair',
    'Standby',
    'Retired',
  ];

  static const List<String> machineCategories = [
    'Printing',
    'Binding and finishing',
    'Cutting',
    'Folding',
    'Compressed air',
    'Electrical',
    'Packaging',
    'Conveying',
    'Utilities',
    'Other',
  ];

  static const Map<String, String> documentTypes = {
    'manual': 'Manual',
    'elec': 'Electrical diagram',
    'parts': 'Parts list',
    'lube': 'Lubrication chart',
  };

  static const List<String> symptoms = [
    'Noise',
    'Leak',
    'Vibration',
    'Overheating',
    'Won\'t start',
    'Stops during run',
    'Poor output quality',
    'Low pressure or power',
    'Jam or misfeed',
    'Other',
  ];

  static const List<String> causes = [
    'Wear and age',
    'Lack of lubrication',
    'Misalignment',
    'Operator error',
    'Debris or contamination',
    'Electrical fault',
    'Sensor or control fault',
    'Overload',
    'Poor installation',
    'Spare part quality',
    'Poor maintenance',
    'Unknown',
    'Other',
  ];

  static const List<String> remedies = [
    'Replaced part',
    'Repaired',
    'Adjusted',
    'Cleaned',
    'Lubricated',
    'Reset or reprogrammed',
    'Calibrated',
    'Temporary fix',
    'No fault found',
  ];

  static const Map<String, String> failureAdvice = {
    'Wear and age':
        'Replace the part on a schedule before it fails: add a PM task to inspect or change it.',
    'Lack of lubrication':
        'Add or tighten a lubrication task and check every lubrication point.',
    'Misalignment':
        'Re-align, check the mounting, and add an alignment check to the PM plan.',
    'Operator error':
        'Retrain operators and add a start-up checklist. PM will not fix this.',
    'Debris or contamination':
        'Add cleaning to the PM plan and check seals and filters.',
    'Electrical fault':
        'Inspect wiring, terminals and the panel, and add an electrical inspection to the PM plan.',
    'Sensor or control fault':
        'Check sensors and settings, and keep a spare for the weak point.',
    'Overload':
        'Check the load against rated capacity and adjust the process.',
    'Poor installation':
        'Re-check installation and mounting against the manual.',
    'Spare part quality':
        'Review the supplier or the part specification.',
    'Poor maintenance':
        'Fix the PM tasks that were missed or done badly.',
  };
}
