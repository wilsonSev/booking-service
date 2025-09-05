-- Рестики
CREATE TABLE restaurants (
    id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name       TEXT NOT NULL,
    tz         TEXT NOT NULL, -- timezone (Europe/Zurich)
    address    TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Залы
CREATE TABLE halls (
    id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    restaurant_id UUID NOT NULL REFERENCES restaurants(id) ON DELETE CASCADE, -- связь многие к одному, foreign key - если удалить ресторан, удалятся и залы
    name          TEXT NOT NULL,
    created_at    TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at    TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_halls_restaurant ON halls(restaurant_id); -- Оптимизация поиска, основанная на B-дереве

-- Столики
CREATE TABLE tables (
    id             UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    hall_id        UUID NOT NULL REFERENCES halls(id) ON DELETE CASCADE, -- Если удаляется зал, то удаляются и его столики
    code           TEXT NOT NULL, -- номер столика (не айдишник)
    capacity       INT  NOT NULL CHECK (capacity > 0),
    joinable_group TEXT, -- Группа столов, которые можно объединить
    status         TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active','blocked','out_of_order')),
    created_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    updated_at     TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (hall_id, code)
);
CREATE INDEX IF NOT EXISTS idx_tables_hall ON tables(hall_id);
CREATE INDEX IF NOT EXISTS idx_tables_joinable ON tables(joinable_group);

CREATE TRIGGER trg_restaurants_upd
BEFORE UPDATE ON restaurants
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_halls_upd
BEFORE UPDATE ON halls
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE TRIGGER trg_tables_upd
BEFORE UPDATE ON tables
FOR EACH ROW EXECUTE FUNCTION set_updated_at();