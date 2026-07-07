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
  static const calls = '/calls';
  static const settings = '/settings';

  // Chat
  static const chatRoom = '/chats/:conversationId';

  static String chatRoomPath(String conversationId) =>
      '/chats/$conversationId';
}
