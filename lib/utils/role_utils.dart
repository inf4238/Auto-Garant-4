// vordefinierte Option für die möglichen Benutzerrollen in der App
enum UserRole { user, admin }


class RoleUtils {
  //Wandelt eine String-Rolle (z.B. aus Firestore/UserModel) in das UserRole-Enum um
  static UserRole roleFromString(String? role) {
    switch (role) {
      case 'admin':
        return UserRole.admin; // Admin
      case 'user':
      default:
        return UserRole.user; // Standard Fall: normaler Benutzer
    }
  }

  // Prüft ob eine übergebene String-Rolle ein Admin ist
  static bool isAdmin(String? role) {
    return role?.toLowerCase() == 'admin'; // true, wenn "admin" (egal ob groß/klein)
  }

  // Liefert einen lesbaren Anzeigenamen für die Rolle
  static String displayName(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return 'Administrator';
      case UserRole.user:
      default:
        return 'Benutzer';
    }
  }
}
