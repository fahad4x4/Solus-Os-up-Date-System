#!/usr/bin/env bash
# Routine eopkg + Flatpak maintenance for Solus.
# Author: Fahad ALGhathbar (فهد الغثبر) — MIT Licence
# Repository: https://github.com/fahad4x4/Solus-Os-up-Date-System

set -euo pipefail

VERSION="1.1.0"
PROG=${0##*/}
line="########################################################"

DRY_RUN=0
QUIET=0
LOG_FILE=""
steps_ok=0
warnings=0

# ---------- colours: only on a terminal, and never when NO_COLOR is set ----------
if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    C_OK=$'\033[0;32m'; C_WARN=$'\033[1;33m'; C_ERR=$'\033[0;31m'; C_N=$'\033[0m'
else
    C_OK=""; C_WARN=""; C_ERR=""; C_N=""
fi

note() { if (( QUIET == 0 )); then printf '%s\n' "$*"; fi; return 0; }
ok()   { if (( QUIET == 0 )); then printf '%s%s%s\n' "$C_OK" "$*" "$C_N"; fi; return 0; }
warn() { printf '%s%s%s\n' "$C_WARN" "$*" "$C_N" >&2; }
die()  { printf '%s%s%s\n' "$C_ERR" "$*" "$C_N" >&2; exit 1; }

usage() {
    cat <<EOF
${PROG} ${VERSION} — routine eopkg + Flatpak maintenance for Solus

Usage: ${PROG} [options]

Options:
  -h, --help        show this help and exit
  -V, --version     show the version and exit
  -n, --dry-run     print the commands without running them
  -l, --log FILE    append all output to FILE as well
  -q, --quiet       print warnings and errors only

Steps (fixed order):
  clean, configure-pending, rebuild-db, check, update-repo, upgrade,
  remove-orphans, flatpak update

Exit codes:
  0  every step succeeded
  2  finished, but at least one optional step warned
  *  the failing step's own exit code (the script stops there)
EOF
}

while (( $# )); do
    case $1 in
        -h|--help)    usage; exit 0 ;;
        -V|--version) printf '%s %s\n' "$PROG" "$VERSION"; exit 0 ;;
        -n|--dry-run) DRY_RUN=1 ;;
        -q|--quiet)   QUIET=1 ;;
        -l|--log)     [[ -n "${2:-}" ]] || die "--log needs a file path"; LOG_FILE=$2; shift ;;
        --log=*)      LOG_FILE=${1#*=} ;;
        *)            die "Unknown option: $1 (try: $PROG --help)" ;;
    esac
    shift
done

if [[ -n "$LOG_FILE" ]]; then
    [[ "$LOG_FILE" == */* ]] && [[ ! -d "${LOG_FILE%/*}" ]] && die "Log directory does not exist: ${LOG_FILE%/*}"
    touch "$LOG_FILE" 2>/dev/null || die "Cannot write to log file: $LOG_FILE"
    exec > >(tee -a "$LOG_FILE") 2>&1
fi

# Fail fast: no point asking for a password on a machine without eopkg.
command -v eopkg > /dev/null 2>&1 || die "Error: eopkg not found. This script is for Solus."

# ---------- privileges: asked for once, and not at all in a dry run ----------
if (( EUID == 0 )); then
    SUDO=()
elif (( DRY_RUN )); then
    SUDO=(sudo)
else
    command -v sudo > /dev/null 2>&1 || die "Error: run this script as root or install sudo."
    note "This script needs root privileges; asking for your sudo password once."
    sudo -v || die "Error: could not get sudo privileges."
    SUDO=(sudo)
fi

# Version of the running kernel package, used to decide whether to suggest a reboot.
kernel_version() {
    eopkg info linux-current 2>/dev/null | awk '/^Version:/ {print $2; exit}' || true
}
kernel_before=""
(( DRY_RUN )) || kernel_before="$(kernel_version)"

# step "Title" command...  -> stops the script if the command fails
step() {
    local title=$1
    shift
    note ""
    note "$title"
    if (( DRY_RUN )); then
        if (( ${#SUDO[@]} )); then note "  would run: sudo $*"; else note "  would run: $*"; fi
        note "$line"
        return 0
    fi
    local rc=0
    "${SUDO[@]}" "$@" || rc=$?
    if (( rc == 0 )); then
        ok "OK: $title"
        steps_ok=$(( steps_ok + 1 ))
    else
        printf '%s\n' "${C_ERR}Error: '$title' failed (exit code $rc): $*${C_N}" >&2
        printf '%s\n' "Stopping. Fix the problem above and run the script again." >&2
        exit "$rc"
    fi
    note "$line"
}

# optional_step "Title" command...  -> warns and continues if the command fails
optional_step() {
    local title=$1
    shift
    note ""
    note "$title"
    if (( DRY_RUN )); then
        if (( ${#SUDO[@]} )); then note "  would run: sudo $*"; else note "  would run: $*"; fi
        note "$line"
        return 0
    fi
    local rc=0
    "${SUDO[@]}" "$@" || rc=$?
    if (( rc == 0 )); then
        ok "OK: $title"
        steps_ok=$(( steps_ok + 1 ))
    else
        printf '%s\n' "${C_WARN}Warning: '$title' failed (exit code $rc): $*${C_N}" >&2
        warnings=$(( warnings + 1 ))
    fi
    note "$line"
}

# Clear stale locks first so a lock left by an interrupted run cannot block the steps below.
step "Clean" eopkg clean -y
# Finish configuring any packages left half-installed by an interrupted run.
step "Configure-pending" eopkg configure-pending
step "Rebuild-db" eopkg rebuild-db -y
# A failed check (e.g. an edited config file) should not stop updates; report it instead.
optional_step "Check" eopkg check
step "Update-repo" eopkg update-repo -y
step "Upgrade" eopkg upgrade -y
step "Remove" eopkg rmo -y

if command -v flatpak > /dev/null 2>&1; then
    optional_step "Flatpak Update" flatpak update -y
else
    note ""
    note "Flatpak not installed; skipping Flatpak Update."
    note "$line"
fi

# ---------- summary ----------
reboot_hint=0
if (( DRY_RUN == 0 )); then
    kernel_after="$(kernel_version)"
    if [[ -n "$kernel_before" && -n "$kernel_after" && "$kernel_before" != "$kernel_after" ]]; then
        reboot_hint=1
    fi
fi
if [[ -e /run/reboot-required ]]; then
    reboot_hint=1
fi

if (( DRY_RUN )); then
    ok "Dry run finished in ${SECONDS}s: nothing was changed."
    exit 0
fi

note ""
if (( reboot_hint )); then
    warn "Reboot recommended: the kernel or core system packages were upgraded."
fi

if (( warnings > 0 )); then
    warn "Finished with $warnings warning(s) after ${SECONDS}s ($steps_ok step(s) OK); see the messages above."
    exit 2
fi
ok "All $steps_ok steps completed successfully in ${SECONDS}s."
