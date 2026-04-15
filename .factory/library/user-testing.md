# User Testing

## Validation Surface

This mission has a single validation surface: **CLI (Maven build commands)**.

There is no browser UI, no API endpoints to call, no running services to test. Validation is purely compilation-based:
1. Maven dependency resolution succeeds
2. Compilation with DataNucleus enhancement succeeds
3. Targeted unit tests pass

### Tools
- Direct command execution via shell (mvn, make)
- No agent-browser, no tuistory, no curl needed

## Validation Concurrency

**Surface: CLI commands**
- Max concurrent validators: 1
- Rationale: Maven builds are resource-intensive (compiling ~455 Java files with DataNucleus enhancement). Only one compilation should run at a time to avoid OOM or CPU thrashing. Machine has 24GB RAM / 18 cores but Maven with DataNucleus enhancement is memory-hungry.
