ALTER TABLE reservations
DROP CONSTRAINT reservations_no_overlap IF EXISTS reservations_no_overlap;
DROP TRIGGER IF EXISTS trg_reservations_upd on reservations;
DROP TABLE IF EXISTS reservations;