abstract final class AppStrings {
  // General
  static const String appName = 'Skillora';
  static const String retry = 'Try again';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';

  // Navigation
  static const String navHome = 'Home';
  static const String navExplore = 'Explore';
  static const String navAddSkill = 'Add Skill';
  static const String navProfile = 'Profile';

  // Auth
  static const String loginTitle = 'Welcome back';
  static const String loginSubtitle = 'Sign in to connect with your local skill community.';
  static const String registerTitle = 'Create your account';
  static const String registerSubtitle = 'Join Skillora to share skills and discover trusted neighbours.';
  static const String forgotPasswordTitle = 'Reset password';
  static const String forgotPasswordSubtitle = 'Enter your registered email and we will send you a reset link.';
  static const String firebaseMissingTitle = 'Firebase setup required';
  static const String firebaseMissingMessage =
      'Add android/app/google-services.json and lib/firebase_options.dart using "flutterfire configure" to connect Skillora to Firebase Authentication and Cloud Firestore.';

  // Errors
  static const String genericError = 'Something went wrong. Please try again.';
  static const String networkError = 'Network connection unavailable. Check your internet and retry.';
  static const String permissionError = 'You do not have permission to perform this action.';
}
