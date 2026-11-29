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

Ключи anime и characters не используем, так как они в API неполные.

### Схема целевой таблицы

Целевая БД — Postgres

Назвал БД test в честь нашей продовой базы данных на работе, которой недавно исполнилось 5 лет. "There is nothing more permanent than temporary solutions".



![Архитектура БД](<imgs/Screenshot 2026-11-29 205100.png>)

### Архитектура пайплайна

Nekosia REST API -> Jupyter Notebook (Extract -> Transform -> Load) -> PostgreSQL.

Сначала загружаем тэги, потом батчами изображения и связи с тэгами.

При ошибке API выполняется один ретрай, после второй ошибки выполнение останавливается. Ошибки записи в БД логируются.

### Как запустить

Нужны Python 3.12, Git и запущенный Docker Desktop. Команды — для PowerShell на Windows.

1. Клонируем репозиторий:

```powershell
git clone https://github.com/Hell-Writer/data_engineering_hw1.git
cd data_engineering_hw1
```

2. Создаём .env и заполняем параметры подключения:

```powershell
Copy-Item .env.example .env
```

3. Устанавливаем зависимости:

```powershell
python -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python -m pip install jupyterlab ipykernel
```

4. Поднимаем БД и дожидаемся статуса healthy:

```powershell
docker compose up -d
docker compose ps
```

5. Запускаем Jupyter из папки notebooks, чтобы работал путь ../.env:

```powershell
cd notebooks
python -m jupyter lab
```

Открываем etl.ipynb, выбираем ядро окружения venv и выполняем все ячейки сверху вниз.

6. В другом терминале из корня проекта проверяем таблицы:

```powershell
$dbUser = (docker compose exec -T postgres printenv POSTGRES_USER).Trim()
$dbName = (docker compose exec -T postgres printenv POSTGRES_DB).Trim()
docker compose exec postgres psql -U $dbUser -d $dbName -c "SELECT COUNT(*) FROM anime_tags; SELECT COUNT(*) FROM anime_images; SELECT COUNT(*) FROM images_to_tags;"
```

### Результат

![Результат](<imgs/Screenshot 2026-11-29 205100.png>)

### Что можно улучшить

- В трансформациях обходить массив images целиком вместо подсчёта полей ответа.
- Добавить таймаут запросов и паузу перед ретраем.
- Проверять обязательные поля JSON и настройки .env.
- Записывать изображения и связи с тэгами в одной транзакции.
- Добавить проверку количества связей и отсутствия дублей.

