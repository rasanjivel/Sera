final appState = AppState();

final class AppState {
  final Set<int> favorites = {};
  final List<Map<String, Object?>> notifications = [
    {
      'id': 'notif-1',
      'title': 'Bienvenue sur SERA',
      'message': 'Votre espace de communication est pret.',
      'read': false,
    },
  ];

  final List<Map<String, Object?>> visualPhrases = [
    {'id': 'phrase-1', 'fr': 'Bonjour', 'mg': 'Salama', 'cat': 'hello'},
    {'id': 'phrase-2', 'fr': 'Merci', 'mg': 'Misaotra', 'cat': 'hello'},
    {
      'id': 'phrase-3',
      'fr': 'Je suis sourd(e)',
      'mg': 'Marenina / Tsy renona aho',
      'cat': 'deaf',
    },
    {
      'id': 'phrase-4',
      'fr': 'Aidez-moi',
      'mg': 'Vonjeo aho azafady',
      'cat': 'urgent',
    },
    {
      'id': 'phrase-5',
      'fr': 'J\'ai besoin d\'un médecin',
      'mg': 'Mila dokotera aho',
      'cat': 'health',
    },
  ];

  final List<Map<String, Object?>> signPosts = [
    {
      'id': 'sign-1',
      'author': 'Lea Martin',
      'title': "Bonjour, je m'appelle Lea : apprendre a se presenter",
      'language': 'LSF',
      'views': 32700,
      'likes': 1600,
      'comments': 143,
      'shares': 81,
      'liked': false,
      'aiGenerated': false,
    },
    {
      'id': 'sign-2',
      'author': 'Sam Rivers',
      'title': 'Les 10 signes essentiels au restaurant',
      'language': 'ASL',
      'views': 18400,
      'likes': 940,
      'comments': 67,
      'shares': 40,
      'liked': false,
      'aiGenerated': false,
    },
    {
      'id': 'sign-3',
      'author': 'Aina Rakoto',
      'title': 'Chanson signee : petits moments, grandes emotions',
      'language': 'LSM',
      'views': 54200,
      'likes': 3100,
      'comments': 320,
      'shares': 210,
      'liked': false,
      'aiGenerated': true,
    },
  ];

  final Map<String, Object?> settings = {
    'vibration': true,
    'vibrationIntensity': 'Moyenne',
    'flash': true,
    'fullScreenAlert': true,
    'theme': 'Clair',
    'textScale': 1.0,
    'highContrast': false,
    'reduceMotion': false,
    'language': 'Francais',
    'translationLanguage': 'Malagasy',
    'signLanguage': 'LSF',
    'voiceOn': true,
    'voiceSpeed': 0.5,
    'emergencyMessage': "Je suis sourd(e). Merci de m'ecrire ou de me montrer ce que vous voulez dire.",
  };

  final List<Map<String, Object?>> contacts = [
    {'id': 'contact-1', 'name': 'Famille', 'phone': ''},
  ];

  final List<Map<String, Object?>> alerts = [];
  final List<Map<String, Object?>> conversations = [];
  final List<Map<String, Object?>> subtitleSessions = [];
  final List<Map<String, Object?>> speechEvents = [];
  var _nextSignId = 4;
  var _nextConversationId = 1;
  var _nextSubtitleId = 1;
  var _nextAlertId = 1;

  String createSignId() => 'sign-${_nextSignId++}';
  String createConversationId() => 'conversation-${_nextConversationId++}';
  String createSubtitleId() => 'subtitle-${_nextSubtitleId++}';
  String createAlertId() => 'alert-${_nextAlertId++}';
}
