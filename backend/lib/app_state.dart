import 'package:sera_api/videos/wikimedia_video_service.dart';

final appState = AppState();

final class AppState {
  final WikimediaVideoService videoService = WikimediaVideoService();

  final Set<int> favorites = {};

  final List<Map<String, Object?>> notifications = [
    {
      'id': 'notif-1',
      'kind': 'update',
      'title': 'Mise à jour',
      'message': 'Une nouvelle version est disponible : nouveaux messages visuels et traduction en malagasy.',
      'time': 'Il y a 2 jours',
      'read': false,
    },
    {
      'id': 'notif-2',
      'kind': 'vibration',
      'title': 'Alerte vibration',
      'message': 'Vos alertes par vibration et flash lumineux sont activées.',
      'time': 'Il y a 2 jours',
      'read': false,
    },
    {
      'id': 'notif-3',
      'kind': 'video',
      'title': 'Nouvelle vidéo',
      'message': 'Une nouvelle vidéo en langue des signes a été publiée près de chez vous.',
      'time': 'Il y a 3 jours',
      'read': false,
    },
    {
      'id': 'notif-4',
      'kind': 'tip',
      'title': 'Conseil',
      'message': "Ajoutez un contact d'urgence pour pouvoir le prévenir en un seul appui.",
      'time': 'Il y a 5 jours',
      'read': true,
    },
  ];

  final List<Map<String, Object?>> visualCategories = [
    {'id': 'hello', 'label': 'Salutations'},
    {'id': 'answer', 'label': 'Réponses'},
    {'id': 'deaf', 'label': 'Surdité'},
    {'id': 'urgent', 'label': 'Urgence'},
    {'id': 'health', 'label': 'Santé'},
    {'id': 'needs', 'label': 'Besoins'},
    {'id': 'move', 'label': 'Déplacement'},
    {'id': 'money', 'label': 'Argent'},
    {'id': 'feel', 'label': 'Émotions'},
    {'id': 'ask', 'label': 'Questions'},
  ];

