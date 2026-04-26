# Шрифты и воспроизводимость

## 1. Почему шрифты лежат в репозитории

Pipeline ориентирован на воспроизводимость. Шрифтовая зависимость от host OS считается риском.

Поэтому core-класс использует project-local font files, а builder настраивает runtime (`OSFONTDIR`, isolated fontconfig).

## 2. Почему есть fallback режимы

Реальные окружения не всегда содержат полный набор файлов. Вместо hard fail на каждой неполной установке применяются controlled fallback-ветки (например для Gentium bold).

Это повышает устойчивость сборки, но фиксируется как зона внимания в визуальном QA.

## 3. Что считать безопасными изменениями

Безопасно:

- добавлять новые fallback templates под отдельные сценарии;
- добавлять шрифты, не ломая текущие file-path контракты.

Небезопасно без полного цикла проверок:

- менять имена/пути базовых шрифтов в core-классе;
- переводить file-based загрузку в host-name-based без анализа последствий.

См. также:

- `../templates/layers.md`
- `../architecture/risks-and-fragility.md`

## 4. Покрытие CJK (китайский/японский/корейский)

Базовые serif/sans шрифты в репозитории не дают полного покрытия CJK.

Core-класс поддерживает profile-based project-local настройку CJK:

- `legacy` — `BabelStoneHan.ttf` с опциональным fallback на `HanaMinB`;
- `jp`, `sc`, `tc`, `kr` — language-prioritized `Noto Sans CJK` как primary-шрифт с сохранённым legacy-fallback;
- `auto` — выбор первого доступного установленного профиля в фиксированном порядке (`jp -> sc -> tc -> kr`) с откатом в `legacy`;
- `off` — отключение CJK-настройки.

Профиль по умолчанию — `legacy`. CJK-конфигурация применяется в начале документа, поэтому переопределения из `header-includes` успевают подхватиться до выбора шрифтов.

Чтобы установить project-local шрифты `Noto Sans CJK`, используйте один из вариантов:

```bash
./template/Fonts/install_cjk_font.sh jp
./template/Fonts/install_cjk_font.sh sc
./template/Fonts/install_cjk_font.sh tc
./template/Fonts/install_cjk_font.sh kr
./template/Fonts/install_cjk_font.sh all
```

Без аргумента скрипт устанавливает профиль `jp`.

Важно:

- `NotoSansCJKsc-Regular.otf` не является универсальной типографической заменой для японского или корейского текста;
- для материалов с японским текстом предпочтителен профиль `jp`;
- legacy-ветка сохранена, поскольку может быть полезна для более широкого покрытия редких глифов.
