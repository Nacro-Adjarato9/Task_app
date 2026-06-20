class InputValidator {
  static String? validateEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) {
      return 'L\'email est requis.';
    }
    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(email)) {
      return 'Format d\'email invalide.';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Le mot de passe est requis.';
    }
    if (password.length < 6) {
      return 'Le mot de passe doit contenir au moins 6 caractères.';
    }
    return null;
  }

  static String? validateTaskTitle(String? value) {
    final title = value?.trim() ?? '';
    if (title.isEmpty) {
      return 'Le titre est requis.';
    }
    return null;
  }
}
