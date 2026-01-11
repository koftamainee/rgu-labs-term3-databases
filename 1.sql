-- CREATE DATABASE t01_library -- switch to it as well
CREATE TYPE book_state AS ENUM ('отличное', 'хорошее', 'удовлетворительное', 'ветхое', 'утеряна');
CREATE TYPE book_status AS ENUM ('в наличии', 'выдана', 'забронирована');

CREATE TABLE IF NOT EXISTS public.author (
                                             id SERIAL PRIMARY KEY,
                                             last_name VARCHAR NOT NULL,
                                             first_name VARCHAR NOT NULL
);

CREATE TABLE IF NOT EXISTS public.publishing_house (
                                                       id SERIAL PRIMARY KEY,
                                                       name VARCHAR NOT NULL,
                                                       city VARCHAR NOT NULL
);

CREATE TABLE IF NOT EXISTS public.book (
                                           id SERIAL PRIMARY KEY,
                                           title VARCHAR NOT NULL,
                                           author_id INTEGER NOT NULL,
                                           publishing_house_id INTEGER NOT NULL,
                                           edition VARCHAR,
                                           publication_year INTEGER NOT NULL CHECK (
                                               publication_year > 0
                                                   AND publication_year <= EXTRACT(
                                                       YEAR
                                                       FROM current_date
                                                                           )
                                               ),
                                           circulation INTEGER CHECK (circulation > 0),
                                           FOREIGN KEY (author_id) REFERENCES public.author (id),
                                           FOREIGN KEY (publishing_house_id) REFERENCES public.publishing_house (id)
);

CREATE TABLE IF NOT EXISTS public.reader (
                                             ticket_number VARCHAR PRIMARY KEY,
                                             last_name VARCHAR NOT NULL,
                                             first_name VARCHAR NOT NULL,
                                             birth_date DATE NOT NULL CHECK (birth_date <= current_date),
                                             gender CHAR(1) NOT NULL CHECK (gender IN ('M', 'F')),
                                             registration_date DATE NOT NULL DEFAULT current_date
                                                 CHECK (registration_date <= current_date)
);

CREATE TABLE IF NOT EXISTS public.book_instance (
                                                    inventory_number VARCHAR PRIMARY KEY,
                                                    book_id INTEGER NOT NULL,
                                                    state book_state NOT NULL,
                                                    status book_status NOT NULL DEFAULT 'в наличии',
                                                    room_number INTEGER,
                                                    shelf_number INTEGER,
                                                    cell_number INTEGER,
                                                    FOREIGN KEY (book_id) REFERENCES public.book (id)
);

CREATE TABLE IF NOT EXISTS public.issuance (
                                               ticket_number VARCHAR NOT NULL,
                                               inventory_number VARCHAR NOT NULL,
                                               issue_datetime TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                                   CHECK (issue_datetime <= CURRENT_TIMESTAMP),
                                               expected_return_date DATE NOT NULL
                                                   CHECK (expected_return_date >= issue_datetime),
                                               actual_return_date DATE DEFAULT NULL
                                                   CHECK (
                                                       actual_return_date IS NULL
                                                           OR actual_return_date >= issue_datetime
                                                       ),
                                               PRIMARY KEY (ticket_number, inventory_number),
                                               FOREIGN KEY (ticket_number) REFERENCES public.reader (ticket_number),
                                               FOREIGN KEY (inventory_number) REFERENCES public.book_instance (inventory_number)
);

CREATE TABLE IF NOT EXISTS public.booking (
                                              booking_id SERIAL PRIMARY KEY,
                                              ticket_number VARCHAR NOT NULL,
                                              book_id INTEGER NOT NULL,
                                              min_condition book_state NOT NULL,
                                              booking_datetime TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                              FOREIGN KEY (ticket_number) REFERENCES public.reader (ticket_number),
                                              FOREIGN KEY (book_id) REFERENCES public.book (id)
);
