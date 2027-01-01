#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'EOF'
Usage: capture.sh URL OUTPUT.png [capture options]
Options: -width=PX -height=PX -full-page -ready-selector=CSS
         -output-width=PX -output-height=PX -profile=NAME
EOF
}

if [[ ${1:-} == --help || ${1:-} == -h ]]; then
  usage
  exit 0
fi
if (( $# < 2 )) || [[ -z $2 ]]; then
  usage >&2
  exit 2
fi

url=$1
output=$2
shift 2
case $url in
  http://*|https://*) ;;
  *) printf 'Use an HTTP or HTTPS URL.\n' >&2; exit 2 ;;
esac
for option in "$@"; do
  case $option in
    -width=*|-height=*|-full-page|-ready-selector=*|-output-width=*|-output-height=*|-profile=*) ;;
    *) printf 'Unsupported capture option: %s\n' "$option" >&2; exit 2 ;;
  esac
done

[[ $output = /* ]] || output="$PWD/$output"
if [[ -d $output || $output == */ ]]; then
  printf 'Output must be a file path: %s\n' "$output" >&2
  exit 2
fi

docker_args=(
  --rm --read-only --shm-size=512m --log-driver=none
  --cap-drop=ALL --security-opt=no-new-privileges
  --tmpfs /work:uid=10001,gid=10001,mode=700 --tmpfs /tmp
  -e TINI_KILL_PROCESS_GROUP=1
)
if [[ -n ${WEBCAPPI_NETWORK:-} ]]; then
  docker_args+=(--network "$WEBCAPPI_NETWORK")
fi
if [[ -n ${WEBCAPPI_SECCOMP_PROFILE:-} ]]; then
  docker_args+=(--security-opt "seccomp=$WEBCAPPI_SECCOMP_PROFILE")
fi
if [[ -n ${WEBCAPPI_APPARMOR_PROFILE:-} ]]; then
  docker_args+=(--security-opt "apparmor=$WEBCAPPI_APPARMOR_PROFILE")
fi
if [[ -n ${WEBCAPPI_CONFIG:-} ]]; then
  config=$WEBCAPPI_CONFIG
  [[ $config = /* ]] || config="$PWD/$config"
  docker_args+=(--mount "type=bind,source=$config,target=/etc/webcappi/config.json,readonly")
fi
if [[ -n ${WEBCAPPI_BUNDLES:-} ]]; then
  bundles=$WEBCAPPI_BUNDLES
  [[ $bundles = /* ]] || bundles="$PWD/$bundles"
  docker_args+=(--mount "type=bind,source=$bundles,target=/bundles,readonly")
fi

temporary=$(mktemp "${output%/*}/.webcappi.XXXXXXXX")
trap 'rm -f -- "$temporary"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

docker run "${docker_args[@]}" -- "${WEBCAPPI_IMAGE:-ghcr.io/dayflower/webcappi:0.2.0}" \
  sh -ec '
    config=/etc/webcappi/config.json
    if [ ! -e "$config" ]; then
      config=/work/config.json
      printf "{}\n" > "$config"
    fi
    webcappi capture -config "$config" -out /work/capture.png "$@" >&2
    cat /work/capture.png
  ' sh "-url=$url" "$@" > "$temporary"

mv -f -- "$temporary" "$output"
printf '%s\n' "$output"
