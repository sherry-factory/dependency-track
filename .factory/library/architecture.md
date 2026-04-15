# Architecture

## System Overview

OWASP Dependency-Track is a software supply chain security platform. It ingests Software Bill of Materials (SBOMs), identifies vulnerable dependencies, and provides a REST API for querying results.

## Stack

| Layer | Technology | Notes |
|-------|-----------|-------|
| Framework | Alpine (us.springett:alpine-parent) | Custom lightweight Java framework, NOT Spring Boot |
| Web Server | Embedded Jetty | Servlet container |
| REST API | Jersey (JAX-RS implementation) | All endpoints in `org.dependencytrack.resources.v1` |
| Persistence | DataNucleus JDO | Java Data Objects ORM, uses `javax.jdo.*` (stays javax) |
| Database | H2 (embedded) or PostgreSQL/MSSQL (external) | Configurable |
| Validation | Bean Validation (Hibernate Validator) | Model annotations |
| JSON | JSON-P (javax.json / jakarta.json) | JSON processing |

## Package Structure (src/main/java/org/dependencytrack/)

- `model/` — JDO entity models (~64 files, heavily annotated with `@PersistenceCapable`)
- `resources/` — JAX-RS REST endpoints (v1 API)
- `persistence/` — Query managers wrapping DataNucleus JDO queries
- `tasks/` — Background tasks (scanners, metrics, repository analyzers)
- `event/` — Event system for async processing
- `notification/` — Notification publishers (Slack, email, webhook, etc.)
- `parser/` — BOM/vulnerability parsers (CycloneDX, NVD, OSV, etc.)
- `auth/` — Permissions model
- `search/` — Lucene search indexers
- `policy/` — Policy evaluation engine
- `integrations/` — External tool integrations (DefectDojo, Fortify, Kenna)
- `servlets/` — NVD mirror servlet
- `upgrade/` — Database schema upgrade handlers
- `health/` — Health check initializer
- `filters/` — Request filters

## Key Build Profiles

- `-P enhance` — DataNucleus bytecode enhancement (REQUIRED for JDO)
- `-P embedded-jetty` — Package as executable JAR with embedded Jetty
- `-P quick` — Skip slow checks
- `-P bundle-ui` — Include frontend in JAR

## Critical Migration Knowledge

### javax.jdo.* Does NOT Migrate
JDO (Java Data Objects) never moved to the jakarta namespace. All `javax.jdo.*` imports MUST remain as-is. This includes:
- `javax.jdo.annotations.*` — Entity annotations (@PersistenceCapable, @Column, etc.)
- `javax.jdo.PersistenceManager` — Core JDO interface
- `javax.jdo.Query` — Query interface
- `javax.jdo.FetchPlan`, `javax.jdo.FetchGroup`
- `javax.jdo.listener.*` — Lifecycle listeners

### JDK Standard javax.* Packages Stay
These are part of the JDK, not Java EE:
- `javax.xml.*` — XML processing (StAX, XPath, parsers)
- `javax.naming.*` — JNDI
- `javax.crypto.*` — Cryptography
- `javax.net.ssl.*` — SSL/TLS

### What DOES Migrate
- `javax.ws.rs.*` → `jakarta.ws.rs.*` (JAX-RS)
- `javax.validation.*` → `jakarta.validation.*` (Bean Validation)
- `javax.json.*` → `jakarta.json.*` (JSON-P)
- `javax.servlet.*` → `jakarta.servlet.*` (Servlet API)
- `javax.annotation.*` → `jakarta.annotation.*`
- `javax.mail.*` → `jakarta.mail.*`
