---
name: java-migration-worker
description: Worker for Java EE to Jakarta EE migration tasks
---

# Java Migration Worker

NOTE: Startup and cleanup are handled by `worker-base`. This skill defines the WORK PROCEDURE.

## When to Use This Skill

Features involving:
- POM dependency version updates for Jakarta EE compatibility
- XML configuration file migration (web.xml, context files)
- Java source code import migration (javax.* -> jakarta.*)
- Build verification after migration steps

## Required Skills

None. All work is done via file editing and Maven command execution.

## Work Procedure

### CRITICAL: JAVA_HOME Setup
Before ANY Maven or Java command, ALWAYS run:
```bash
export JAVA_HOME="$(brew --prefix openjdk@21 2>/dev/null || echo /opt/homebrew/opt/openjdk@21)"
export PATH="$JAVA_HOME/bin:$PATH"
```

### Step 1: Understand the Feature
Read the feature description, preconditions, expectedBehavior, and verificationSteps carefully. Understand exactly which files and import namespaces this feature targets.

### Step 2: Read .factory/library/architecture.md
Understand the critical migration rules:
- `javax.jdo.*` does NOT migrate (JDO stayed in javax namespace)
- JDK packages (`javax.xml`, `javax.naming`, `javax.crypto`, `javax.net.ssl`) stay as-is
- Only `javax.ws.rs`, `javax.validation`, `javax.json`, `javax.servlet`, `javax.annotation` (non-concurrent), and `javax.mail` migrate to `jakarta.*`

### Step 3: For POM/Config Features
1. Read the current file state
2. Make targeted edits — change specific version numbers, group IDs, artifact IDs
3. After each POM change, verify with `mvn dependency:resolve -P enhance,quick` (with JAVA_HOME set)
4. For XML files, update namespaces and class references
5. Verify no javax references remain in modified config files

### Step 4: For Java Source Migration Features
1. Count current imports to establish baseline: `grep -r 'import javax\.{package}' src/ --include='*.java' | wc -l`
2. Use find-and-replace across files. For each target package (e.g., `javax.ws.rs` -> `jakarta.ws.rs`):
   - Find all files containing the old import
   - Replace the import prefix in each file
   - Do NOT touch `javax.jdo.*`, `javax.xml.*`, `javax.naming.*`, `javax.crypto.*`, `javax.net.ssl.*`
3. After replacement, verify zero old imports remain: `grep -r 'import javax\.{package}' src/ --include='*.java' | wc -l`
4. Verify correct new imports exist: `grep -r 'import jakarta\.{package}' src/ --include='*.java' | wc -l`
5. Check for string-based references too: `grep -r '"javax\.{package}' src/ --include='*.java'`

### Step 5: Verify Compilation
After all changes in the feature:
```bash
export JAVA_HOME="$(brew --prefix openjdk@21 2>/dev/null || echo /opt/homebrew/opt/openjdk@21)"
export PATH="$JAVA_HOME/bin:$PATH"
mvn clean compile -P enhance,quick
```
If compilation fails, read error messages carefully, identify the root cause, and fix.

### Step 6: Run Targeted Tests (if applicable)
For features with test verification steps:
```bash
export JAVA_HOME="$(brew --prefix openjdk@21 2>/dev/null || echo /opt/homebrew/opt/openjdk@21)"
export PATH="$JAVA_HOME/bin:$PATH"
mvn test -P enhance -Dtest="SpecificTestClass" -Dcheckstyle.skip -Dcyclonedx.skip
```

### Step 7: Linear Ticket Updates
After completing work on a feature, check the feature description for a Linear ticket ID. If present:
- Update the ticket status to "Done"
- Add a comment describing what was changed, files modified, and any interesting findings

### Step 8: Commit
Commit changes with a clear message referencing the migration area. Format:
```
[TICKET-ID] brief description of migration step
```

## Example Handoff

```json
{
  "salientSummary": "Migrated all 409 javax.ws.rs.* imports to jakarta.ws.rs.* across 85 files in src/main and src/test. Verified zero javax.ws.rs references remain. Compilation succeeds with `mvn clean compile -P enhance,quick`.",
  "whatWasImplemented": "Replaced all javax.ws.rs imports with jakarta.ws.rs equivalents in 85 Java files spanning REST resources, filters, exception mappers, and test classes. Updated 3 string-based references to javax.ws.rs class names.",
  "whatWasLeftUndone": "",
  "verification": {
    "commandsRun": [
      {
        "command": "grep -r 'import javax\\.ws\\.rs' src/ --include='*.java' | wc -l",
        "exitCode": 0,
        "observation": "0 — no javax.ws.rs imports remain"
      },
      {
        "command": "grep -r 'import jakarta\\.ws\\.rs' src/ --include='*.java' | wc -l",
        "exitCode": 0,
        "observation": "409 — all imports converted to jakarta"
      },
      {
        "command": "mvn clean compile -P enhance,quick",
        "exitCode": 0,
        "observation": "BUILD SUCCESS in 45s, no compilation errors"
      }
    ],
    "interactiveChecks": []
  },
  "tests": {
    "added": []
  },
  "discoveredIssues": []
}
```

## When to Return to Orchestrator

- Alpine parent 3.x introduces unexpected API changes not covered by simple import replacement
- DataNucleus enhancement fails in ways that suggest JDO version incompatibility
- Compilation errors that require architectural changes beyond import/dependency swaps
- Circular dependency issues between Alpine modules and the project
