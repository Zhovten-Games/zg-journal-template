# Example: Sectioned Bibliography — Canon Horror

https://github.com/Zhovten-Games/zhovten-games.github.io/tree/main

## What this example demonstrates

- usage of `zg_bibliography_sections` in YAML;
- consistency requirements between `zg_bibliography_sections[*].bibliography` and the top-level `bibliography:` list;
- marker-based bibliography injection via `<!-- ZG_BIBLIOGRAPHY_SECTIONS -->`;
- multilingual article structure for the Canon Horror working-paper package;
- practical examples of article-level bibliography partitioning.

## Files to review

Core article examples:

- `01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`
- `01-Language as Infection - Media Communication as a Mechanism of Harm/01-Language as Infection - Media Communication as a Mechanism of Harm.md`
- `02-После ядерного удара - трансформация японского ужаса от монстра к заражённой системе/02-После ядерного удара - трансформация японского ужаса от монстра к заражённой системе.md`
- `02-After the Nuclear Strike - The Transformation of Japanese Horror from Monster to Infected System/02-After the Nuclear Strike - The Transformation of Japanese Horror from Monster to Infected System.md`
- `03-Когда катастрофа становится средой - Чернобыль и пространственная модель ужаса/03-Когда катастрофа становится средой - Чернобыль и пространственная модель ужаса.md`
- `03-When Disaster Becomes Environment - Chernobyl and the Spatial Model of Horror/03-When Disaster Becomes Environment - Chernobyl and the Spatial Model of Horror.md`

Supporting package examples:

- `00-Оглавление серии - Canon Horror/00-Оглавление серии - Canon Horror.md`
- `00-Series Contents - Canon Horror/00-Series Contents - Canon Horror.md`
- `04-Вирусы и биооружие - механики заражения и медиа-аналоги/04-Вирусы и биооружие - механики заражения и медиа-аналоги.md`
- `04-Viruses and Bioweapons - Infection Mechanics and Media Analogues/04-Viruses and Bioweapons - Infection Mechanics and Media Analogues.md`

## What is verified in this example

- `zg_bibliography_sections` exists in article YAML where sectioned bibliography is required;
- every `zg_bibliography_sections[*].bibliography` entry is also present in the top-level `bibliography:` list;
- marker `<!-- ZG_BIBLIOGRAPHY_SECTIONS -->` exists in the Markdown body where bibliography sections must be injected;
- companion/index documents use simplified metadata where full sectioned bibliography is not required.

## Where to inspect structure

- YAML front matter: top section of each `.md` file;
- bibliography marker: end of article `.md` files;
- bibliography sources: `Библиография/` or `Bibliography/` subdirectories inside related article directories;
- simplified non-article documents: `00-*` and `04-*` examples.

## `build.log` status

`build.log` is not part of the reference contract and is not stored as a normative artifact in this example.


<details>
<summary>Русская версия</summary>

# Пример: секционная библиография — Canon Horror

https://github.com/Zhovten-Games/zhovten-games.github.io/tree/main

## Что демонстрирует пример

- работу `zg_bibliography_sections` в YAML;
- требования к согласованности `zg_bibliography_sections[*].bibliography` и верхнего списка `bibliography:`;
- вставку секционной библиографии через маркер `<!-- ZG_BIBLIOGRAPHY_SECTIONS -->`;
- двуязычную структуру материалов пакета Canon Horror;
- практические примеры разделения библиографии на уровне статьи.

## Файлы для проверки

Основные примеры статей:

- `01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`
- `01-Language as Infection - Media Communication as a Mechanism of Harm/01-Language as Infection - Media Communication as a Mechanism of Harm.md`
- `02-После ядерного удара - трансформация японского ужаса от монстра к заражённой системе/02-После ядерного удара - трансформация японского ужаса от монстра к заражённой системе.md`
- `02-After the Nuclear Strike - The Transformation of Japanese Horror from Monster to Infected System/02-After the Nuclear Strike - The Transformation of Japanese Horror from Monster to Infected System.md`
- `03-Когда катастрофа становится средой - Чернобыль и пространственная модель ужаса/03-Когда катастрофа становится средой - Чернобыль и пространственная модель ужаса.md`
- `03-When Disaster Becomes Environment - Chernobyl and the Spatial Model of Horror/03-When Disaster Becomes Environment - Chernobyl and the Spatial Model of Horror.md`

Вспомогательные примеры пакета:

- `00-Оглавление серии - Canon Horror/00-Оглавление серии - Canon Horror.md`
- `00-Series Contents - Canon Horror/00-Series Contents - Canon Horror.md`
- `04-Вирусы и биооружие - механики заражения и медиа-аналоги/04-Вирусы и биооружие - механики заражения и медиа-аналоги.md`
- `04-Viruses and Bioweapons - Infection Mechanics and Media Analogues/04-Viruses and Bioweapons - Infection Mechanics and Media Analogues.md`

## Что проверено в примере

- в YAML статей присутствует `zg_bibliography_sections`, если нужна секционная библиография;
- каждый путь из `zg_bibliography_sections[*].bibliography` также указан в верхнем списке `bibliography:`;
- в теле Markdown присутствует маркер `<!-- ZG_BIBLIOGRAPHY_SECTIONS -->`, куда должны вставляться секции библиографии;
- документы-компаньоны и оглавления используют упрощённые метаданные там, где полная секционная библиография не требуется.

## Где смотреть структуру

- YAML-шапка: верхняя часть каждого `.md` файла;
- маркер библиографии: конец статейных `.md` файлов;
- источники библиографии: подкаталоги `Библиография/` или `Bibliography/` внутри соответствующих папок статей;
- упрощённые нестатейные документы: примеры `00-*` и `04-*`.

