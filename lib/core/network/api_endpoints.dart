class ApiEndpoints {
  static const health = '/';
  static const login = '/auth/login';
  static const signup = '/auth/signup';

  static const feedback = '/feedback';
  static String feedbackById(String id) => '/feedback/$id';
  static String reanalyze(String id) => '/feedback/$id/reanalyze';
  static String feedbackEvents(String id) => '/feedback/$id/events';
  static const importFeedback = '/import/feedback';

  static const stats = '/stats';

  static const tenant = '/tenant';
  static const suggestCategories = '/tenant/suggest-categories';
  static const rotatePublicKey = '/tenant/rotate-public-key';
  static const rotateApiKey = '/tenant/rotate-api-key';

  static const problems = '/problems';
  static String problemFeedback(int id) => '/problems/$id/feedback';
  static const rebuildProblems = '/problems/rebuild';

  static const ask = '/ask';
  static const askIndex = '/ask/index';
  static const askStatus = '/ask/status';
  static const faq = '/faq';

  static const entities = '/entities';
  static String entityById(int id) => '/entities/$id';

  static const team = '/team';
  static String teamById(int id) => '/team/$id';

  static const digestSend = '/digest/send';
}
