# Beauty Store | Database labs

## Подключение на Mac

1. Скопируй папку reports целиком рядом с app.py. Файл app.py из проекта оставь на месте.
2. В app.py найди строку с if __name__ внизу. ПЕРЕД ней на отдельных строках без отступов добавь

```python
from reports import register_reports
register_reports(app, db, admin_required)
```

3. В templates/admin.html после </h1> добавь

```html
<p style="margin:20px 0"><a class="btn" href="{{ url_for('reports.dashboard') }}">Store reports</a></p>
```

4. Сохрани оба файла. В новом терминале из корня проекта запусти

```bash
./venv/bin/python -m reports.check
```

Проверка использует существующий .env, читает данные, проверяет SQL, маршрут, доступ гостя и загрузку шаблона. При ошибке остановись до публикации. Если код сервера не перезагрузился, перезапусти его. Зайди как admin и открой /admin/reports. Проверь шесть вкладок и Download CSV. В другом браузере проверь, что customer не получает отчёт, включая ?report=0&csv=1. Не публикуй CSV или резервные копии.

5. После проверки в терминале проекта

```bash
git add app.py templates/admin.html reports
git diff --cached --stat
git commit -m "Add admin store reports and database exercises"
git push
```

## Что показать по лабораторным

| Lab | Пример | Где показать |
|---|---|---|
| 3–5 | Подключение, список таблиц, запросы, создание чистой базы | psql, transfer.psql, восстановление ниже |
| 6–9 | Ключи, CHECK, UNIQUE, NOT NULL, связь заказа с позициями, многие ко многим через product_ingredients | database/beauty_store_demo.sql |
| 10 | Структура products и внешние ключи | psql, команда `\d public.products` |
| 11 | INSERT при регистрации, UPDATE количества, DELETE из корзины, массовая загрузка тестовых данных | Сайт и SQL |
| 12 | ILIKE и EXISTS в каталоге, BETWEEN, CASE и регулярное выражение в Stock audit | Shop и отчёты |
| 13 | AVG, MIN, MAX, COUNT DISTINCT, статистика цен и STRING_AGG, HAVING и доля продаж, ARRAY_AGG | Brand prices, Best sellers, practice.sql |
| 14 | JOIN товаров и позиций заказа, SELF JOIN категорий, RIGHT JOIN брендов, FULL JOIN остатков, CROSS JOIN месяцев и статусов | reports.sql |
| 15 | Рекурсивное дерево, RANK внутри категории, UNION, EXCEPT, INTERSECT, сводка по способам оплаты и обратное преобразование | Отчёты и practice.sql |
| 16 | Транзакция оформления заказа, проверка числа обновлённых строк, COMMIT и ROLLBACK. SAVEPOINT, REPEATABLE READ и блокировки | checkout и practice.sql |
| 17 | CSV из панели, выборочный экспорт и импорт через промежуточную таблицу, сверка цен, резервная копия | Download CSV, transfer.psql, команды ниже |

Не все упражнения воспроизведены. Отдельно остаются сравнение четырёх уровней изоляции в двух сессиях, варианты ON DELETE и 1:1, обработка ошибочных CSV, инкрементальные копии, WAL и PITR. Не меняй глобальные настройки PostgreSQL ради демонстрации. Проверка на SQL injection — отдельное задание. Для объяснения открой shop в app.py и покажи, что текст поиска передаётся вторым аргументом execute через параметры %s. Проверь поиск по L'Oreal Paris и объясни, почему апостроф остаётся частью названия. Это проверка обработки ввода, не демонстрация атаки.

## Проверка установки и переноса

Команды для терминала macOS из корня проекта с установленными клиентами PostgreSQL. Используй новые имена баз. При любой ошибке остановись. Не выполняй в рабочей базе. Подставь свою роль через -U при необходимости.

```bash
createdb beauty_review
psql -X -v ON_ERROR_STOP=1 -d beauty_review -f database/beauty_store_demo.sql
psql -X -v ON_ERROR_STOP=1 -d beauty_review -f reports/practice.sql
work=$(mktemp -d)
cp reports/transfer.psql "$work/"
(cd "$work" && psql -X -d beauty_review -f transfer.psql)
pg_dump -Fc -d beauty_review -f "$work/demo.dump"
createdb beauty_restore_test
pg_restore --exit-on-error --no-owner -d beauty_restore_test "$work/demo.dump"
psql -d beauty_restore_test -c 'SELECT count(*) FROM products'
```

Ожидается 40 товаров, 60 вариантов, 15 брендов, 60 строк CSV, 0 расхождений и 40 товаров после восстановления. Дамп и CSV остаются во временной папке. Уровень изоляции в practice.sql действует только в этой транзакции.