## Статус build.log

`build.log` не является частью reference-контракта и не хранится в этом примере как нормативный артефакт.

</details>
<details>
<summary>Українська версія</summary>

# Приклад: секційна бібліографія — Canon Horror

Приклад демонструє `zg_bibliography_sections` у YAML, узгодженість `zg_bibliography_sections[*].bibliography` із верхнім списком `bibliography:`, вставлення секцій через `<!-- ZG_BIBLIOGRAPHY_SECTIONS -->`, двомовну структуру Canon Horror і поділ бібліографії на рівні статті.

## Файли для перевірки

- `01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`
- `01-Language as Infection - Media Communication as a Mechanism of Harm/01-Language as Infection - Media Communication as a Mechanism of Harm.md`
- `02-После ядерного удара - трансформация японского ужаса от монстра к заражённой системе/02-После ядерного удара - трансформация японского ужаса от монстра к заражённой системе.md`
- `02-After the Nuclear Strike - The Transformation of Japanese Horror from Monster to Infected System/02-After the Nuclear Strike - The Transformation of Japanese Horror from Monster to Infected System.md`
- `03-Когда катастрофа становится средой - Чернобыль и пространственная модель ужаса/03-Когда катастрофа становится средой - Чернобыль и пространственная модель ужаса.md`
- `03-When Disaster Becomes Environment - Chernobyl and the Spatial Model of Horror/03-When Disaster Becomes Environment - Chernobyl and the Spatial Model of Horror.md`
- `00-Оглавление серии - Canon Horror/00-Оглавление серии - Canon Horror.md`
- `00-Series Contents - Canon Horror/00-Series Contents - Canon Horror.md`
- `04-Вирусы и биооружие - механики заражения и медиа-аналоги/04-Вирусы и биооружие - механики заражения и медиа-аналоги.md`
- `04-Viruses and Bioweapons - Infection Mechanics and Media Analogues/04-Viruses and Bioweapons - Infection Mechanics and Media Analogues.md`

## Контракт і структура

Статті містять `zg_bibliography_sections`, коли потрібна секційна бібліографія. Кожен шлях секції також входить до верхнього `bibliography:`. Маркер у тілі Markdown визначає місце вставлення. Супровідні документи та зміст використовують спрощені метадані за відсутності потреби в секціях. YAML розташовано на початку `.md`, маркер — наприкінці статей, джерела — у підкаталогах `Библиография/` або `Bibliography/`. Приклади `00-*` і `04-*` показують спрощені нестатейні документи. `build.log` зберігає статус локального журналу й не входить до нормативного reference-контракту.

</details>

<details>
<summary>Беларуская версія</summary>

# Прыклад: секцыйная бібліяграфія — Canon Horror

Прыклад дэманструе `zg_bibliography_sections` у YAML, узгодненасць `zg_bibliography_sections[*].bibliography` з верхнім спісам `bibliography:`, устаўку секцый праз `<!-- ZG_BIBLIOGRAPHY_SECTIONS -->`, двухмоўную структуру Canon Horror і падзел бібліяграфіі на ўзроўні артыкула.

## Файлы для праверкі

- `01-Язык как заражение - медиальная коммуникация как механизм поражения/01-Язык как заражение - медиальная коммуникация как механизм поражения.md`
- `01-Language as Infection - Media Communication as a Mechanism of Harm/01-Language as Infection - Media Communication as a Mechanism of Harm.md`
- `02-После ядерного удара - трансформация японского ужаса от монстра к заражённой системе/02-После ядерного удара - трансформация японского ужаса от монстра к заражённой системе.md`
- `02-After the Nuclear Strike - The Transformation of Japanese Horror from Monster to Infected System/02-After the Nuclear Strike - The Transformation of Japanese Horror from Monster to Infected System.md`
- `03-Когда катастрофа становится средой - Чернобыль и пространственная модель ужаса/03-Когда катастрофа становится средой - Чернобыль и пространственная модель ужаса.md`
- `03-When Disaster Becomes Environment - Chernobyl and the Spatial Model of Horror/03-When Disaster Becomes Environment - Chernobyl and the Spatial Model of Horror.md`
- `00-Оглавление серии - Canon Horror/00-Оглавление серии - Canon Horror.md`
- `00-Series Contents - Canon Horror/00-Series Contents - Canon Horror.md`
- `04-Вирусы и биооружие - механики заражения и медиа-аналоги/04-Вирусы и биооружие - механики заражения и медиа-аналоги.md`
- `04-Viruses and Bioweapons - Infection Mechanics and Media Analogues/04-Viruses and Bioweapons - Infection Mechanics and Media Analogues.md`

## Кантракт і структура

Артыкулы ўтрымліваюць `zg_bibliography_sections`, калі патрэбна секцыйная бібліяграфія. Кожны шлях секцыі ўваходзіць таксама ў верхні `bibliography:`. Маркер у Markdown вызначае месца ўстаўкі. Суправаджальныя дакументы і змест выкарыстоўваюць спрошчаныя метаданыя пры адсутнасці патрэбы ў секцыях. YAML знаходзіцца ў пачатку `.md`, маркер — у канцы артыкулаў, крыніцы — у падкаталогах `Библиография/` або `Bibliography/`. Прыклады `00-*` і `04-*` паказваюць спрошчаныя неартыкульныя дакументы. `build.log` мае статус лакальнага журнала і не ўваходзіць у нарматыўны reference-кантракт.

</details>
