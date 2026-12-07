# The `gsej` realm: the users the home apps (me-logger, later me-glipper and
# me-tracker) sign in with. Its OIDC endpoints are public at
# https://auth.gsej.co.uk/realms/gsej/ through hosted-caddy.
resource "keycloak_realm" "gsej" {
  realm        = "gsej"
  enabled      = true
  display_name = "gsej"

  # No self-signup for now. Turning it on later is this one setting (plus SMTP,
  # if signups should verify their email).
  registration_allowed = false

  login_with_email_allowed = true
  duplicate_emails_allowed = false
  remember_me              = true

  # Needs SMTP, which isn't set up yet.
  reset_password_allowed = false
  verify_email           = false

  # Plain HTTP is allowed only from private addresses; the public route is HTTPS.
  ssl_required = "external"

  password_policy = "length(12) and notUsername and notEmail"

  # Keycloak's own login session (single sign-on across the apps). Each app's
  # session cookie is separate and set in step 2.
  sso_session_idle_timeout = "168h" # 7 days
  sso_session_max_lifespan = "720h" # 30 days

  security_defenses {
    brute_force_detection {
      permanent_lockout                = false
      max_login_failures               = 10
      wait_increment_seconds           = 60
      max_failure_wait_seconds         = 900
      failure_reset_time_seconds       = 43200
      quick_login_check_milli_seconds  = 1000
      minimum_quick_login_wait_seconds = 60
    }
  }
}

resource "keycloak_user" "gsej" {
  realm_id = keycloak_realm.gsej.id
  username = "gsej"
  enabled  = true

  # Applied only when the user is created. temporary = true makes Keycloak ask
  # for a new password at first login, so the one in Terraform state is soon
  # useless.
  initial_password {
    value     = var.keycloak_gsej_initial_password
    temporary = true
  }
}
