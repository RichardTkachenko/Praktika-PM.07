# Практика ПМ.07, вариант 13, Аптека

Учебная практика по профессиональному модулю ПМ.07 Соадминистрирование и автоматизация баз данных и серверов.

## Среда

- Debian 12
- MariaDB 10.11.6
- DBeaver 25.2.0
- Исходная база: pm07_v13
- Проверочная база: pm07_v13_restore
- Предметные таблицы: medicines, batches, sales
- Служебная таблица: access_probe

## Файлы

- input.sql: исходные данные варианта 13
- run.sh: ежедневная выгрузка лекарств с истекающим сроком годности
- config.example.env: пример конфигурации без пароля
- Otchet_o_vypolnenii_proekta.docx: отчет о практике
- Prilozhenie_1_PM.07.pptx: презентация

## Подготовка

1. Создать config.env по примеру config.example.env.
2. Создать auth/client.cnf с параметрами подключения. Файл не входит в репозиторий.
3. Выполнить chmod 600 auth/client.cnf.
4. Загрузить input.sql в базу pm07_v13.

## Запуск

```bash
bash ./run.sh
```

Ожидаемый результат:

- out/expiring-medicines.csv с колонками name,expires_on,quantity;
- две строки: medicines 1, 2026-11-10, 1 и medicines 3, 2026-11-07, 3;
- out/expiring-medicines-summary.txt с date=2026-11-04, rows=2, total_quantity=4;
- запись в logs/run.log.

## Расписание

```cron
0 3 * * * /bin/bash "$HOME/pm07/run.sh" >> "$HOME/pm07/logs/cron.log" 2>&1
```

Запуск от учетной записи student.

## Проверки

- В каждой предметной таблице 4 строки, SUM(id)=10, SUM(amount)=100.
- Роли admin, app_user, readonly.
- Резервная копия manual.sql, SHA-256 указан в отчете.
- Восстановление в pm07_v13_restore.
- Контролируемый отказ: неизвестная база, код 1 и ERROR в журнале.

## Безопасность

Пароли, auth/client.cnf, config.env, журналы, резервные копии и результаты выгрузки в репозиторий не включены.
