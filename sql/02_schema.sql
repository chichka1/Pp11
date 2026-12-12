BEGIN;
CREATE SCHEMA repair;
CREATE TABLE repair.clients (
    client_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL CHECK (btrim(full_name) <> ''),
    email text NOT NULL UNIQUE CHECK (email LIKE '_%@_%._%')
);
CREATE TABLE repair.devices (
    device_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    client_id integer NOT NULL REFERENCES repair.clients
        ON UPDATE CASCADE ON DELETE RESTRICT,
    model text NOT NULL CHECK (btrim(model) <> ''),
    serial_no text NOT NULL UNIQUE CHECK (btrim(serial_no) <> '')
);
CREATE TABLE repair.staff (
    staff_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name text NOT NULL CHECK (btrim(full_name) <> ''),
    specialty text NOT NULL CHECK (btrim(specialty) <> '')
);
CREATE TABLE repair.services (
    service_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    title text NOT NULL UNIQUE CHECK (btrim(title) <> ''),
    price numeric(10,2) NOT NULL
        CHECK (price >= 0 AND price <> 'NaN')
);
CREATE TABLE repair.orders (
    order_id integer GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    device_id integer NOT NULL REFERENCES repair.devices
        ON UPDATE CASCADE ON DELETE RESTRICT,
    staff_id integer NOT NULL REFERENCES repair.staff
        ON UPDATE CASCADE ON DELETE RESTRICT,
    opened_on date NOT NULL DEFAULT current_date,
    due_on date,
    status text NOT NULL DEFAULT 'accepted'
        CHECK (status IN ('accepted','working','done','cancelled')),
    closed_on date,
    CONSTRAINT plan_dates CHECK (due_on >= opened_on),
    CONSTRAINT final_dates CHECK (closed_on >= opened_on),
    CONSTRAINT done_date CHECK ((status = 'done') = (closed_on IS NOT NULL))
);
CREATE TABLE repair.items (
    order_id integer NOT NULL REFERENCES repair.orders
        ON UPDATE CASCADE ON DELETE CASCADE,
    service_id integer NOT NULL REFERENCES repair.services
        ON UPDATE CASCADE ON DELETE RESTRICT,
    qty integer NOT NULL DEFAULT 1 CHECK (qty > 0),
    unit_price numeric(10,2) NOT NULL
        CHECK (unit_price >= 0 AND unit_price <> 'NaN'),
    PRIMARY KEY (order_id, service_id)
);
COMMIT;
