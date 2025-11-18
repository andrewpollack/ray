# syntax=docker/dockerfile:1.3-labs

# Devcontainer for Ray development on ARM64 machines

ARG BASE_IMAGE="ubuntu:22.04"
FROM ${BASE_IMAGE}

ENV TZ=America/Los_Angeles
ENV LC_ALL=C.UTF-8
ENV LANG=C.UTF-8
ENV DEBIAN_FRONTEND=noninteractive

ARG PYTHON_VERSION=3.11
ARG MINIFORGE_VERSION=24.11.3-0
ARG BAZELISK_VERSION=v1.16.0
ARG NVM_VERSION=v0.39.0
ARG NODE_VERSION=14

ARG RAY_UID=1000
ARG RAY_GID=1000

# Force all future RUN to use bash, not sh. Used for Conda
SHELL ["/bin/bash", "-lc"]
ENV CC=clang CXX=clang++

############################################################
# System packages, clang, user setup
############################################################
RUN <<'EOF'
set -euo pipefail

apt-get update -y
apt-get install -y --no-install-recommends \
    sudo tzdata git wget curl build-essential cmake gdb pkg-config \
    zlib1g-dev libjemalloc-dev libssl-dev libffi-dev libbz2-dev \
    libreadline-dev libsqlite3-dev libncurses5-dev libncursesw5-dev \
    xz-utils tk-dev liblzma-dev libxml2-dev libxmlsec1-dev \
    software-properties-common \
    clang-12 clang++-12 clang-format-12 clang-tidy-12 \
    tmux screen rsync netbase openssh-client gnupg unzip psmisc \
    vim nano htop graphviz redis-server shellcheck jq tree \
    ca-certificates

# Set up alternatives to use Clang 12 as default
update-alternatives --install /usr/bin/clang clang /usr/bin/clang-12 100
update-alternatives --install /usr/bin/clang++ clang++ /usr/bin/clang++-12 100

ln -snf "/usr/share/zoneinfo/$TZ" /etc/localtime
echo "$TZ" > /etc/timezone

# Create ray user
groupadd -g "${RAY_GID}" ray || true
useradd -ms /bin/bash -d /home/ray -u "${RAY_UID}" -g "${RAY_GID}" ray
usermod -aG sudo ray
echo 'ray ALL=NOPASSWD: ALL' >> /etc/sudoers

# Create workspace directory with proper permissions
mkdir -p /workspaces/ray
chown -R "${RAY_UID}:${RAY_GID}" /workspaces

# Clean up
apt-get clean
rm -rf /var/lib/apt/lists/*

EOF

############################################################
# Normalize architecture once
############################################################
RUN <<'EOF'
set -euo pipefail

ARCH_RAW="$(uname -m)"
case "$ARCH_RAW" in
  aarch64|arm64)
      echo "aarch64" > /arch.txt
      echo "arm64" > /bazel_arch.txt
      ;;
  x86_64|amd64)
      echo "x86_64" > /arch.txt
      echo "amd64" > /bazel_arch.txt
      ;;
  *)
      echo "Unsupported arch: $ARCH_RAW" >&2
      exit 1
      ;;
esac
EOF

############################################################
# Conda / Miniforge
############################################################
USER ray
ENV HOME=/home/ray
WORKDIR /home/ray

RUN <<'EOF'
set -euo pipefail

ARCH="$(cat /arch.txt)"

curl -fsSL \
  "https://github.com/conda-forge/miniforge/releases/download/${MINIFORGE_VERSION}/Miniforge3-${MINIFORGE_VERSION}-Linux-${ARCH}.sh" \
  -o /tmp/miniforge.sh

bash /tmp/miniforge.sh -b -u -p "$HOME/anaconda3"
rm /tmp/miniforge.sh
EOF

ENV PATH="/home/ray/anaconda3/bin:$PATH"

RUN <<'EOF'
set -euo pipefail

eval "$(/home/ray/anaconda3/bin/conda shell.bash hook)"
conda activate base

conda install -y \
    "python=${PYTHON_VERSION}" \
    libgcc-ng \
    "libffi=3.4.2"

pip install --upgrade pip setuptools wheel
pip install \
    "cython>=3.0.12" \
    numpy \
    pytest \
    pytest-asyncio \
    ipython \
    ipdb \
    black \
    ruff \
    mypy \
    pre-commit

conda clean -y --all
EOF

############################################################
# Bazelisk + uv (system-wide)
############################################################
USER root
RUN <<'EOF'
set -euo pipefail

BAZEL_ARCH="$(cat /bazel_arch.txt)"

curl -fsSL \
  "https://github.com/bazelbuild/bazelisk/releases/download/${BAZELISK_VERSION}/bazelisk-linux-${BAZEL_ARCH}" \
  -o /usr/local/bin/bazel

chmod +x /usr/local/bin/bazel
bazel --version

curl -fsSL https://astral.sh/uv/install.sh \
  | env UV_UNMANAGED_INSTALL="/usr/local/bin" sh

uv --version
EOF

############################################################
# Node + nvm
############################################################
USER ray
ENV NVM_DIR=/home/ray/.nvm

RUN <<'EOF'
set -euo pipefail

curl -fsSL \
  "https://raw.githubusercontent.com/nvm-sh/nvm/${NVM_VERSION}/install.sh" \
  -o /tmp/nvm-install.sh

bash /tmp/nvm-install.sh
rm /tmp/nvm-install.sh

source "$NVM_DIR/nvm.sh"

nvm install "${NODE_VERSION}"
nvm alias default "${NODE_VERSION}"
nvm use default

npm config set loglevel warn
EOF

# Make nvm available in interactive shells
RUN <<'EOF'
echo 'export NVM_DIR="$HOME/.nvm"' >> "$HOME/.bashrc"
echo '[ -s "$NVM_DIR/nvm.sh" ] && . "$NVM_DIR/nvm.sh"' >> "$HOME/.bashrc"
EOF

############################################################
# Shell prompt + aliases
############################################################
RUN <<'EOF'
cat >> "$HOME/.bashrc" << 'BASHRC'

export PS1="\[\e[36m\](ray-dev)\[\e[m\] \[\e[33m\]\w\[\e[m\] $ "

alias ray-build='bazel build //:ray_pkg'
alias ray-test='bazel test //...'
alias ray-clean='bazel clean --expunge'
alias pytest-ray='pytest python/ray/tests'

alias gs='git status'
alias gd='git diff'
alias gl='git log --oneline --graph --decorate'

alias ll='ls -alh'
alias ..='cd ..'
alias ...='cd ../..'

BASHRC
EOF


############################################################
# Workspace and final settings
############################################################

USER root
RUN mkdir -p /home/ray/.cache/bazelisk/downloads \
 && chown -R ray:ray /home/ray

USER ray

WORKDIR /workspaces/ray
RUN mkdir -p "$HOME/.cache/bazel"

EXPOSE 8265 8000 6379

CMD ["/bin/bash"]
