class AppRoutes {
  // Auth
  static const splash = '/';
  static const phone = '/auth/phone';
  static const otp = '/auth/otp';
  static const setupProfile = '/auth/setup-profile';


  static const editProfile = '/settings/edit-profile';

  // Main tabs
  static const chats = '/chats';
  static const contacts = '/contacts';
  static const settings = '/settings';
  static const profile = '/profile';

  // Reached from the Chats overflow menu, not a bottom tab.
  static const calls = '/calls';

  // Chat
  static const chatRoom = '/chats/:conversationId';

  static String chatRoomPath(String conversationId) =>
      '/chats/$conversationId';
}
