# bdb

Файлы key=value для banix: загрузка и сохранение ключей по префиксу, чтение, запись, удаление.

| field | value |
|---|---|
| kind | lib |
| version | 0.1.0 |
| category | lib |
| lib | `bdb` |
| license | MIT |

`:.bdb.load file prefix varprefix` загружает в переменные все ключи, начинающиеся с `prefix`; `:.bdb.save` записывает их обратно и сохраняет остальные ключи. Значения сохраняют кавычки и спецсимволы.

Как команда: `bdb file list [prefix]`, `bdb file get key`, `bdb file set key value`, `bdb file del key`.

Пакет [banix](https://github.com/slnknrr-dev/banix-system-in-batchfile-for-sysadmin) — Unix-подобного окружения для Windows на batch.

## Установка

```bat
batget install bdb
```

## Состояние

Работает. Код следует второму соглашению о вызове banix; вывод и коды выхода совпадают с первой версией.

## Лицензия

MIT, см. [LICENSE.md](LICENSE.md). English: [README.md](README.md).
