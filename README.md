# Pizzeria

Учебный full-stack сайт пиццерии: меню из базы данных, регистрация, корзина на сервере, виртуальный кошелёк, промокоды и повтор последнего заказа.

**Демо:** [lantin-creator.github.io/Pizzeria](https://lantin-creator.github.io/Pizzeria/)
> Оплата виртуальная: заказы оплачиваются с внутреннего кошелька, реальные платежи не подключены.

![Главная](docs/screenshots/home.png)
![Корзина](docs/screenshots/cart.png)

## Что умеет

- Регистрация и вход через Supabase Auth, профиль с аватаром (Supabase Storage)
- Меню из БД: категории, варианты размеров с ценами
- Корзина хранится на сервере для каждого пользователя
- Кошелёк с пополнением, оформление заказа **одной транзакцией в БД** (списание, создание заказа и позиций, запись операции)
- Промокоды с проверкой срока, минимальной суммы, лимитов и повторного использования
- «Последний заказ» и повтор: в корзину или сразу с оплатой
- Сервер проверяет токен Supabase на каждом защищённом запросе; входные данные валидируются

## Стек

| Слой | Технологии |
|---|---|
| Frontend | React 19, Vite, React Router, Supabase JS |
| Backend | Node.js, Express 5, Prisma (pg adapter), Supabase JS для проверки токена |
| БД | PostgreSQL (Supabase): таблицы, SQL-функции `checkout_order`, `topup_wallet`, `promo_discount` |
| Деплой | GitHub Pages (frontend), Supabase (Auth, БД, Storage) |

## Запуск локально

Нужен проект на [supabase.com](https://supabase.com) (бесплатного тарифа достаточно) и Node.js 20+.

1. В SQL Editor Supabase выполни `db/schema.sql` (таблицы, функции, триггеры) и `db/seed.sql` (меню).
2. Создай бакет `avatars` в Storage.
3. Установи зависимости и настрой окружение:

```bash
npm install
npm --prefix server install

cp .env.example .env.local
cp server/.env.example server/.env
# впиши ключи из Supabase: Project Settings → API / Database
```

4. Запусти frontend и backend вместе:

```bash
npm run dev
```

Frontend: <http://localhost:5173/Pizzeria/> · API: <http://localhost:3001/health>

### Переменные окружения

`.env.local` (frontend):

| Переменная | Описание |
|---|---|
| `VITE_SUPABASE_URL` | URL проекта Supabase |
| `VITE_SUPABASE_PUBLISHABLE_KEY` | публичный (publishable) ключ |
| `VITE_API_URL` | адрес API, локально `http://localhost:3001` |

`server/.env`:

| Переменная | Описание |
|---|---|
| `SUPABASE_URL`, `SUPABASE_PUBLISHABLE_KEY` | для проверки токена пользователя |
| `DATABASE_URL` | строка подключения через пулер (режим `DB_MODE=tx`) |
| `DIRECT_URL` | прямая строка подключения |
| `DB_MODE` | `tx` — использовать пулер, иначе прямое подключение |
| `CLIENT_ORIGIN` | origin фронтенда для CORS (можно несколько через запятую) |
| `PORT` | порт API (по умолчанию 3001) |

## API

Все маршруты, кроме `/products` и `/health`, требуют заголовок `Authorization: Bearer <supabase access token>`.

| Метод | Путь | Описание |
|---|---|---|
| GET | `/products` | меню с вариантами и ценами |
| GET | `/cart` | корзина и итог |
| POST | `/cart/items` | добавить позицию |
| PATCH, DELETE | `/cart/items/:variantId` | изменить количество, удалить |
| DELETE | `/cart` | очистить корзину |
| GET | `/wallet` | баланс |
| POST | `/wallet/topup` | пополнить |
| POST | `/promo/check` | проверить промокод для текущей корзины |
| POST | `/orders/checkout` | оформить и оплатить заказ |
| GET | `/orders/last` | последний заказ |
| POST | `/orders/:id/repeat` | повторить заказ (`mode`: `cart` или `pay`) |
| GET | `/health` | проверка сервера и БД |

## Безопасность и ограничения

- **Деньги защищены на уровне БД.** Ограничения `CHECK (balance >= 0)`, `CHECK (quantity > 0)`, уникальность позиции в корзине; оформление заказа выполняется одной SQL-функцией с блокировкой кошелька (`FOR UPDATE`) и условным списанием, поэтому параллельные запросы не уводят баланс в минус.
- **Row Level Security** включён на всех таблицах: клиент с публичным ключом Supabase может только читать свои данные, любые изменения идут через серверное API. У корзины и промокодов прямого доступа нет вовсе.
- Дополнительные меры (закрытие денежных функций для REST API, ограничение аватаров по размеру и типу) — в `db/hardening.sql`.
- Оплата виртуальная; пополнение кошелька не идемпотентно (повторный запрос зачислит сумму повторно) — для демо это осознанное упрощение.
- Автотестов пока нет.

## Структура

```
src/                 frontend: страницы, каталог, корзина, кошелёк, авторизация
server/src/routes/   products, cart, wallet, orders, promo
server/src/auth.js   проверка токена Supabase
db/                  SQL: схема, функции, начальные данные
```