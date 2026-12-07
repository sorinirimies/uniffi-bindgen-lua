#!/usr/bin/env nu
# ──────────────────────────────────────────────────────────────────────────────
# uniffi-bindgen-lua — Mirror the default branch and tags to Codeberg
# ──────────────────────────────────────────────────────────────────────────────
# Used by .github/workflows/mirror-codeberg.yml (GitHub only). Needs
# CODEBERG_TOKEN, CODEBERG_USER, BRANCH and GITHUB_REPOSITORY. Without a token it
# only prints a notice.
#
# Usage: nu scripts/ci/mirror_codeberg.nu
# ──────────────────────────────────────────────────────────────────────────────

# The basic-auth header value for `user` and `token`.
export def basic_auth [user: string, token: string]: nothing -> string {
    $"($user):($token)" | encode base64
}

def main [] {
    let token = $env.CODEBERG_TOKEN? | default ""
    if ($token | is-empty) {
        print "::notice::CODEBERG_TOKEN is not set: nothing mirrored"
        return
    }
    let basic = basic_auth $env.CODEBERG_USER $token
    print $"::add-mask::($basic)"
    let branch = $env.BRANCH
    ^git -c $"http.extraheader=Authorization: Basic ($basic)" push $"https://codeberg.org/($env.GITHUB_REPOSITORY).git" $"refs/remotes/origin/($branch):refs/heads/($branch)" --tags
}
