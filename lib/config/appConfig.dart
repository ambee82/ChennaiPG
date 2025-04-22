enum Environments { DEVELOPMENT, UAT, PRO }

class APIConfig {
  static Environments? environmentBuild;

  static String urlsConfig() {
    switch (environmentBuild) {
      case Environments.DEVELOPMENT:
        return "http://hovee.in/app-development/public/api/";
      case Environments.UAT:
        return "https://hoveerent.com/dev/api/public/api/";
      case Environments.PRO:
        return "https://hoveerent.com/api/public/api/"; //https://hoveerent.com/api/public/api/   https://api.hoveerent.com/api/
      default:
        return "https://hoveerent.com/api/public/api/";
    }
  }

  static String environmentConfig() {
    switch (environmentBuild) {
      case Environments.DEVELOPMENT:
        return "DEVELOPMENT";
      case Environments.UAT:
        return "UAT";
      case Environments.PRO:
        return "PRO";
      default:
        return "UAT";
    }
  }
}
