/// Where this build of the app finds Mano's services, passed in at composition time.
final class ManoConfig {
  const ManoConfig({
    required this.gatewayGraphQlUrl,
    required this.appRole,
    this.authApiDomain,
    this.approveIdentityChecks = false,
    this.googleServerClientId,
    this.inviteLinkBase = 'https://manoapp.co/r/',
    this.sentryDsn,
    this.sentryEnvironment = 'development',
    this.pushNotificationsEnabled = false,
    this.projectsEnabled = false,
  });

  /// Builds the config from the dart-defines (`config/*.json`, `.env`); see [manoEnvironment].
  factory ManoConfig.fromEnv(
    Map<String, String> env, {
    required String appRole,
  }) {
    String? value(String key) {
      final v = env[key]?.trim();
      return v == null || v.isEmpty ? null : v;
    }

    final gateway = value('MANO_GATEWAY');
    if (gateway == null) {
      throw StateError(
        'MANO_GATEWAY is missing: run with '
        '--dart-define-from-file=../../config/dev.json '
        '(add --dart-define-from-file=.env for personal overrides)',
      );
    }
    final inviteBase = value('MANO_INVITE_LINK_BASE');
    return ManoConfig(
      gatewayGraphQlUrl: gateway,
      appRole: appRole,
      authApiDomain: value('SUPERTOKENS_API_DOMAIN'),
      googleServerClientId: value('GOOGLE_SERVER_CLIENT_ID'),
      approveIdentityChecks: value('MANO_APPROVE_IDENTITY') == 'true',
      inviteLinkBase: inviteBase ?? 'https://manoapp.co/r/',
      sentryDsn: value('SENTRY_DSN'),
      sentryEnvironment: value('SENTRY_ENVIRONMENT') ?? 'development',
      pushNotificationsEnabled: value('PUSH_NOTIFICATIONS') == 'true',
      projectsEnabled: value('MANO_PROJECTS') == 'true',
    );
  }

  /// The GraphQL endpoint of `mano-gateway`.
  final String gatewayGraphQlUrl;

  /// The `ManoRole` this app signs new accounts up as.
  final String appRole;

  /// The SuperTokens API domain; `null` leaves sign-in unconfigured.
  final String? authApiDomain;

  /// Debug only: the mock identity check approves at once, so the gate can be walked.
  final bool approveIdentityChecks;

  /// mano-auth's Google web client ID, the audience of Google id tokens; `null` turns Google off.
  final String? googleServerClientId;

  /// Where a professional's invite link points; the code is appended.
  final String inviteLinkBase;

  /// Where crashes are reported; `null`, as in dev and tests, reports nothing.
  final String? sentryDsn;

  /// The Sentry environment errors are filed under.
  final String sentryEnvironment;

  /// Whether this build initializes Firebase Messaging; off in tests and
  /// builds without Firebase's native config files.
  final bool pushNotificationsEnabled;

  /// Whether this build offers large projects and the coins that pay for their leads.
  final bool projectsEnabled;

  /// The link a professional shares to invite a colleague.
  Uri inviteLink(String code) =>
      Uri.parse(inviteLinkBase).resolve(Uri.encodeComponent(code));

  /// The gateway's `graphql-transport-ws` socket, beside the GraphQL endpoint.
  String get gatewaySubscriptionUrl {
    final http = Uri.parse(gatewayGraphQlUrl);
    return http
        .replace(
          scheme: http.scheme == 'https' ? 'wss' : 'ws',
          path: '/subscription',
        )
        .toString();
  }
}
