# Ray Development Container for ARM64

This devcontainer provides a complete development environment for Ray on ARM64 (Apple Silicon) machines.

## Features

- **Ubuntu 22.04** base image with ARM64 support
- **Python 3.11** via Miniforge (optimized for ARM)
- **Clang 12** compiler (matches Ray CI setup)
- **Bazel 6.5.0** via Bazelisk (automatic version management)
- **Node.js 14** for dashboard development
- **All development tools**: git, vim, tmux, htop, etc.
- **Pre-configured VS Code** with Python, Bazel, and Ruff extensions
- **Persistent Bazel cache** for faster rebuilds
- **Ray dashboard** forwarding on port 8265

## Compiler Setup

The devcontainer installs **Clang 12** to match the Ray team's CI setup:

- **Default**: Clang 12 (matches Ray CI)
- **Alternative**: GCC from build-essential (available for testing)

To switch between compilers, edit `.user.bazelrc` in the workspace root and uncomment the appropriate lines.

Verify the active compiler:
```bash
$CC --version
$CXX --version
```

## Prerequisites

- Docker Desktop for Mac with Apple Silicon support
- Visual Studio Code with the "Dev Containers" extension

## Quick Start

1. Open VS Code in the Ray repository
2. Press `Cmd+Shift+P` and select "Dev Containers: Reopen in Container"
3. Wait for the container to build (first time takes ~10-15 minutes)
4. The post-create script will automatically set up dependencies

## Building Ray

### Full Build
```bash
bazel build //:ray_pkg
```

### Python Only
```bash
cd python
pip install -e . --no-build-isolation
```

### C++ Components
```bash
bazel build //cpp:all
```

## Running Tests

### Python Tests
```bash
pytest python/ray/tests/test_basic.py
```

### All Tests
```bash
bazel test //python/ray/tests/...
```

## Development Workflow

### 1. Make Changes
Edit files in VS Code as usual. Changes are immediately reflected in the container.

### 2. Build & Test
```bash
# Quick rebuild after changes
ray-build  # alias for bazel build //:ray_pkg

# Run specific tests
pytest python/ray/tests/test_your_feature.py
```

### 3. Start Ray
```bash
# Start Ray cluster
ray start --head

# Access dashboard at http://localhost:8265
```

## Useful Aliases

The container includes these helpful aliases:

- `ray-build` - Build Ray package
- `ray-test` - Run all Bazel tests
- `ray-clean` - Clean Bazel cache
- `pytest-ray` - Run Python tests
- `gs` - git status
- `gd` - git diff
- `gl` - git log (pretty format)

## Ports

The following ports are automatically forwarded:

- **8265** - Ray Dashboard
- **8000** - Ray Serve
- **6379** - Redis (Ray backend)

## Customization

### Change Python Version

Edit `.devcontainer/devcontainer.json`:
```json
"args": {
  "PYTHON_VERSION": "3.12"  // Change to 3.9, 3.10, 3.11, 3.12, or 3.13
}
```

### Add VS Code Extensions

Edit the `extensions` array in `devcontainer.json`:
```json
"extensions": [
  "ms-python.python",
  "your-extension-id"
]
```

### Increase Shared Memory

Edit `runArgs` in `devcontainer.json`:
```json
"runArgs": [
  "--shm-size=8gb"  // Default is 4gb
]
```

## Troubleshooting

### Container Build Fails
```bash
# Clean up and rebuild
docker system prune -a
# Then rebuild container in VS Code
```

### Bazel Build Issues
```bash
# Clean Bazel cache
ray-clean

# Or manually
bazel clean --expunge
```

### Python Package Issues
```bash
# Reinstall dependencies
cd python
pip install -e . --force-reinstall --no-cache-dir
```

### Out of Memory
Increase Docker Desktop memory allocation:
1. Docker Desktop → Preferences → Resources
2. Increase Memory to at least 8GB
3. Restart Docker

## Performance Tips

1. **Bazel Cache**: The devcontainer uses a persistent volume for Bazel cache, making subsequent builds much faster.

2. **Incremental Builds**: Use `bazel build` with specific targets instead of building everything:
   ```bash
   bazel build //python/ray/...
   ```

3. **Parallel Jobs**: Bazel automatically uses all available CPU cores.

4. **Clean Builds**: Only use `bazel clean --expunge` when absolutely necessary, as it removes the entire cache.

## Additional Resources

- [Ray Documentation](https://docs.ray.io/)
- [Contributing Guide](https://docs.ray.io/en/latest/ray-contribute/getting-involved.html)
- [Bazel Documentation](https://bazel.build/docs)
- [VS Code Dev Containers](https://code.visualstudio.com/docs/devcontainers/containers)
