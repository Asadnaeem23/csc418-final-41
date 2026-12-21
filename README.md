# CSC418 Final Lab Exam — ShopCalc (`FA23-BSE-041`)

**Student Name:** Asadullah Naeem  
**Registration #:** `FA23-BSE-041` (`N = 41`)  
**Course:** DevOps for Cloud Computing (CSC418)  
**Instructor:** Mrs. Shireen Gul  

## Personal Parameters (`N = 41`)

| Parameter | Rule | Value |
|---|---|---|
| Application port (on server) | `8000 + N` | `8041` |
| Personal formula for `/score?x=` | `score(x) = x * K + C`, where `K = (N mod 9) + 2 = 7`, `C = N mod 13 = 2` | `score(x) = 7x + 2` (e.g., `score(5) = 37`) |
| HighCPU alert threshold | `60 + 5 * (N mod 4)`% | `65%` |
| Prometheus scrape interval | `N mod 3 = 2` → `20s` | `20s` |
| Image and container name | `shopcalc-N` | `shopcalc-41` |
| GitHub repository | `csc418-final-N` | `csc418-final-41` |

## Repository Layout

- `pom.xml`, `src/` — Java 17 ShopCalc HTTP server, personal `/score` endpoint, and JUnit 5 tests (R1)
- `Dockerfile`, `.dockerignore` — Multi-stage build running the JAR on a Java 17 runtime (R2)
- `.github/workflows/ci.yml` — GitHub Actions CI: `mvn test`, then multi-platform `linux/amd64` + `linux/arm64` image build (R3)
- `Jenkinsfile` — Declarative CD pipeline with Poll SCM, JUnit publishing, artifact archiving, manual approval with timeout, deploy, smoke test, and image cleanup (R4)
- `ansible/` — Idempotent Ansible playbook, Jinja2 Prometheus template, and alert rules (`AppDown`, `HighCPU`) (R5, R6)
