-- Расширения: UUID/crypto и citext для case-insensitive email
CREATE EXTENSION IF NOT EXISTS pgcrypto; -- включение встроенных функций для генерации UUID
CREATE EXTENSION IF NOT EXISTS citext; -- включение встроенных функций для case-insensitive email