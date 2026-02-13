#!/usr/bin/env bash
# Minimal setup script to install and configure a GitHub Actions self-hosted runner
# Usage: ./setup-runner.sh <owner/repo> <registration_token> <runner_name> <labels>

set -euo pipefail

REPO=${1:-}
TOKEN=${2:-}
RUNNER_NAME=${3:-agent-vm}
LABELS=${4:-self-hosted,linux,agent-runner}
RUNNER_VERSION=${RUNNER_VERSION:-2.314.1}

if [ -z "$REPO" ] || [ -z "$TOKEN" ]; then
  echo "Usage: $0 <owner/repo> <registration_token> [runner_name] [labels]"
  exit 2
fi

ROOT_DIR="$PWD/actions-runner"
mkdir -p "$ROOT_DIR"
cd "$ROOT_DIR"

TAR_NAME="actions-runner-linux-x64-${RUNNER_VERSION}.tar.gz"
DOWNLOAD_URL="https://github.com/actions/runner/releases/download/v${RUNNER_VERSION}/${TAR_NAME}"

if [ ! -f "./config.sh" ]; then
  echo "Downloading runner ${RUNNER_VERSION}..."
  curl -fsSL -o "$TAR_NAME" "$DOWNLOAD_URL"
  tar xzf "$TAR_NAME"
fi

echo "Configuring runner for https://github.com/${REPO}"
./config.sh --url "https://github.com/${REPO}" --token "$TOKEN" --name "$RUNNER_NAME" --labels "$LABELS" --work _work

cat <<'EOF'
Runner configured.

To test run in the foreground:
  ./run.sh

To install and run as a service (Linux systemd):
  sudo ./svc.sh install
  sudo ./svc.sh start

When finished you can remove the runner with config.sh remove --token <token>
EOF
