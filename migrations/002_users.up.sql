CREATE TABLE users (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(), -- генерируем рандомный uid для юзера
    email         CITEXT UNIQUE NOT NULL, -- email не чувствителен к регистру
    password_hash TEXT NOT NULL, -- храним хеш пароля
    role          TEXT NOT NULL CHECK (role IN ('user','manager','admin')),
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

--  Триггер - автоматическая реакция базы на некоторое событие (OR REPLACE - это просто полезная практика)
CREATE OR REPLACE FUNCTION set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now(); -- NEW хранит новые значения строки
    RETURN NEW;
END $$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_users_upd ON users;

CREATE TRIGGER trg_users_upd
BEFORE UPDATE ON users
FOR EACH ROW EXECUTE FUNCTION set_updated_at();