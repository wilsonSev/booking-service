CREATE EXTENSION IF NOT EXISTS btree_gist; -- для того, чтобы можно было сравнивать gist индексы типов int, uuid, text и др.

-- Таблица со всеми бронями
CREATE TABLE reservations (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(), -- uid для reservation
  table_id UUID NOT NULL REFERENCES tables(id) ON DELETE RESTRICT, -- не позволяем удалить стол, пока не отменим все брони
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  time_range TSTZRANGE NOT NULL, -- промежуток резервации [start, end)
  guests_count INT NOT NULL CHECK (guests_count > 0),
  status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'canceled')),
  note TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),

  -- базовые инварианты
  CHECK (lower(time_range) < upper(time_range))
);

CREATE TRIGGER trg_reservations_upd
BEFORE UPDATE ON reservations
FOR EACH ROW EXECUTE FUNCTION set_updated_at();

CREATE INDEX IF NOT EXISTS idx_reservation_table_range ON reservations USING GIST (table_id, time_range);

ALTER TABLE reservations
ADD CONSTRAINT reservations_no_overlap -- делаем ограничение: брони не могут пересекаться по времени
EXCLUDE USING GIST (
  table_id WITH =,
  time_range WITH &&
)
WHERE (status = 'active'); -- отменённые не мешают новым