# Environment

## Required Tools
- JDK 21+ (Temurin or OpenJDK via Homebrew)
- Maven 3.9+ (via Homebrew)
- Git

## JAVA_HOME Setup
After installing via Homebrew, set JAVA_HOME before any Maven commands:
```bash
export JAVA_HOME="$(brew --prefix openjdk@21 2>/dev/null || echo /opt/homebrew/opt/openjdk@21)"
export PATH="$JAVA_HOME/bin:$PATH"
```

## Build Commands
Always use `make` targets with `AGENT=1` flag when available:
- `make build AGENT=1` — Full build with embedded Jetty
- `make test AGENT=1` — Run all tests (slow, 10-30 min)
- `make test-single TEST=FooTest AGENT=1` — Run specific test class
- `make clean AGENT=1` — Clean build artifacts

## No External Services Required
This migration is compilation-only. No database, no runtime services needed.
