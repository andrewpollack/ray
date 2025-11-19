#!/bin/bash
# Post-create script for Ray devcontainer
# This script runs after the container is created

set -e

echo "🚀 Setting up Ray development environment..."

# Ensure we're in the workspace directory
cd /workspaces/ray || cd /workspace || true

# Set up git hooks
if [ -f "./setup_hooks.sh" ]; then
    echo "📝 Setting up git hooks..."
    bash ./setup_hooks.sh || echo "⚠️  Git hooks setup failed (might be expected if not in a git repo)"
fi

# Load conda
if [ -x "$HOME/anaconda3/bin/conda" ]; then
    CONDA_BIN="$HOME/anaconda3/bin/conda"
    eval "$("$CONDA_BIN" shell.bash hook)"
    conda activate base || echo "⚠️  Failed to activate conda base env"
fi

# Install Python dependencies if requirements files exist
if [ -f "python/requirements.txt" ]; then
    echo "📦 Installing Python dependencies..."
    pip install -r python/requirements.txt || echo "⚠️  Some Python dependencies failed to install"
fi

if [ -f "python/requirements/test-requirements.txt" ]; then
    echo "📦 Installing test dependencies..."
    pip install -r python/requirements/test-requirements.txt || echo "⚠️  Some test dependencies failed to install"
fi

# Vendor thirdparty packages
if [ ! -d "python/ray/thirdparty_files/psutil" ]; then
    echo "📦 Vendoring third-party packages..."
    mkdir -p python/ray/thirdparty_files
    pip install -q --target=python/ray/thirdparty_files psutil colorama || true
fi

echo ""
echo "✅ Ray development environment setup complete!"
echo ""
echo "📚 Quick start commands:"
echo "  - Build Ray:           bazel build //:gen_ray_pkg --host_copt=-Wno-stringop-overflow --copt=-Wno-stringop-overflow"
echo "  - Run tests:           pytest python/ray/tests"
echo "  - Build C++ only:      bazel build //cpp:all"
echo "  - Ray dashboard:       ray start --head (then visit http://localhost:8265)"
echo ""
echo "💡 Tips:"
echo "  - Use 'ray-build', 'ray-test', 'ray-clean' aliases"
echo "  - Bazel cache is persisted in volume for faster rebuilds"
echo "  - Python packages are installed in editable mode"
echo ""
