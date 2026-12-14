# DevSecOps GitLab CI/CD Stack & Pipeline (ИТМО)

Инфраструктурный стенд и шаблон защищённого CI/CD-пайплайна на базе **GitLab CE**, объединяющий практики **Secret Scanning**, **SAST**, **SBOM/SCA** и централизованное управление уязвимостями (**Vulnerability Management**).

## Архитектура стенда

~~~text
GitLab Repo ─► GitLab Runner ─┬─► Kingfisher (Secret Scan + Git History) ──┐
                              ├─► OpenGrep / SonarQube (SAST) ─────────────┼─► DefectDojo (Reimport & Triage)
                              └─► Syft (CycloneDX SBOM) ─► Dependency-Track┘
                                                                 │
                                                                 ▼
                                                     Security Gate ─► Deploy
~~~

### Сервисы и порты (`infra/`)

| Компонент | Назначение | Порт по умолчанию | Compose |
| :--- | :--- | :--- | :--- |
| **GitLab CE + Runner** | Git-репозитории и выполнение CI/CD-пайплайнов | `8929` (HTTP), `2222` (SSH) | [`infra/gitlab-sonarqube`](./infra/gitlab-sonarqube/docker-compose.yml) |
| **SonarQube LTS** | Непрерывный статический анализ кода (SAST) | `9000` | [`infra/gitlab-sonarqube`](./infra/gitlab-sonarqube/docker-compose.yml) |
| **DefectDojo** | Агрегация, дедупликация, триаж и Reimport отчётов | `8930` | [`infra/defectdojo`](./infra/defectdojo/docker-compose.yml) |
| **OWASP Dependency-Track** | Мониторинг SBOM и известных уязвимостей (SCA) | `8932` (UI), `8933` (API) | [`infra/dependency-track`](./infra/dependency-track/docker-compose.yml) |

## Реализованные этапы безопасности (`.gitlab-ci.yml`)

1. **Secret Scanning (`Kingfisher`):**
   - Полное сканирование исходного кода и всей истории коммитов (`GIT_DEPTH: "0"`, `--git-history full`), включая кастомные regex-правила (`security/kingfisher-custom-rules.yml`).
   - При обнаружении утечки отчёт всё равно отправляется в DefectDojo, а этап `deploy` блокируется.
   - Отработана очистка скомпрометированной истории через `git-filter-repo` и автоматическое закрытие находок в DefectDojo (`Mitigated`).
2. **SAST (`OpenGrep` & `SonarQube`):**
   - Автоматический статический анализ кода до деплоя, загрузка JSON-отчётов в DefectDojo, ручной триаж (`Verified` / `False Positive`) и патчинг подтверждённых уязвимостей.
3. **SBOM & SCA (`Syft` + `OWASP Dependency-Track`):**
   - Генерация SBOM в формате `CycloneDX JSON` с сохранением в артефактах пайплайна.
   - Загрузка BOM через REST API Dependency-Track, polling завершения анализа и синхронизация находок с DefectDojo через **Reimport** (`close_old_findings=true`).

## Быстрый старт

1. Скопируйте `.env.example` в `.env` и задайте параметры окружения:
   ~~~bash
   cp .env.example .env
   ~~~
2. Запустите нужные стеки инфраструктуры:
   ~~~bash
   docker compose --env-file .env -f infra/gitlab-sonarqube/docker-compose.yml up -d
   docker compose --env-file .env -f infra/defectdojo/docker-compose.yml up -d
   docker compose --env-file .env -f infra/dependency-track/docker-compose.yml up -d
   ~~~
3. Настройте CI/CD-переменные в проекте GitLab (`DEFECTDOJO_URL`, `DEFECTDOJO_API_TOKEN`, `DD_ENGAGEMENT_*`, `DTRACK_URL`, `DTRACK_API_KEY`, `DTRACK_PROJECT_UUID`, `SONAR_HOST_URL`, `SONAR_TOKEN`).

## Стек

`GitLab CI/CD` · `Docker Compose` · `Kingfisher` · `OpenGrep` · `SonarQube` · `Syft (CycloneDX)` · `OWASP Dependency-Track` · `DefectDojo`
