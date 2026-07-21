#!/usr/bin/env bash
set -euo pipefail

usage() {
    cat <<EOF

Usage: $0 <command> [path] [options]

Commands:
  audit        Check venv packages for known vulnerabilities
  outdated     List outdated packages in venv
  self-check   Check this tool's own venv for outdated packages
  self-update  Reinstall this tool's venv from scratch

Arguments:
  path         Path to venv directory (default: auto-detect .venv, venv, .)

Options (audit only):
  --ignore-vuln ID   Ignore given vulnerability ID (repeatable)

Examples:
  $0 audit
  $0 audit /path/to/venv
  $0 audit --ignore-vuln PYSEC-2026-2132
  $0 audit .venv --ignore-vuln PYSEC-2026-2132 --ignore-vuln PYSEC-2025-1111
  $0 outdated .venv

EOF
}

VENV="${HOME}/.venv-pip-check"
PIP="${VENV}/bin/pip"
PIPAUDIT="${VENV}/bin/pip-audit"

install_pip_audit() {
    python3 -m venv "${VENV}"
    "${PIP}" install --upgrade pip
    "${PIP}" install pip-audit
    [[ -f "${PIPAUDIT}" ]] || { echo "pip-audit install failed"; exit 1; }
}

resolve_dir() {
    local dir="$1"
    if [[ -n "${dir}" ]]; then
        for cand in "${dir}" "${dir}/.venv" "${dir}/venv"; do
            [[ -f "${cand}/bin/pip" ]] && { printf '%s' "${cand}"; return; }
        done
        echo "no venv found under '${dir}' (tried ., .venv, venv)"; exit 1
    fi
    for cand in .venv venv .; do
        [[ -f "${cand}/bin/pip" ]] && { printf '%s' "${cand}"; return; }
    done
    echo "no venv found (tried .venv, venv, .)"; exit 1
}

# install pip-audit if missing
[[ ! -f "${PIPAUDIT}" ]] && install_pip_audit

case "${1:-}" in

    -h|--help)
        usage; exit 0
        ;;

    self-update)
        rm -rf "${VENV}"
        install_pip_audit
        ;;

    audit)
        shift
        dir_arg=""
        ignore_args=()
        while [[ $# -gt 0 ]]; do
            case "$1" in
                --ignore-vuln)
                    [[ -n "${2:-}" ]] || { echo "--ignore-vuln requires an ID"; exit 1; }
                    ignore_args+=(--ignore-vuln "$2")
                    shift 2
                    ;;
                *)
                    dir_arg="$1"
                    shift
                    ;;
            esac
        done
        DIR="$(resolve_dir "${dir_arg}")"
        freeze="$("${DIR}/bin/pip" freeze)" || { echo "pip freeze failed in '${DIR}'"; exit 1; }
        [[ -n "${freeze}" ]] || { echo "no packages found in '${DIR}'"; exit 0; }
        if ! audit_out=$("${PIPAUDIT}" "${ignore_args[@]}" -r <(printf '%s\n' "${freeze}") 2>&1); then
            echo "${audit_out}"
        fi
        ;;

    outdated)
        DIR="$(resolve_dir "${2:-}")"
        "${DIR}/bin/pip" list --outdated
        ;;

    self-check)
        "$0" outdated "${VENV}"
        ;;

    *)
        usage; exit 1

esac