  final List<Map<String, Object?>> visualPhrases = [
    // Salutations
    {
      'id': 'p-1',
      'fr': 'Bonjour',
      'mg': 'Salama / Manao ahoana',
      'cat': 'hello',
    },
    {'id': 'p-2', 'fr': 'Au revoir', 'mg': 'Veloma', 'cat': 'hello'},
    {'id': 'p-3', 'fr': 'Bonne nuit', 'mg': 'Matory tsara', 'cat': 'hello'},
    {'id': 'p-4', 'fr': 'Merci', 'mg': 'Misaotra', 'cat': 'hello'},
    {
      'id': 'p-5',
      'fr': 'Merci beaucoup',
      'mg': 'Misaotra betsaka',
      'cat': 'hello',
    },
    {'id': 'p-6', 'fr': "S'il vous plaît", 'mg': 'Azafady', 'cat': 'hello'},
    {'id': 'p-7', 'fr': 'Pardon', 'mg': 'Mifona', 'cat': 'hello'},
    {'id': 'p-8', 'fr': 'De rien', 'mg': 'Tsy misy fisaorana', 'cat': 'hello'},
    {
      'id': 'p-9',
      'fr': 'Comment allez-vous ?',
      'mg': 'Manao ahoana ianao?',
      'cat': 'hello',
    },
    {'id': 'p-10', 'fr': 'Je vais bien', 'mg': 'Tsara aho', 'cat': 'hello'},
    // Réponses
    {'id': 'p-11', 'fr': 'Oui', 'mg': 'Eny', 'cat': 'answer'},
    {'id': 'p-12', 'fr': 'Non', 'mg': 'Tsia', 'cat': 'answer'},
    {'id': 'p-13', 'fr': 'Peut-être', 'mg': 'Angamba', 'cat': 'answer'},
    {'id': 'p-14', 'fr': "D'accord", 'mg': 'Ekena', 'cat': 'answer'},
    {'id': 'p-15', 'fr': 'Je comprends', 'mg': 'Azoko', 'cat': 'answer'},
    {
      'id': 'p-16',
      'fr': 'Je ne comprends pas',
      'mg': 'Tsy azoko',
      'cat': 'answer',
    },
    {
      'id': 'p-17',
      'fr': 'Je ne sais pas',
      'mg': 'Tsy fantatro',
      'cat': 'answer',
    },
    {'id': 'p-18', 'fr': 'Attendez', 'mg': 'Andraso kely', 'cat': 'answer'},
    {
      'id': 'p-19',
      'fr': 'Pas de problème',
      'mg': 'Tsy maninona',
      'cat': 'answer',
    },
    // Surdité / communication
    {
      'id': 'p-20',
      'fr': 'Je suis sourd(e)',
      'mg': 'Marenina aho',
      'cat': 'deaf',
    },
    {
      'id': 'p-21',
      'fr': "J'entends mal",
      'mg': 'Tsy mandre tsara aho',
      'cat': 'deaf',
    },
    {
      'id': 'p-22',
      'fr': 'Parlez doucement',
      'mg': 'Mitenena moramora azafady',
      'cat': 'deaf',
    },
    {
      'id': 'p-23',
      'fr': 'Parlez plus fort',
      'mg': 'Mitenena mafy kokoa azafady',
      'cat': 'deaf',
    },
    {
      'id': 'p-24',
      'fr': "Répétez, s'il vous plaît",
      'mg': 'Avereno azafady',
      'cat': 'deaf',
    },
    {'id': 'p-25', 'fr': 'Écrivez-le', 'mg': 'Soraty azafady', 'cat': 'deaf'},
    {
      'id': 'p-26',
      'fr': 'Regardez-moi quand vous parlez',
      'mg': 'Jereo aho rehefa miresaka',
      'cat': 'deaf',
    },
    {
      'id': 'p-27',
      'fr': 'Je lis sur les lèvres',
      'mg': 'Mamaky molotra aho',
      'cat': 'deaf',
    },
    {
      'id': 'p-28',
      'fr': 'Parlez un par un',
      'mg': 'Miresaka tsirairay azafady',
      'cat': 'deaf',
    },
    {
      'id': 'p-29',
      'fr': 'Savez-vous la langue des signes ?',
      'mg': "Mahay fiteny amin'ny tanana ve ianao?",
      'cat': 'deaf',
    },
    {
      'id': 'p-30',
      'fr': 'Utilisez des gestes',
      'mg': 'Ampiasao ny tanana azafady',
      'cat': 'deaf',
    },
    {'id': 'p-31', 'fr': 'Montrez-moi', 'mg': 'Asehoy ahy', 'cat': 'deaf'},
    {
      'id': 'p-32',
      'fr': 'Envoyez-moi un SMS',
      'mg': 'Alefaso SMS aho',
      'cat': 'deaf',
    },
    {
      'id': 'p-33',
      'fr': 'Y a-t-il un interprète ?',
      'mg': 'Misy mpandika teny ve?',
      'cat': 'deaf',
    },
    // Urgence
    {'id': 'p-34', 'fr': 'Aidez-moi !', 'mg': 'Vonjeo aho!', 'cat': 'urgent'},
    {
      'id': 'p-35',
      'fr': 'Appelez la police',
      'mg': 'Antsoy ny polisy',
      'cat': 'urgent',
    },
    {
      'id': 'p-36',
      'fr': 'Appelez une ambulance',
      'mg': 'Antsoy ny ambulansy',
      'cat': 'urgent',
    },
    {'id': 'p-37', 'fr': 'Au feu !', 'mg': 'Misy afo!', 'cat': 'urgent'},
    {'id': 'p-38', 'fr': 'Danger', 'mg': 'Loza', 'cat': 'urgent'},
    {
      'id': 'p-39',
      'fr': 'Je suis perdu(e)',
      'mg': 'Very lalana aho',
      'cat': 'urgent',
    },
    {
      'id': 'p-40',
      'fr': 'Appelez ma famille',
      'mg': 'Antsoy ny fianakaviako',
      'cat': 'urgent',
    },
    // Santé
    {'id': 'p-41', 'fr': "J'ai mal", 'mg': 'Marary aho', 'cat': 'health'},
    {'id': 'p-42', 'fr': 'Médecin', 'mg': 'Dokotera', 'cat': 'health'},
    {'id': 'p-43', 'fr': 'Hôpital', 'mg': 'Hopitaly', 'cat': 'health'},
    {'id': 'p-44', 'fr': 'Pharmacie', 'mg': 'Farmasia', 'cat': 'health'},
    {'id': 'p-45', 'fr': 'Médicament', 'mg': 'Fanafody', 'cat': 'health'},
    {
      'id': 'p-46',
      'fr': "J'ai de la fièvre",
      'mg': "Voan'ny tazo aho",
      'cat': 'health',
    },
    {
      'id': 'p-47',
      'fr': 'Mal à la tête',
      'mg': 'Marary ny loha',
      'cat': 'health',
    },
    {
      'id': 'p-48',
      'fr': 'Mal au ventre',
      'mg': 'Marary ny kibo',
      'cat': 'health',
    },
    {
      'id': 'p-49',
      'fr': 'Mal aux dents',
      'mg': 'Marary ny nifiko',
      'cat': 'health',
    },
    {
      'id': 'p-50',
      'fr': 'Je ne me sens pas bien',
      'mg': 'Tsy salama aho',
      'cat': 'health',
    },
    // Besoins
    {'id': 'p-51', 'fr': "J'ai faim", 'mg': 'Noana aho', 'cat': 'needs'},
    {'id': 'p-52', 'fr': "J'ai soif", 'mg': 'Mangetaheta aho', 'cat': 'needs'},
    {'id': 'p-53', 'fr': 'Eau', 'mg': 'Rano', 'cat': 'needs'},
    {'id': 'p-54', 'fr': 'Nourriture', 'mg': 'Sakafo', 'cat': 'needs'},
    {'id': 'p-55', 'fr': 'Toilettes', 'mg': 'Toilety', 'cat': 'needs'},
    {'id': 'p-56', 'fr': "J'ai froid", 'mg': 'Mangatsiaka aho', 'cat': 'needs'},
    {'id': 'p-57', 'fr': "J'ai chaud", 'mg': 'Mafana aho', 'cat': 'needs'},
    {
      'id': 'p-58',
      'fr': 'Je suis fatigué(e)',
      'mg': 'Reraka aho',
      'cat': 'needs',
    },
    {
      'id': 'p-59',
      'fr': 'Je veux dormir',
      'mg': 'Te hatory aho',
      'cat': 'needs',
    },
    // Déplacement
    {
      'id': 'p-60',
      'fr': 'Où sont les toilettes ?',
      'mg': 'Aiza ny toilety?',
      'cat': 'move',
    },
    {
      'id': 'p-61',
      'fr': 'Je veux y aller',
      'mg': 'Te handeha any aho',
      'cat': 'move',
    },
    {'id': 'p-62', 'fr': 'Taxi', 'mg': 'Taxi', 'cat': 'move'},
    {
      'id': 'p-63',
      'fr': 'Arrêtez ici',
      'mg': 'Mijanona eto azafady',
      'cat': 'move',
    },
    {'id': 'p-64', 'fr': 'Tout droit', 'mg': 'Mandeha mahitsy', 'cat': 'move'},
    {'id': 'p-65', 'fr': 'À gauche', 'mg': 'Havia', 'cat': 'move'},
    {'id': 'p-66', 'fr': 'À droite', 'mg': 'Havanana', 'cat': 'move'},
    {'id': 'p-67', 'fr': "C'est loin", 'mg': 'Lavitra', 'cat': 'move'},
    {'id': 'p-68', 'fr': "C'est près", 'mg': 'Akaiky', 'cat': 'move'},
    // Argent
    {'id': 'p-69', 'fr': 'Combien ?', 'mg': 'Ohatrinona?', 'cat': 'money'},
    {
      'id': 'p-70',
      'fr': "C'est trop cher",
      'mg': 'Lafo loatra',
      'cat': 'money',
    },
    {
      'id': 'p-71',
      'fr': 'Je veux payer',
      'mg': 'Te handoa aho',
      'cat': 'money',
    },
    {
      'id': 'p-72',
      'fr': "Je n'ai pas d'argent",
      'mg': 'Tsy manana vola aho',
      'cat': 'money',
    },
    {'id': 'p-73', 'fr': 'Prix', 'mg': 'Vidiny', 'cat': 'money'},
    // Émotions / famille
    {'id': 'p-74', 'fr': "Je t'aime", 'mg': 'Tia anao aho', 'cat': 'feel'},
    {'id': 'p-75', 'fr': 'Je suis content(e)', 'mg': 'Faly aho', 'cat': 'feel'},
    {'id': 'p-76', 'fr': 'Je suis triste', 'mg': 'Malahelo aho', 'cat': 'feel'},
    {'id': 'p-77', 'fr': "J'ai peur", 'mg': 'Matahotra aho', 'cat': 'feel'},
    {
      'id': 'p-78',
      'fr': 'Je suis en colère',
      'mg': 'Tezitra aho',
      'cat': 'feel',
    },
    {'id': 'p-79', 'fr': 'Désolé(e)', 'mg': 'Miala tsiny', 'cat': 'feel'},
    {'id': 'p-80', 'fr': 'Maman', 'mg': 'Reny', 'cat': 'feel'},
    {'id': 'p-81', 'fr': 'Papa', 'mg': 'Ray', 'cat': 'feel'},
    {'id': 'p-82', 'fr': 'Enfant', 'mg': 'Ankizy', 'cat': 'feel'},
    {'id': 'p-83', 'fr': 'Ami', 'mg': 'Namana', 'cat': 'feel'},
    // Questions
    {'id': 'p-84', 'fr': 'Quoi ?', 'mg': 'Inona?', 'cat': 'ask'},
    {'id': 'p-85', 'fr': 'Qui ?', 'mg': 'Iza?', 'cat': 'ask'},
    {'id': 'p-86', 'fr': 'Où ?', 'mg': 'Aiza?', 'cat': 'ask'},
    {'id': 'p-87', 'fr': 'Pourquoi ?', 'mg': 'Fa maninona?', 'cat': 'ask'},
    {'id': 'p-88', 'fr': 'Quand ?', 'mg': 'Rahoviana?', 'cat': 'ask'},
    {'id': 'p-89', 'fr': 'Comment ?', 'mg': 'Ahoana?', 'cat': 'ask'},
    {
      'id': 'p-90',
      'fr': 'Quelle heure est-il ?',
      'mg': "Amin'ny firy izao?",
      'cat': 'ask',
    },
    {
      'id': 'p-91',
      'fr': 'Quel est votre nom ?',
      'mg': 'Iza no anaranao?',
      'cat': 'ask',
    },
  ];

