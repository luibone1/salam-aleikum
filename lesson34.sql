-- ++==++==++==++==++==++==++==++==++==++==++==++==++==++==++==:]

DROP TABLE IF EXISTS bookings;
DROP TABLE IF EXISTS rooms;
DROP TABLE IF EXISTS guests;
DROP TABLE IF EXISTS room_types;


CREATE TABLE room_types (
    id              SERIAL PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    capacity        SMALLINT NOT NULL CHECK (capacity > 0),
    price_per_night NUMERIC(7,2) NOT NULL CHECK (price_per_night > 0)
);


CREATE TABLE rooms (
    number       VARCHAR(10) PRIMARY KEY,
    floor        SMALLINT NOT NULL,
    room_type_id INTEGER NOT NULL REFERENCES room_types(id)
);


CREATE TABLE guests (
    id         SERIAL PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name  VARCHAR(50) NOT NULL,
    email      VARCHAR(100) NOT NULL UNIQUE,
    phone      VARCHAR(20),
    country    VARCHAR(50)
);


CREATE TABLE bookings (

    id          SERIAL PRIMARY KEY,

    guest_id    INTEGER NOT NULL REFERENCES guests(id),

    room_number VARCHAR(10) NOT NULL REFERENCES rooms(number),

    check_in    DATE NOT NULL,
    check_out   DATE NOT NULL,

    status      VARCHAR(20) NOT NULL DEFAULT 'confirmed'

                CHECK (status IN ('confirmed', 'cancelled', 'completed')),

    CHECK (check_out > check_in)
);


INSERT INTO room_types (name, capacity, price_per_night) VALUES
('სტანდარტული', 2, 120.00),
('დელუქსი',     2, 180.00),
('საოჯახო',     4, 250.00),
('ლუქსი',       2, 400.00);


INSERT INTO rooms (number, floor, room_type_id) VALUES
('101', 1, 1),  
('102', 1, 1),  
('201', 2, 2),  
('202', 2, 3),  
('301', 3, 3);  


INSERT INTO guests (first_name, last_name, email, phone, country) VALUES
('ნიკა',    'ბერიძე',       'nika@mail.ge',   '599111222', 'საქართველო'),
('Anna',    'Schmidt',      'anna@mail.de',   NULL,        'გერმანია'),
('მარიამ',  'კვარაცხელია',  'mariam@mail.ge', '577222333', 'საქართველო'),
('Omar',    'Haddad',       'omar@mail.jo',   '962790001', 'იორდანია'),
('თამარ',   'ლომიძე',       'tamar@mail.ge',  '555444333', 'საქართველო');


SELECT id, first_name, last_name FROM guests ORDER BY id;


INSERT INTO bookings (guest_id, room_number, check_in, check_out, status) VALUES
(1, '101', '2026-12-01', '2026-12-04', 'completed'),
(2, '201', '2026-12-10', '2026-12-15', 'confirmed'),
(3, '202', '2026-12-20', '2026-12-23', 'confirmed'),
(1, '301', '2026-12-24', '2026-12-28', 'confirmed'),
(4, '101', '2026-01-18', '2026-01-20', 'cancelled');


SELECT r.number,
       r.floor,
       rt.name AS room_type,
       rt.capacity,
       rt.price_per_night


FROM rooms r

JOIN room_types rt ON rt.id = r.room_type_id

ORDER BY r.number;


SELECT b.id,
       g.first_name || ' ' || g.last_name AS guest,
       b.room_number,
       rt.name AS room_type,
       b.check_in,
       b.check_out,
       b.status


FROM bookings b

JOIN guests g     ON g.id = b.guest_id

JOIN rooms r      ON r.number = b.room_number

JOIN room_types rt ON rt.id = r.room_type_id

ORDER BY b.check_in;


SELECT b.id,
       g.first_name || ' ' || g.last_name AS guest,
       (b.check_out - b.check_in) AS nights,
       rt.price_per_night,
       (b.check_out - b.check_in) * rt.price_per_night AS room_cost


FROM bookings b

JOIN guests g     ON g.id = b.guest_id

JOIN rooms r      ON r.number = b.room_number

JOIN room_types rt ON rt.id = r.room_type_id

WHERE b.status <> 'cancelled'

ORDER BY b.id;


SELECT b.id,
       b.room_number,
       rt.name AS room_type,
       b.check_in,
       b.check_out,
       b.status


FROM bookings b

JOIN guests g     ON g.id = b.guest_id

JOIN rooms r      ON r.number = b.room_number

JOIN room_types rt ON rt.id = r.room_type_id

WHERE g.email = 'nika@mail.ge'

ORDER BY b.check_in;

SELECT g.id, g.first_name, g.last_name

FROM guests g

LEFT JOIN bookings b ON b.guest_id = g.id

WHERE b.id IS NULL;

SELECT r.number

FROM rooms r

LEFT JOIN bookings b ON b.room_number = r.number

WHERE b.id IS NULL;

SELECT rt.id, rt.name

FROM room_types rt

LEFT JOIN rooms r ON r.room_type_id = rt.id

WHERE r.number IS NULL;


SELECT r.number,
       rt.name AS room_type,
       g.last_name,
       b.check_in,
       b.status


FROM rooms r

JOIN room_types rt ON rt.id = r.room_type_id

LEFT JOIN bookings b ON b.room_number = r.number

LEFT JOIN guests g   ON g.id = b.guest_id

ORDER BY r.number, b.check_in;

INSERT INTO bookings (guest_id, room_number, check_in, check_out)
VALUES (5, '102', '2027-01-05', '2027-01-08')
RETURNING id, status;


SELECT b.id,
       g.first_name || ' ' || g.last_name AS guest,
       b.room_number,
       rt.name AS room_type,
       (b.check_out - b.check_in) * rt.price_per_night AS room_cost


FROM bookings b

JOIN guests g     ON g.id = b.guest_id

JOIN rooms r      ON r.number = b.room_number

JOIN room_types rt ON rt.id = r.room_type_id

WHERE b.id = 6;

INSERT INTO bookings (guest_id, room_number, check_in, check_out)
 
VALUES (99, '101', '2027-02-01', '2027-02-03');

INSERT INTO bookings (guest_id, room_number, check_in, check_out)
VALUES (1, '999', '2027-02-01', '2027-02-03');

INSERT INTO bookings (guest_id, room_number, check_in, check_out)
VALUES (1, '101', '2027-02-05', '2027-02-01');


INSERT INTO bookings (guest_id, room_number, check_in, check_out, status)
VALUES (1, '101', '2027-02-01', '2027-02-03', 'pending');

DELETE FROM room_types WHERE name = 'სტანდარტული';

DELETE FROM guests WHERE email = 'omar@mail.jo';

DELETE FROM bookings WHERE id = 5 RETURNING id, status;

DELETE FROM guests WHERE email = 'omar@mail.jo'

RETURNING first_name, last_name;

UPDATE room_types SET price_per_night = 200.00 WHERE name = 'დელუქსი';

DELETE FROM room_types WHERE name = 'ლუქსი' RETURNING name;

-- ++==++==++==++==++==++==++==++==++==++==++==++==++==++==++==:]

