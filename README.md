# Automated Java & Docker DevSecOps Security Pipeline

An automated **"Shift-Left" DevSecOps CI/CD security pipeline** built with **GitHub Actions**, **Java**, and **Docker**. Every push triggers three automated security gates that block deployment if hardcoded secrets, OWASP code flaws, or `HIGH`/`CRITICAL` container vulnerabilities are detected.

## Automated Security Gates Implemented
1. **Secret Detection (`Gitleaks`):** Scans the full Git commit history to prevent accidental exposure of API keys, passwords, or cloud tokens.
2. **SAST Code & IaC Analysis (`Semgrep`):** Runs static security rules (`p/java`, `p/dockerfile`, `p/secrets`) to catch insecure coding patterns before build time.
3. **Container Hardening & Vulnerability Gate (`Docker` + `Trivy`):**
   * Uses a minimal `eclipse-temurin:21-jdk-alpine` image patched via `apk upgrade` and executes as a **non-root user (`appuser`)**.
   * Scans OS packages and Java libraries with **Trivy** (`exit-code: 1`), automatically failing the build on any `HIGH` or `CRITICAL` CVE.

## Real-World Vulnerability Catch & Patch (Proof of Execution)
### 1. Security Gate Blocking Real OpenSSL & BusyBox CVEs
Trivy detected `HIGH`-severity vulnerabilities (`CVE-2026-107494`, `CVE-2026-124709`, `CVE-2026-140044`) in unpatched base packages and blocked the pipeline:
![Trivy CVE Gate Blocking Build](trivy-cve-blocked.png)

### 2. All Security Gates Passing After Dockerfile Remediation
After patching OS packages (`apk update && apk upgrade --no-cache`) in the `Dockerfile`, all 3 automated security checks passed:
![All 3 DevSecOps Gates Green](pipeline-all-green.png)

## Tech Stack
* **Application:** Java 21 (`HttpServer` REST microservice with security headers & `/health` endpoint)
* **Containerization:** Hardened Alpine Docker Image (Non-root execution + `HEALTHCHECK`)
* **DevSecOps CI/CD:** GitHub Actions, Gitleaks, Semgrep, Aqua Security Trivy

