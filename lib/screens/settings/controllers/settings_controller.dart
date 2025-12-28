class SettingsController {
  // System Preferences
  bool waterQualityAlerts = true;
  bool uvSterilization = true;

  // User Preferences
  bool notifications = true;
  int languageIndex = 0;

  // Methods to update state (optional)
  void toggleWaterQualityAlerts(bool value) {
    waterQualityAlerts = value;
  }

  void toggleUvSterilization(bool value) {
    uvSterilization = value;
  }

  void toggleNotifications(bool value) {
    notifications = value;
  }

  void setLanguageIndex(int index) {
    languageIndex = index;
  }
}