  final List<Map<String, Object?>> signPosts = [
    {
      'id': 'sign-1',
      'author': 'Léa Martin',
      'title': "Bonjour, je m'appelle Léa : apprendre à se présenter",
      'language': 'LSF',
      'views': 32700,
      'likes': 1600,
      'comments': 2,
      'shares': 81,
      'liked': false,
      'aiGenerated': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/5/5e/Bonjour_Nm_1_1_1_-_Elix.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/5e/Bonjour_Nm_1_1_1_-_Elix.webm/500px-Bonjour_Nm_1_1_1_-_Elix.webm.jpg',
      'colors': [0xFFE8A9CF, 0xFF8E9BD6],
    },
    {
      'id': 'sign-2',
      'author': 'Sam Rivers',
      'title': 'Apprendre à signer et échanger en communauté',
      'language': 'ASL',
      'views': 18400,
      'likes': 940,
      'comments': 1,
      'shares': 40,
      'liked': false,
      'aiGenerated': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/d/d4/WIKITONGUES-_M%C3%B3nica_signing_Spanish_Sign_Language.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d4/WIKITONGUES-_M%C3%B3nica_signing_Spanish_Sign_Language.webm/960px-WIKITONGUES-_M%C3%B3nica_signing_Spanish_Sign_Language.webm.jpg',
      'colors': [0xFF9CC9E8, 0xFF6C8EDB],
    },
    {
      'id': 'sign-3',
      'author': 'Aina Rakoto',
      'title': 'Histoire signée : petits moments, grandes émotions',
      'language': 'LSM',
      'views': 54200,
      'likes': 3100,
      'comments': 1,
      'shares': 210,
      'liked': false,
      'aiGenerated': true,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/0/0e/WIKITONGUES-_Sofie_signing_Dutch_Sign_Language.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/0/0e/WIKITONGUES-_Sofie_signing_Dutch_Sign_Language.webm/960px-WIKITONGUES-_Sofie_signing_Dutch_Sign_Language.webm.jpg',
      'colors': [0xFFF2B8A2, 0xFFD97BA6],
    },
    {
      'id': 'sign-4',
      'author': 'Julien Dupont',
      'title': "L'alphabet dactylologique en langue des signes",
      'language': 'LSF',
      'views': 77900,
      'likes': 5200,
      'comments': 1,
      'shares': 530,
      'liked': false,
      'aiGenerated': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/d/d8/Alphabets_-_Ghanaian_Sign_Language.webm',
      'thumbnailUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d8/Alphabets_-_Ghanaian_Sign_Language.webm/960px-Alphabets_-_Ghanaian_Sign_Language.webm.jpg',
      'colors': [0xFFB7E0C2, 0xFF5FA8A0],
    },
  ];

