#!/bin/bash
set -e

# Idempotent environment setup for Jakarta EE migration

# Install JDK 21 if not available
if ! java -version 2>&1 | grep -q "21\."; then
  echo "Installing OpenJDK 21..."
  brew install openjdk@21 2>/dev/null || true
  # Link so system java wrappers find it
  if [ -d "/opt/homebrew/opt/openjdk@21" ]; then
    export JAVA_HOME="/opt/homebrew/opt/openjdk@21"
    export PATH="$JAVA_HOME/bin:$PATH"
  elif [ -d "/usr/local/opt/openjdk@21" ]; then
    export JAVA_HOME="/usr/local/opt/openjdk@21"
    export PATH="$JAVA_HOME/bin:$PATH"
  fi
else
  echo "JDK 21 already installed."
fi

# Install Maven if not available
if ! command -v mvn &>/dev/null; then
  echo "Installing Maven..."
  brew install maven 2>/dev/null || true
else
  echo "Maven already installed."
fi

# Set JAVA_HOME for this session
if [ -d "/opt/homebrew/opt/openjdk@21" ]; then
  export JAVA_HOME="/opt/homebrew/opt/openjdk@21"
  export PATH="$JAVA_HOME/bin:$PATH"
elif [ -d "/usr/local/opt/openjdk@21" ]; then
  export JAVA_HOME="/usr/local/opt/openjdk@21"
  export PATH="$JAVA_HOME/bin:$PATH"
fi

echo "Java version: $(java -version 2>&1 | head -1)"
echo "Maven version: $(mvn --version 2>&1 | head -1)"

# Ensure we're on the correct branch
cd /Users/sherry/factory/projects/dependency-track
CURRENT_BRANCH=$(git rev-parse --abbrev-ref HEAD)
if [ "$CURRENT_BRANCH" != "demo/javax-to-jakarta" ]; then
  if git rev-parse --verify demo/javax-to-jakarta &>/dev/null; then
    git checkout demo/javax-to-jakarta
  else
    git checkout tags/4.11.7 -b demo/javax-to-jakarta
  fi
fi

echo "Branch: $(git rev-parse --abbrev-ref HEAD)"
echo "Init complete."
