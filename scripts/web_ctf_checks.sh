#!/usr/bin/env bash
set -euo pipefail

test_id="${1:-}"
base_url="${BASE_URL:-}"
test_path="${TEST_PATH:-/}"
cookie_a="${COOKIE_A:-}"
cookie_b="${COOKIE_B:-}"
object_path_a="${OBJECT_PATH_A:-}"
object_path_b="${OBJECT_PATH_B:-}"
param="${PARAM:-q}"
callback_url="${CALLBACK_URL:-}"

need_base() {
    if [[ -z "$base_url" ]]; then
        printf 'Set BASE_URL, for example https://ctf.example\n' >&2
        exit 2
    fi
}

manual() {
    printf 'Manual-only test %s. Use a disposable CTF account and follow the report steps.\n' "$test_id"
    exit 0
}

fetch_headers() {
    need_base
    curl -sS -D - -o /dev/null "$base_url$test_path"
}

case "$test_id" in
    RECON-01)
        need_base
        curl -sS -D - -o /dev/null "$base_url/"
        ;;
    RECON-02)
        need_base
        for item in robots.txt sitemap.xml .well-known/security.txt; do
            curl -sS -o /dev/null -w "$item %{http_code}\n" "$base_url/$item"
        done
        ;;
    RECON-03)
        need_base
        curl -sS -i -X OPTIONS "$base_url$test_path"
        ;;
    RECON-04)
        host="${HOST:-}"
        if [[ -z "$host" ]]; then
            printf 'Set HOST to the authorized hostname\n' >&2
            exit 2
        fi
        openssl s_client -connect "$host:443" -servername "$host" -brief </dev/null
        ;;
    RECON-05)
        fetch_headers
        ;;
    RECON-06)
        need_base
        curl -sS -i -H 'Origin: https://origine-inconnue.invalid' -H "Cookie: $cookie_a" "$base_url$test_path"
        ;;
    RECON-07)
        need_base
        curl -sS -D - -o /dev/null -H "Cookie: $cookie_a" "$base_url$test_path"
        ;;
    RECON-08)
        need_base
        curl -sS -i "$base_url$test_path?probe=%25"
        ;;
    AUTH-01|AUTH-02|AUTH-03|AUTH-04|AUTH-06|AUTH-08)
        manual
        ;;
    AUTH-05)
        need_base
        curl -sS -D - -o /dev/null "$base_url/login"
        ;;
    AUTH-07)
        token="${JWT_TEST:-}"
        if [[ -z "$token" ]]; then
            printf 'Set JWT_TEST to a test token; this decodes locally and does not verify its signature\n' >&2
            exit 2
        fi
        python3 -c 'import base64,sys; t=sys.argv[1].split("."); dec=lambda s:base64.urlsafe_b64decode(s+"="*((4-len(s)%4)%4)); print(dec(t[0]).decode()); print(dec(t[1]).decode())' "$token"
        ;;
    ACCESS-01)
        need_base
        if [[ -z "$cookie_a" || -z "$object_path_b" ]]; then
            printf 'Set COOKIE_A and OBJECT_PATH_B for test accounts\n' >&2
            exit 2
        fi
        curl -sS -i -H "Cookie: $cookie_a" "$base_url$object_path_b"
        ;;
    ACCESS-02)
        manual
        ;;
    ACCESS-03)
        need_base
        curl -sS -i -H "Cookie: $cookie_a" "$base_url/admin"
        ;;
    ACCESS-04)
        need_base
        curl -sS -i -X OPTIONS -H "Cookie: $cookie_a" "$base_url$test_path"
        ;;
    ACCESS-05)
        need_base
        curl -sS -i -H "Cookie: $cookie_a" "$base_url$test_path"
        ;;
    ACCESS-06)
        need_base
        tenant_path="${TENANT_B_PATH:-}"
        if [[ -z "$tenant_path" ]]; then
            printf 'Set TENANT_B_PATH to an in-scope test tenant route\n' >&2
            exit 2
        fi
        curl -sS -i -H "Cookie: $cookie_a" "$base_url$tenant_path"
        ;;
    CSRF-01|CSRF-02|XSS-02|INJ-06|XML-01|LOGIC-02|LOGIC-03|LOGIC-04)
        manual
        ;;
    CSRF-03)
        need_base
        curl -sS -D - -o /dev/null "$base_url/login"
        ;;
    BROWSER-01)
        need_base
        curl -sS -D - -o /dev/null -H "Cookie: $cookie_a" "$base_url/account"
        ;;
    XSS-01)
        need_base
        curl -sS -G "$base_url/search" --data-urlencode "$param=<xss-probe-481>"
        ;;
    XSS-03)
        need_base
        curl -sS "$base_url/" | rg -n 'innerHTML|outerHTML|document.write|eval\(' || true
        ;;
    INJ-01)
        need_base
        curl -sS -G "$base_url/search" --data-urlencode "$param='"
        ;;
    INJ-02)
        need_base
        curl -sS -i -G "$base_url/api/search" --data-urlencode 'filter[$ne]=null'
        ;;
    INJ-03)
        manual
        ;;
    INJ-04)
        need_base
        curl -sS -G "$base_url/preview" --data-urlencode 'name={{7*7}}'
        ;;
    INJ-05)
        need_base
        curl -sS -i -G "$base_url/search" --data-urlencode "$param=test" --data-urlencode "$param=autre"
        ;;
    FILE-01)
        manual
        ;;
    FILE-02)
        need_base
        canary_path="${FILE_CANARY_PATH:-}"
        if [[ -z "$canary_path" ]]; then
            printf 'Set FILE_CANARY_PATH to the challenge-provided canary path\n' >&2
            exit 2
        fi
        curl -sS -i -G "$base_url/download" --data-urlencode "file=$canary_path"
        ;;
    FILE-03)
        archive="${ARCHIVE_TEST:-}"
        if [[ -z "$archive" ]]; then
            printf 'Set ARCHIVE_TEST to a local test archive; only lists its contents\n' >&2
            exit 2
        fi
        unzip -l "$archive"
        ;;
    SSRF-01)
        need_base
        if [[ -z "$callback_url" ]]; then
            printf 'Set CALLBACK_URL to a callback endpoint you control\n' >&2
            exit 2
        fi
        curl -sS -i -G "$base_url/fetch" --data-urlencode "url=$callback_url"
        ;;
    API-01)
        need_base
        curl -sS -i "$base_url/openapi.json"
        ;;
    API-02)
        need_base
        token_a="${TOKEN_A:-}"
        object_id_b="${OBJECT_ID_B:-}"
        if [[ -z "$token_a" || -z "$object_id_b" ]]; then
            printf 'Set TOKEN_A and OBJECT_ID_B to test values\n' >&2
            exit 2
        fi
        curl -sS -i -H "Authorization: Bearer $token_a" "$base_url/api/orders/$object_id_b"
        ;;
    API-03|DATA-01)
        need_base
        token_a="${TOKEN_A:-}"
        if [[ -n "$token_a" ]]; then
            curl -sS -i -H "Authorization: Bearer $token_a" "$base_url/api/me"
        else
            curl -sS -i -H "Cookie: $cookie_a" "$base_url/api/me"
        fi
        ;;
    API-04)
        need_base
        curl -sS -i -G "$base_url/api/items" --data-urlencode 'limit=10'
        ;;
    API-05)
        need_base
        curl -sS -i -X POST "$base_url/graphql" -H 'Content-Type: application/json' --data '{"query":"{ __typename }"}'
        ;;
    API-06)
        manual
        ;;
    API-07)
        need_base
        token_a="${TOKEN_A:-}"
        if [[ -z "$token_a" ]]; then
            printf 'Set TOKEN_A to a test API token\n' >&2
            exit 2
        fi
        curl -sS -i -H "Authorization: Bearer $token_a" "$base_url/api/me"
        ;;
    LOGIC-01)
        need_base
        curl -sS -i -H "Cookie: $cookie_a" "$base_url/cart"
        ;;
    AVAIL-01)
        need_base
        for attempt in 1 2 3; do
            curl -sS -o /dev/null -w '%{http_code}\n' "$base_url/api/status"
            sleep 1
        done
        ;;
    LOG-01)
        need_base
        curl -sS -i -H 'X-Request-ID: ctf-test-log-001' -H "Cookie: $cookie_a" "$base_url/admin"
        ;;
    CLIENT-01|CLIENT-03)
        need_base
        curl -sS "$base_url/" | rg -n -i 'api[_-]?key|secret|token|password|postMessage|localStorage|sessionStorage' || true
        ;;
    CLIENT-02)
        need_base
        curl -sS -o /dev/null -w '%{http_code}\n' "$base_url/main.js.map"
        ;;
    SUPPLY-01)
        need_base
        curl -sS "$base_url/" | rg -o 'https?://[^" ]+\.js[^" ]*' || true
        ;;
    *)
        printf 'Usage: %s TEST-ID\n' "$0"
        printf 'IDs: RECON-01..08 AUTH-01..08 ACCESS-01..06 CSRF-01..03 BROWSER-01 XSS-01..03 INJ-01..06 FILE-01..03 SSRF-01 XML-01 API-01..07 LOGIC-01..04 AVAIL-01 LOG-01 CLIENT-01..03 DATA-01 SUPPLY-01\n'
        exit 2
        ;;
esac