  final Map<String, List<Map<String, Object?>>> signComments = {
    'sign-1': [
      {
        'id': 'c-1',
        'author': 'Miora',
        'text': 'Très clair pour apprendre à dire bonjour en LSF !',
        'createdAt': '2026-12-05T10:15:00.000Z',
      },
      {
        'id': 'c-2',
        'author': 'Tiana',
        'text': 'Merci beaucoup pour cette vidéo.',
        'createdAt': '2026-12-05T12:30:00.000Z',
      },
    ],
    'sign-2': [
      {
        'id': 'c-3',
        'author': 'Hery',
        'text': 'Super fluide, bravo !',
        'createdAt': '2026-12-05T14:00:00.000Z',
      },
    ],
    'sign-3': [
      {
        'id': 'c-4',
        'author': 'Koloina',
        'text': 'J’adore cette vidéo expressive.',
        'createdAt': '2026-12-05T16:20:00.000Z',
      },
    ],
    'sign-4': [
      {
        'id': 'c-5',
        'author': 'Lucas',
        'text': 'Parfait pour réviser tout l’alphabet.',
        'createdAt': '2026-12-05T18:05:00.000Z',
      },
    ],
  };

  final Set<String> savedSubtitleVideoIds = {};

  final List<Map<String, Object?>> subtitleVideos = [
    {
      'id': 'subvid-1',
      'title': "Journal en langue des signes : l'essentiel de la semaine",
      'cat': 'Actualité',
      'duration': '5:27',
      'minutesAgo': 35,
      'views': 12400,
      'featured': true,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/9/95/BSL_-_2020-2021_Scottish_Parliament_Annual_Report.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/95/BSL_-_2020-2021_Scottish_Parliament_Annual_Report.webm/960px-BSL_-_2020-2021_Scottish_Parliament_Annual_Report.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 6000,
          'text': 'Bonjour et bienvenue dans ce journal en langue des signes.',
        },
        {
          'startMs': 6000,
          'endMs': 14000,
          'text': 'Voici le résumé des décisions importantes de la semaine.',
        },
        {
          'startMs': 14000,
          'endMs': 24000,
          'text':
              'Les services publics renforcent leur accessibilité pour tous.',
        },
      ],
    },
    {
      'id': 'subvid-2',
      'title': "Nouveau service d'urgence et d'information pour les sourds",
      'cat': 'Société',
      'duration': '3:02',
      'minutesAgo': 120,
      'views': 9800,
      'featured': true,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/4/40/WIKITONGUES-Namibian_Sign_Language.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/40/WIKITONGUES-Namibian_Sign_Language.webm/960px-WIKITONGUES-Namibian_Sign_Language.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 7000,
          'text': "Découvrez comment communiquer facilement en cas d'urgence.",
        },
        {
          'startMs': 7000,
          'endMs': 16000,
          'text': 'Les messages visuels et SMS permettent une réponse rapide.',
        },
        {
          'startMs': 16000,
          'endMs': 26000,
          'text': 'Partagez ce dispositif avec vos proches de confiance.',
        },
      ],
    },
    {
      'id': 'subvid-3',
      'title': 'Prévention et santé publique : comprendre les bons gestes',
      'cat': 'Santé',
      'duration': '5:04',
      'minutesAgo': 300,
      'views': 15200,
      'featured': true,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/2/2a/Brain_Pop_in_ASL_Coronavirus.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2a/Brain_Pop_in_ASL_Coronavirus.webm/960px-Brain_Pop_in_ASL_Coronavirus.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 6000,
          'text':
              'Information santé présentée intégralement en langue des signes.',
        },
        {
          'startMs': 6000,
          'endMs': 15000,
          'text': 'Lavez-vous les mains régulièrement et consultez en cas de fièvre.',
        },
        {
          'startMs': 15000,
          'endMs': 25000,
          'text':
              'Des interprètes sont disponibles dans les centres partenaires.',
        },
      ],
    },
    {
      'id': 'subvid-4',
      'title': 'Météo et sécurité : se protéger lors des orages',
      'cat': 'Météo',
      'duration': '1:16',
      'minutesAgo': 60,
      'views': 7300,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/e/ee/Lightning_Safety_for_the_Deaf_and_Hard_of_Hearing_Community.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/e/ee/Lightning_Safety_for_the_Deaf_and_Hard_of_Hearing_Community.webm/960px-Lightning_Safety_for_the_Deaf_and_Hard_of_Hearing_Community.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 7000,
          'text': 'Alertes météo visuelles pour la communauté sourde et malentendante.',
        },
        {
          'startMs': 7000,
          'endMs': 16000,
          'text': 'En cas d’orage fort, mettez-vous à l’abri loin des arbres isolés.',
        },
        {
          'startMs': 16000,
          'endMs': 25000,
          'text':
              'Activez les alertes par flash lumineux et vibration sur SERA.',
        },
      ],
    },
    {
      'id': 'subvid-5',
      'title': 'Rentrée scolaire : accompagner les élèves sourds',
      'cat': 'Éducation',
      'duration': '7:21',
      'minutesAgo': 1500,
      'views': 6100,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/1/1b/Additional_Support_for_Learning_inquiry_-_report.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1b/Additional_Support_for_Learning_inquiry_-_report.webm/960px-Additional_Support_for_Learning_inquiry_-_report.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 7000,
          'text': "Soutien scolaire et droit à l'éducation accessible.",
        },
        {
          'startMs': 7000,
          'endMs': 15000,
          'text':
              'Chaque élève a droit aux sous-titres et à la langue des signes.',
        },
        {
          'startMs': 15000,
          'endMs': 25000,
          'text':
              'Les enseignants peuvent utiliser des supports visuels adaptés.',
        },
      ],
    },
    {
      'id': 'subvid-6',
      'title': 'Sport en langue des signes : vocabulaire et actualités',
      'cat': 'Sport',
      'duration': '0:06',
      'minutesAgo': 220,
      'views': 21800,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/1/1c/Armenian_Sign_Language_%28ArSL%29_-_%D5%BD%D5%BA%D5%B8%D6%80%D5%BF_-_sport.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/1c/Armenian_Sign_Language_%28ArSL%29_-_%D5%BD%D5%BA%D5%B8%D6%80%D5%BF_-_sport.webm/960px-Armenian_Sign_Language_%28ArSL%29_-_%D5%BD%D5%BA%D5%B8%D6%80%D5%BF_-_sport.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 3000,
          'text': 'Voici le signe pour le mot « Sport ».',
        },
        {
          'startMs': 3000,
          'endMs': 6000,
          'text':
              'Suivez les rencontres sportives avec sous-titres instantanés.',
        },
      ],
    },
    {
      'id': 'subvid-7',
      'title': 'Récit et culture en langue des signes américaine',
      'cat': 'Culture',
      'duration': '5:50',
      'minutesAgo': 2900,
      'views': 5400,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/1/19/The_Night_Before_Christmas_in_American_Sign_Language.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/19/The_Night_Before_Christmas_in_American_Sign_Language.webm/960px-The_Night_Before_Christmas_in_American_Sign_Language.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 8000,
          'text': 'Un conte traditionnel interprété avec expressivité en ASL.',
        },
        {
          'startMs': 8000,
          'endMs': 18000,
          'text':
              'La culture sourde valorise le rythme visuel et les expressions.',
        },
      ],
    },
    {
      'id': 'subvid-8',
      'title': 'Témoignage citoyen en langue des signes finnoise',
      'cat': 'Actualité',
      'duration': '3:34',
      'minutesAgo': 4300,
      'views': 11700,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/f/fc/WIKITONGUES-_Eetu_signing_Finnish_Sign_Language.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/f/fc/WIKITONGUES-_Eetu_signing_Finnish_Sign_Language.webm/960px-WIKITONGUES-_Eetu_signing_Finnish_Sign_Language.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 8000,
          'text': 'Eetu partage son quotidien et la place de sa langue natale.',
        },
        {
          'startMs': 8000,
          'endMs': 18000,
          'text': 'Chaque pays possède sa propre langue des signes vivante.',
        },
      ],
    },
    {
      'id': 'subvid-9',
      'title': "Apprendre l'alphabet signé pas à pas",
      'cat': 'Éducation',
      'duration': '1:24',
      'minutesAgo': 7200,
      'views': 33500,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/d/d1/Alphabets_-_Tanzanian_Sign_Language_-_TSL.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/d/d1/Alphabets_-_Tanzanian_Sign_Language_-_TSL.webm/960px-Alphabets_-_Tanzanian_Sign_Language_-_TSL.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 8000,
          'text': "Démonstration complète des lettres de l'alphabet avec les mains.",
        },
        {
          'startMs': 8000,
          'endMs': 18000,
          'text': 'Pratiquez chaque lettre lentement pour mémoriser la forme.',
        },
      ],
    },
    {
      'id': 'subvid-10',
      'title': 'Santé mentale : 10 signaux à surveiller',
      'cat': 'Santé',
      'duration': '8:25',
      'minutesAgo': 8600,
      'views': 14100,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/9/9c/10_Signs_Your_Mental_Health_is_Getting_Worse.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/9/9c/10_Signs_Your_Mental_Health_is_Getting_Worse.webm/960px-10_Signs_Your_Mental_Health_is_Getting_Worse.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 8000,
          'text': 'Prendre soin de son bien-être mental est essentiel au quotidien.',
        },
        {
          'startMs': 8000,
          'endMs': 18000,
          'text':
              "N'hésitez pas à demander de l'aide à un proche ou un médecin.",
        },
      ],
    },
    {
      'id': 'subvid-11',
      'title': 'Accessibilité et droits : rencontre en langue des signes',
      'cat': 'Société',
      'duration': '5:02',
      'minutesAgo': 10000,
      'views': 4200,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/4/4a/WIKITONGUES-_Loran_signing_Maltese_Sign_Language.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/4/4a/WIKITONGUES-_Loran_signing_Maltese_Sign_Language.webm/960px-WIKITONGUES-_Loran_signing_Maltese_Sign_Language.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 8000,
          'text': "Loran explique l'importance de la reconnaissance officielle des langues.",
        },
        {
          'startMs': 8000,
          'endMs': 18000,
          'text':
              'Des sous-titres clairs facilitent la participation citoyenne.',
        },
      ],
    },
    {
      'id': 'subvid-12',
      'title': 'Météo et climat : comprendre les signes météorologiques',
      'cat': 'Météo',
      'duration': '0:05',
      'minutesAgo': 12000,
      'views': 28900,
      'featured': false,
      'videoUrl': 'https://upload.wikimedia.org/wikipedia/commons/5/55/Armenian_Sign_Language_%28ArSL%29_-_%D5%A5%D5%B2%D5%A1%D5%B6%D5%A1%D5%AF_-_weather.webm',
      'imageUrl': 'https://thumb.wikimedia.org/wikipedia/commons/thumb/5/55/Armenian_Sign_Language_%28ArSL%29_-_%D5%A5%D5%B2%D5%A1%D5%B6%D5%A1%D5%AF_-_weather.webm/960px-Armenian_Sign_Language_%28ArSL%29_-_%D5%A5%D5%B2%D5%A1%D5%B6%D5%A1%D5%AF_-_weather.webm.jpg',
      'transcript': [
        {
          'startMs': 0,
          'endMs': 3000,
          'text': 'Signe météorologique : le temps qu’il fait.',
        },
        {
          'startMs': 3000,
          'endMs': 6000,
          'text': 'Restez attentif aux consignes en cas de mauvais temps.',
        },
      ],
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
    'language': 'Malagasy',
    'translationLanguage': 'Malagasy',
    'signLanguage': 'LSF',
    'voiceOn': true,
    'voiceSpeed': 0.5,
    'emergencyMessage':
        'Marenina aho. Soraty azafady na asehoy ahy izay tianao holazaina.',
    'emergencyContactPhone': '',
  };

  final List<Map<String, Object?>> contacts = [
    {'id': 'contact-1', 'name': 'Famille', 'phone': ''},
  ];

  final List<Map<String, Object?>> alertTemplates = [
    {
      'id': 'danger',
      'color': 0xFFD32F2F,
      'texts': {
        'mg': {
          'title': 'Loza',
          'description': 'Misy loza manakaiky ahy',
          'message': "Manana olana amin'ny fandrenesana aho. Misy loza. Vonjeo aho azafady.",
        },
        'fr': {
          'title': 'Danger',
          'description': 'Un danger près de moi',
          'message': "Je suis malentendant. Il y a un danger. Aidez-moi, s'il vous plaît.",
        },
        'en': {
          'title': 'Danger',
          'description': 'There is danger near me',
          'message': 'I am hard of hearing. There is a danger. Please help me.',
        },
      },
    },
    {
      'id': 'illness',
      'color': 0xFF7B1FA2,
      'texts': {
        'mg': {
          'title': 'Aretina',
          'description': 'Tsy salama aho, mila dokotera',
          'message': "Manana olana amin'ny fandrenesana aho. Tsy salama aho. Antsoy dokotera azafady.",
        },
        'fr': {
          'title': 'Maladie',
          'description': 'Je me sens mal',
          'message': "Je suis malentendant. Je me sens mal. Appelez un médecin, s'il vous plaît.",
        },
        'en': {
          'title': 'Illness',
          'description': 'I feel unwell',
          'message':
              'I am hard of hearing. I feel unwell. Please call a doctor.',
        },
      },
    },
    {
      'id': 'fire',
      'color': 0xFFE65100,
      'texts': {
        'mg': {
          'title': 'Afo',
          'description': 'Misy afo na setroka',
          'message': "Manana olana amin'ny fandrenesana aho. Misy afo mirehitra. Antsoy ny mpamonjy voina azafady.",
        },
        'fr': {
          'title': 'Incendie',
          'description': 'Du feu ou de la fumée',
          'message': "Je suis malentendant. Il y a un incendie. Appelez les pompiers, s'il vous plaît.",
        },
        'en': {
          'title': 'Fire',
          'description': 'Fire or smoke',
          'message': 'I am hard of hearing. There is a fire. Please call the fire brigade.',
        },
      },
    },
    {
      'id': 'accident',
      'color': 0xFF925F00,
      'texts': {
        'mg': {
          'title': 'Loza tsy nampoizina',
          'description': 'Misy olona naratra',
          'message': "Manana olana amin'ny fandrenesana aho. Misy olona naratra. Antsoy ny vonjy aina azafady.",
        },
        'fr': {
          'title': 'Accident',
          'description': 'Une personne est blessée',
          'message': "Je suis malentendant. Il y a un accident. Appelez les secours, s'il vous plaît.",
        },
        'en': {
          'title': 'Accident',
          'description': 'Someone is injured',
          'message': 'I am hard of hearing. There is an accident. Please call for help.',
        },
      },
    },
    {
      'id': 'security',
      'color': 0xFF1565C0,
      'texts': {
        'mg': {
          'title': 'Fandriampahalemana',
          'description': 'Tandindonin-doza na nisy nangalatra',
          'message': "Manana olana amin'ny fandrenesana aho. Tandindonin-doza aho. Antsoy ny polisy azafady.",
        },
        'fr': {
          'title': 'Sécurité',
          'description': 'Je suis menacé ou volé',
          'message': "Je suis malentendant. Je ne suis pas en sécurité. Appelez la police, s'il vous plaît.",
        },
        'en': {
          'title': 'Security',
          'description': 'I am threatened or robbed',
          'message':
              'I am hard of hearing. I am not safe. Please call the police.',
        },
      },
    },
    {
      'id': 'help',
      'color': 0xFF2E7D32,
      'texts': {
        'mg': {
          'title': 'Mila fanampiana',
          'description': 'Very aho na mila fanampiana',
          'message': "Manana olana amin'ny fandrenesana aho. Mila fanampiana aho. Soraty amiko azafady.",
        },
        'fr': {
          'title': "Besoin d'aide",
          'description': 'Je suis perdu ou bloqué',
          'message': "Je suis malentendant. J'ai besoin d'aide. Écrivez-moi, s'il vous plaît.",
        },
        'en': {
          'title': 'Need help',
          'description': 'I am lost or stuck',
          'message': 'I am hard of hearing. I need help. Please write to me.',
        },
      },
    },
  ];

  final Map<String, Object?> aboutInfo = {
    'appName': 'SERA',
    'tagline': 'SERA, mifandray tsy misy sakana',
    'description': 'SERA dia fampiharana finday natao ho an’ny olona marenina sy sarotra sofina. Manampy azy hahatakatra sy hiresaka amin’ny hafa izy, na aiza na aiza, tsy misy sakana.',
    'mission': 'Ny tanjonay: tsy hisy olona ho irery noho ny tsy fandrenesana. Ny fifandraisana no mampiray antsika.',
    'termsTitle': 'Fepetra fampiasana & Politikan’ny fiainana manokana',
    'termsBody':
        '1. Ny fampiharana SERA dia natao hanamora ny fifandraisana amin’ny alalan’ny soratra, sary, feo ary fiteny amin’ny tanana.\n\n'
        '2. Ny angon-drakitrao (kaonty, hafatra, laharana vonjy maika) dia ampiasaina ihany amin’ny fampandehanana ny serivisy.\n\n'
        '3. Azonao ovaina na fafana amin’ny fotoana rehetra ny fampandrenesana sy ny fifandraisana vonjy maika ao amin’ny Paramètres.',
  };

  final List<Map<String, Object?>> alerts = [];
  final List<Map<String, Object?>> conversations = [];
  final List<Map<String, Object?>> subtitleSessions = [];
  final List<Map<String, Object?>> speechEvents = [];

  var _nextSignId = 5;
  var _nextCommentId = 6;
  var _nextConversationId = 1;
  var _nextSubtitleId = 1;
  var _nextAlertId = 1;
  var _nextContactId = 2;
  var _nextNotifId = 5;

  String createSignId() => 'sign-${_nextSignId++}';
  String createCommentId() => 'c-${_nextCommentId++}';
  String createConversationId() => 'conversation-${_nextConversationId++}';
  String createSubtitleId() => 'subtitle-${_nextSubtitleId++}';
  String createAlertId() => 'alert-${_nextAlertId++}';
  String createContactId() => 'contact-${_nextContactId++}';
  String createNotifId() => 'notif-${_nextNotifId++}';

  int get unreadNotificationsCount =>
      notifications.where((n) => n['read'] != true).length;

  void addNotification({
    required String kind,
    required String title,
    required String message,
    String time = "À l'instant",
  }) {
    notifications.insert(0, {
      'id': createNotifId(),
      'kind': kind,
      'title': title,
      'message': message,
      'time': time,
      'read': false,
    });
  }
}
