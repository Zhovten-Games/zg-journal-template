# Пример: глобальная библиография (минимальный)

Этот каталог демонстрирует обычный режим библиографии:

- один markdown-файл `article.md`;
- одна общая bibliography `references.bib`;
- без `zg_bibliography_sections`.

## Контрактная исполняемость

Пример спроектирован под текущие preflight-контракты builder:

- присутствует author metadata (`zg_author0_name`);
- задан `bibliography`;
- включены `link-citations` и `link-bibliography`;
- отсутствует секционный блок, что соответствует обычному режиму.

Используйте этот пример как baseline для проверки, что стандартный citeproc-сценарий не нарушен.
