# Security

Foodie is a completed university project. There are no supported releases or scheduled
security updates. Use an isolated development project, test accounts and non-sensitive
photos. Review the client and database policies before considering a wider deployment.

- Flutter bundles `.env`. Only the project URL and client publishable key belong there.
- The account switcher stores session data in shared preferences. Use a dedicated test
  device or simulator. Revoke test sessions and clear local app data after use.
- All four image buckets serve public URLs. A private collection does not make the
  underlying image private. Do not upload private media.
- This client can send notifications and submit content directly. The reconstructed
  development policies do not provide abuse prevention, rate limiting or a moderation service.
- The sign-up form can check username availability. Email confirmation is handled by
  Supabase Auth. The compatibility function does not expose other users' email addresses.

If you discover exposed data, contact the affected project owner privately. Revoke affected
credentials or sessions before cleaning up files. Keep tokens, addresses, private screenshots
and database dumps out of public issues. If GitHub's **Report a vulnerability** option is
available under **Security**, use it for a private report.
