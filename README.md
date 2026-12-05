# 🔐 Automated Java & Docker DevSecOps Security Pipeline

![CI/CD Security Gate](https://shields.io)
![Java](https://shields.io)
![Docker](https://shields.io)
![Trivy](https://shields.io)

> **3 Automated Security Gates** | **Non-Root Container Hardening** | **Verified CVE Catch & Remediation**

Waiting until production to discover leaked credentials or critical container vulnerabilities puts applications at risk. This project implements an automated **"Shift-Left" DevSecOps CI/CD pipeline** using **GitHub Actions**, **Java 21**, and **Docker**. Every `git push` triggers three automated security gates that **fail the build (`exit-code: 1`)** if secrets, OWASP code flaws, or `HIGH`/`CRITICAL` CVEs are detected.

---

## 🛡️ Automated CI/CD Security Gates

| Stage | Security Tool | What It Scans | Enforcement Policy |
| :--- | :--- | :--- | :--- |
| **Gate 1** | **Gitleaks** | Full Git commit history (`fetch-depth: 0`) | **Blocks build** if any API key, password, or token is exposed |
| **Gate 2** | **Semgrep (SAST)** | Java source code & Dockerfile (`p/java`, `p/dockerfile`, `p/secrets`) | **Blocks build** on insecure coding patterns & misconfigurations |
| **Gate 3** | **Aqua Trivy** | Built Alpine Docker image (OS packages + Java dependencies) | **Blocks build (`exit-code: 1`)** on any `HIGH` or `CRITICAL` CVE |

---

## 🔍 Real-World CVE Catch & Patch (Case Study)

During pipeline testing, **Gate 3 (Trivy)** caught real `HIGH`-severity vulnerabilities inside the unpatched base Alpine packages and automatically blocked the container build before deployment:

* **`CVE-2026-107494` & `CVE-2026-124709` (HIGH):** OpenSSL (`openssl`, `libcrypto3`, `libssl3`) Denial-of-Service & memory vulnerabilities.
* **`CVE-2026-140044` (HIGH):** `busybox` & `ssl_client` information disclosure vulnerability.

### Step 1: Trivy Gate Blocking the Vulnerable Image
![Trivy CVE Gate Blocking Build](trivy-cve-blocked.png)

### Step 2: Patching the Dockerfile & Turning All 3 Gates Green ✅
Remediated by hardening `Dockerfile` with automated OS security patching (`apk update && apk upgrade --no-cache`) and re-running the pipeline:
![All 3 DevSecOps Gates Green](pipeline-all-green.png)

---

## 🔒 Container & Application Hardening Applied
* **Minimal Attack Surface:** Built on `eclipse-temurin:21-jdk-alpine` with automated `apk upgrade` security patching.
* **Principle of Least Privilege (Non-Root User):** Created dedicated `appuser` (`USER appuser`) inside the container so compromised application processes never have `root` privileges.
* **HTTP Security Headers:** Configured `X-Content-Type-Options: nosniff` and `X-Frame-Options: DENY` on the Java HTTP microservice alongside Docker `HEALTHCHECK` monitoring.

---

## 📂 Repository Structure
```text
├── .github/
│   └── workflows/
│       └── devsecops.yml        # 3-Stage GitHub Actions DevSecOps security workflow
├── src/
│   └── Main.java                # Hardened Java 21 REST microservice (/health endpoint)
├── Dockerfile                   # Non-root, CVE-patched Alpine container definition
├── trivy-cve-blocked.png        # Proof: Trivy catching & blocking 2026 OpenSSL/BusyBox CVEs
└── pipeline-all-green.png       # Proof: All 3 security gates passing post-remediation
```
