# ДЗ-1

### Источник данных

В качестве источника я выбрал REST API с safe for work рисунками аниме-девочек Nekosia: https://nekosia.cat

Во-первых, я люблю аниме девочек. Во-вторых, у него бесплатное API без аутентификации

Загружаем 800 картинок (40 запросов по 20 изображений) и список тэгов


### Схема данных

1. Список изображений: GET https://api.nekosia.cat/api/v1/images/catgirl?count=20&session=ip

Cхема:

```
{
    "success": Boolean,
    "status": Int,
    "key": undefined || String,
    "count": Int,
    "images": [
        "id": String,
        "colors": { 
            "main": "#Hex",
            "palette": ["#Hex1", "#Hex2", "#Hex3", "#Hex4", "#Hex5", "#Hex6","#Hex7", "#Hex8",
                        "#Hex9", "#Hex10", "#Hex11", "#Hex12", "#Hex13", "#Hex14"] 
        },
        "image": {
            "original": { "url": String, "extension": String },
            "compressed": { "url": String, "extension": String }
        },
        "metadata": {
            "original": {
                "width": Int,
                "height": Int,
                "size": Int,
                "extension": String,
                "colorProfile": String || null
            },
            "compressed": {
                "width": Int,
                "height": Int,
                "size": Int,
                "extension": String,
                "colorProfile": String || null
            }
        },
        "category": String,
        "tags": [String, String, String, String, String...],
        "rating": "safe" || "suggestive",
        "anime": {
            "title": String || null,
            "character": String || null 
            },
        "source": {
            "url": String || null,
            "direct": String || null
            },
        "attribution": {
            "artist": {
                "username": String || null, 
                "profile": String || null
            },
            "copyright": String || null 
        }
    ]
}
```

2. Список всех тэгов: GET https://api.nekosia.cat/api/v1/tags

```text
{
    "status": Int,
    "success": Boolean,
    "tags": [String, String, String, String...],
    "anime": [String, String, String, String...],
    "characters": [String, String, String, String...]
}
```

Ключи anime и characters не используем, так как они в API неполные

### Схема целевой таблицы

Целевая БД — Postgres

Назвал БД test в честь нашей продовой базы данных на работе, которой недавно исполнилось 5 лет. "There is nothing more permanent than temporary solutions"



![Архитектура БД](<imgs/Screenshot 2026-11-29 205100.png>)

### Архитектура пайплайна

Nekosia REST API -> Jupyter Notebook (Extract -> Transform -> Load) -> PostgreSQL.

Сначала загружаем тэги, потом батчами изображения и связи с тэгами.

При ошибке API выполняется один ретрай, после второй ошибки выполнение останавливается. Ошибки записи в БД логируются.

### Как запустить

Нужны Python 3.12, Git и запущенный Docker Desktop. Команды — для PowerShell на Windows.

1. Клонируем репозиторий:

```
git clone https://github.com/Hell-Writer/data_engineering_hw1.git
cd data_engineering_hw1
```

2. Создаём .env и заполняем параметры подключения:

```
Copy-Item .env.example .env
```

3. Устанавливаем зависимости:

```
python -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m pip install jupyterlab ipykernel
```

4. Поднимаем БД и дожидаемся статуса healthy:

```
docker compose up -d
docker compose ps
```

5. В VS Code открываем корневую папку репозитория (У меня иначе юпитер не видел ядро из venv)

6. Открываем etl.ipynb, выбираем ядро окружения venv и выполняем все ячейки сверху вниз.

### Результат

![Результат](<imgs/Screenshot 2026-11-29 220637.png>)
![Результат](<imgs/Screenshot 2026-11-29 220616.png>)

### Что можно улучшить

- Проверять обязательные поля JSON и настройки .env.
- Добавить больше логирования
- Выбрать другой API, у которого будет пагинация и сортировка для идемпотентности

