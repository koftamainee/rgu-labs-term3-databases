-- ========== AUTHORS ==========
CREATE OR REPLACE FUNCTION add_author(
    p_last_name VARCHAR,
    p_first_name VARCHAR
)
    RETURNS INT
AS $$
DECLARE
    new_id INT;
BEGIN
    INSERT INTO public.author (last_name, first_name)
    VALUES (p_last_name, p_first_name)
    RETURNING id INTO new_id;

    RETURN new_id;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE update_author(
    p_id INT,
    p_last_name VARCHAR,
    p_first_name VARCHAR
)
AS $$
BEGIN
    UPDATE public.author
    SET last_name = p_last_name,
        first_name = p_first_name
    WHERE id = p_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Author with id=% not found', p_id;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE delete_author(p_id INT)
AS $$
BEGIN
    DELETE FROM public.author
    WHERE id = p_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Author with id=% not found', p_id;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_author_by_id(p_id INT)
    RETURNS TABLE (
                      id INT,
                      last_name VARCHAR,
                      first_name VARCHAR
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT a.id, a.last_name, a.first_name
        FROM public.author a
        WHERE a.id = p_id;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_all_authors()
    RETURNS TABLE (
                      id INT,
                      last_name VARCHAR,
                      first_name VARCHAR
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT a.id, a.last_name, a.first_name
        FROM public.author a
        ORDER BY a.last_name, a.first_name;
END;
$$ LANGUAGE plpgsql;


-- ========== PUBLISHING_HOUSES ==========
CREATE OR REPLACE FUNCTION add_publishing_house(
    p_name VARCHAR,
    p_city VARCHAR
)
    RETURNS INT
AS $$
DECLARE
    new_id INT;
BEGIN
    INSERT INTO public.publishing_house (name, city)
    VALUES (p_name, p_city)
    RETURNING id INTO new_id;

    RETURN new_id;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE update_publishing_house(
    p_id INT,
    p_name VARCHAR,
    p_city VARCHAR
)
AS $$
BEGIN
    UPDATE public.publishing_house
    SET name = p_name,
        city = p_city
    WHERE id = p_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Publishing house with id=% not found', p_id;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE delete_publishing_house(p_id INT)
AS $$
BEGIN
    DELETE FROM public.publishing_house
    WHERE id = p_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Publishing house with id=% not found', p_id;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_publishing_house_by_id(p_id INT)
    RETURNS TABLE (
                      id INT,
                      name VARCHAR,
                      city VARCHAR
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT ph.id, ph.name, ph.city
        FROM public.publishing_house ph
        WHERE ph.id = p_id;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_all_publishing_houses()
    RETURNS TABLE (
                      id INT,
                      name VARCHAR,
                      city VARCHAR
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT ph.id, ph.name, ph.city
        FROM public.publishing_house ph
        ORDER BY ph.name;
END;
$$ LANGUAGE plpgsql;

-- ========== BOOKS ==========
CREATE OR REPLACE FUNCTION add_book(
    p_title VARCHAR,
    p_author_id INT,
    p_publishing_house_id INT,
    p_edition VARCHAR,
    p_publication_year INT,
    p_circulation INT
)
    RETURNS INT
AS $$
DECLARE
    new_id INT;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.author WHERE id = p_author_id) THEN
        RAISE EXCEPTION 'Author with id=% not found', p_author_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.publishing_house WHERE id = p_publishing_house_id) THEN
        RAISE EXCEPTION 'Publishing house with id=% not found', p_publishing_house_id;
    END IF;

    INSERT INTO public.book (title, author_id, publishing_house_id, edition, publication_year, circulation)
    VALUES (p_title, p_author_id, p_publishing_house_id, p_edition, p_publication_year, p_circulation)
    RETURNING id INTO new_id;

    RETURN new_id;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE update_book(
    p_id INT,
    p_title VARCHAR,
    p_author_id INT,
    p_publishing_house_id INT,
    p_edition VARCHAR,
    p_publication_year INT,
    p_circulation INT
)
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.author WHERE id = p_author_id) THEN
        RAISE EXCEPTION 'Author with id=% not found', p_author_id;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.publishing_house WHERE id = p_publishing_house_id) THEN
        RAISE EXCEPTION 'Publishing house with id=% not found', p_publishing_house_id;
    END IF;

    UPDATE public.book
    SET title = p_title,
        author_id = p_author_id,
        publishing_house_id = p_publishing_house_id,
        edition = p_edition,
        publication_year = p_publication_year,
        circulation = p_circulation
    WHERE id = p_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Book with id=% not found', p_id;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE delete_book(p_id INT)
AS $$
BEGIN
    DELETE FROM public.book
    WHERE id = p_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Book with id=% not found', p_id;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_book_by_id(p_id INT)
    RETURNS TABLE (
                      id INT,
                      title VARCHAR,
                      author_id INT,
                      publishing_house_id INT,
                      edition VARCHAR,
                      publication_year INT,
                      circulation INT
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT b.id, b.title, b.author_id, b.publishing_house_id, b.edition, b.publication_year, b.circulation
        FROM public.book b
        WHERE b.id = p_id;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_all_books()
    RETURNS TABLE (
                      id INT,
                      title VARCHAR,
                      author_id INT,
                      publishing_house_id INT,
                      edition VARCHAR,
                      publication_year INT,
                      circulation INT
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT b.id, b.title, b.author_id, b.publishing_house_id, b.edition, b.publication_year, b.circulation
        FROM public.book b
        ORDER BY b.title;
END;
$$ LANGUAGE plpgsql;

-- ========== READERS ==========
CREATE OR REPLACE FUNCTION add_reader(
    p_ticket_number VARCHAR,
    p_last_name VARCHAR,
    p_first_name VARCHAR,
    p_birth_date DATE,
    p_gender CHAR(1),
    p_registration_date DATE DEFAULT current_date
)
    RETURNS VOID
AS $$
BEGIN
    IF p_birth_date > current_date THEN
        RAISE EXCEPTION 'Birth date cannot be in the future';
    END IF;

    IF p_registration_date > current_date THEN
        RAISE EXCEPTION 'Registration date cannot be in the future';
    END IF;

    IF p_gender NOT IN ('M', 'F') THEN
        RAISE EXCEPTION 'Gender must be M or F';
    END IF;

    INSERT INTO public.reader (ticket_number, last_name, first_name, birth_date, gender, registration_date)
    VALUES (p_ticket_number, p_last_name, p_first_name, p_birth_date, p_gender, p_registration_date);
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE update_reader(
    p_ticket_number VARCHAR,
    p_last_name VARCHAR,
    p_first_name VARCHAR,
    p_birth_date DATE,
    p_gender CHAR(1),
    p_registration_date DATE
)
AS $$
BEGIN
    IF p_birth_date > current_date THEN
        RAISE EXCEPTION 'Birth date cannot be in the future';
    END IF;

    IF p_registration_date > current_date THEN
        RAISE EXCEPTION 'Registration date cannot be in the future';
    END IF;

    IF p_gender NOT IN ('M', 'F') THEN
        RAISE EXCEPTION 'Gender must be M or F';
    END IF;

    UPDATE public.reader
    SET last_name = p_last_name,
        first_name = p_first_name,
        birth_date = p_birth_date,
        gender = p_gender,
        registration_date = p_registration_date
    WHERE ticket_number = p_ticket_number;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Reader with ticket_number=% not found', p_ticket_number;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE delete_reader(p_ticket_number VARCHAR)
AS $$
BEGIN
    DELETE FROM public.reader
    WHERE ticket_number = p_ticket_number;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Reader with ticket_number=% not found', p_ticket_number;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_reader_by_ticket(p_ticket_number VARCHAR)
    RETURNS TABLE (
                      ticket_number VARCHAR,
                      last_name VARCHAR,
                      first_name VARCHAR,
                      birth_date DATE,
                      gender CHAR(1),
                      registration_date DATE
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT r.ticket_number, r.last_name, r.first_name, r.birth_date, r.gender, r.registration_date
        FROM public.reader r
        WHERE r.ticket_number = p_ticket_number;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_all_readers()
    RETURNS TABLE (
                      ticket_number VARCHAR,
                      last_name VARCHAR,
                      first_name VARCHAR,
                      birth_date DATE,
                      gender CHAR(1),
                      registration_date DATE
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT r.ticket_number, r.last_name, r.first_name, r.birth_date, r.gender, r.registration_date
        FROM public.reader r
        ORDER BY r.last_name, r.first_name;
END;
$$ LANGUAGE plpgsql;


-- ========== BOOK_INSTANCES ==========
CREATE OR REPLACE PROCEDURE add_book_instance(
    p_inventory_number VARCHAR,
    p_book_id INT,
    p_state book_state,
    p_status book_status DEFAULT 'в наличии',
    p_room_number INT DEFAULT NULL,
    p_shelf_number INT DEFAULT NULL,
    p_cell_number INT DEFAULT NULL
)
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.book WHERE id = p_book_id) THEN
        RAISE EXCEPTION 'Book with id=% not found', p_book_id;
    END IF;

    INSERT INTO public.book_instance (
        inventory_number, book_id, state, status, room_number, shelf_number, cell_number
    )
    VALUES (
               p_inventory_number, p_book_id, p_state, p_status, p_room_number, p_shelf_number, p_cell_number
           );
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE update_book_instance(
    p_inventory_number VARCHAR,
    p_book_id INT,
    p_state book_state,
    p_status book_status,
    p_room_number INT,
    p_shelf_number INT,
    p_cell_number INT
)
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.book WHERE id = p_book_id) THEN
        RAISE EXCEPTION 'Book with id=% not found', p_book_id;
    END IF;

    UPDATE public.book_instance
    SET book_id = p_book_id,
        state = p_state,
        status = p_status,
        room_number = p_room_number,
        shelf_number = p_shelf_number,
        cell_number = p_cell_number
    WHERE inventory_number = p_inventory_number;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% not found', p_inventory_number;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE PROCEDURE delete_book_instance(p_inventory_number VARCHAR)
AS $$
BEGIN
    DELETE FROM public.book_instance
    WHERE inventory_number = p_inventory_number;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% not found', p_inventory_number;
    END IF;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_book_instance_by_inventory(p_inventory_number VARCHAR)
    RETURNS TABLE (
                      inventory_number VARCHAR,
                      book_id INT,
                      state book_state,
                      status book_status,
                      room_number INT,
                      shelf_number INT,
                      cell_number INT
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT bi.inventory_number, bi.book_id, bi.state, bi.status, bi.room_number, bi.shelf_number, bi.cell_number
        FROM public.book_instance bi
        WHERE bi.inventory_number = p_inventory_number;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE FUNCTION get_all_book_instances()
    RETURNS TABLE (
                      inventory_number VARCHAR,
                      book_id INT,
                      state book_state,
                      status book_status,
                      room_number INT,
                      shelf_number INT,
                      cell_number INT
                  )
AS $$
BEGIN
    RETURN QUERY
        SELECT bi.inventory_number, bi.book_id, bi.state, bi.status, bi.room_number, bi.shelf_number, bi.cell_number
        FROM public.book_instance bi
        ORDER BY bi.book_id, bi.inventory_number;
END;
$$ LANGUAGE plpgsql;


-- ========== ISSUE BOOK ==========
CREATE OR REPLACE PROCEDURE issue_book(
    p_ticket_number VARCHAR,
    p_inventory_number VARCHAR,
    p_expected_return_date DATE
)
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.reader WHERE ticket_number = p_ticket_number) THEN
        RAISE EXCEPTION 'Reader with ticket_number=% not found', p_ticket_number;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.book_instance WHERE inventory_number = p_inventory_number) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% not found', p_inventory_number;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.book_instance
        WHERE inventory_number = p_inventory_number
          AND status <> 'в наличии'
    ) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% is not available', p_inventory_number;
    END IF;


    IF EXISTS (
        SELECT 1
        FROM public.booking b
        WHERE b.book_id = (SELECT book_id FROM public.book_instance WHERE inventory_number = p_inventory_number)
          AND b.ticket_number <> p_ticket_number
    ) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% is reserved by another reader', p_inventory_number;
    END IF;

    INSERT INTO public.issuance (ticket_number, inventory_number, expected_return_date)
    VALUES (p_ticket_number, p_inventory_number, p_expected_return_date);

    UPDATE public.book_instance
    SET status = 'выдана'
    WHERE inventory_number = p_inventory_number;

END;
$$ LANGUAGE plpgsql;


-- ========== RETURN BOOK ==========
CREATE OR REPLACE PROCEDURE return_book(
    p_ticket_number VARCHAR,
    p_inventory_number VARCHAR,
    p_actual_return_date DATE DEFAULT current_date
)
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM public.issuance
        WHERE ticket_number = p_ticket_number
          AND inventory_number = p_inventory_number
          AND actual_return_date IS NULL
    ) THEN
        RAISE EXCEPTION 'No active issuance found for ticket_number=% and inventory_number=%', p_ticket_number, p_inventory_number;
    END IF;

    UPDATE public.issuance
    SET actual_return_date = p_actual_return_date
    WHERE ticket_number = p_ticket_number
      AND inventory_number = p_inventory_number
      AND actual_return_date IS NULL;

    UPDATE public.book_instance
    SET status = 'в наличии'
    WHERE inventory_number = p_inventory_number;
END;
$$ LANGUAGE plpgsql;


CREATE OR REPLACE VIEW issued_books_view AS
SELECT
    r.last_name || ' ' || r.first_name AS reader_full_name,
    a.last_name || ' ' || a.first_name AS author_full_name,
    b.title AS book_title,
    bi.state AS book_state,
    i.issue_datetime AS issue_date
FROM public.issuance i
         JOIN public.reader r ON i.ticket_number = r.ticket_number
         JOIN public.book_instance bi ON i.inventory_number = bi.inventory_number
         JOIN public.book b ON bi.book_id = b.id
         JOIN public.author a ON b.author_id = a.id
WHERE i.actual_return_date IS NULL;


CREATE OR REPLACE VIEW overdue_books_view AS
SELECT
    r.last_name || ' ' || r.first_name AS reader_full_name,
    a.last_name || ' ' || a.first_name AS author_full_name,
    b.title AS book_title,
    CURRENT_DATE - i.expected_return_date AS overdue_days
FROM public.issuance i
         JOIN public.reader r ON i.ticket_number = r.ticket_number
         JOIN public.book_instance bi ON i.inventory_number = bi.inventory_number
         JOIN public.book b ON bi.book_id = b.id
         JOIN public.author a ON b.author_id = a.id
WHERE i.actual_return_date IS NULL
  AND i.expected_return_date < CURRENT_DATE;


-- ========== ISSUE BOOK mod ==========
CREATE OR REPLACE PROCEDURE issue_book(
    p_ticket_number VARCHAR,
    p_inventory_number VARCHAR,
    p_expected_return_date DATE
)
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.reader WHERE ticket_number = p_ticket_number) THEN
        RAISE EXCEPTION 'Reader with ticket_number=% not found', p_ticket_number;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.book_instance WHERE inventory_number = p_inventory_number) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% not found', p_inventory_number;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.overdue_books_view
        WHERE reader_full_name = (SELECT r.last_name || ' ' || r.first_name FROM public.reader r WHERE r.ticket_number = p_ticket_number)
    ) THEN
        RAISE EXCEPTION 'Reader with ticket_number=% has overdue books', p_ticket_number;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.book_instance
        WHERE inventory_number = p_inventory_number
          AND status <> 'в наличии'
    ) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% is not available', p_inventory_number;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.booking b
        WHERE b.book_id = (SELECT book_id FROM public.book_instance WHERE inventory_number = p_inventory_number)
          AND b.ticket_number <> p_ticket_number
    ) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% is reserved by another reader', p_inventory_number;
    END IF;

    INSERT INTO public.issuance (ticket_number, inventory_number, expected_return_date)
    VALUES (p_ticket_number, p_inventory_number, p_expected_return_date);

    UPDATE public.book_instance
    SET status = 'выдана'
    WHERE inventory_number = p_inventory_number;
END;
$$ LANGUAGE plpgsql;


-- ========== BOOKING ==========
CREATE OR REPLACE PROCEDURE book_instance(
    p_ticket_number VARCHAR,
    p_book_id INT
)
AS $$
DECLARE
    v_min_state book_state;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.reader WHERE ticket_number = p_ticket_number) THEN
        RAISE EXCEPTION 'Reader with ticket_number=% not found', p_ticket_number;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.book WHERE id = p_book_id) THEN
        RAISE EXCEPTION 'Book with id=% not found', p_book_id;
    END IF;

    v_min_state := 'удовлетворительное';

    INSERT INTO public.booking (ticket_number, book_id, min_condition, booking_datetime)
    VALUES (p_ticket_number, p_book_id, v_min_state, current_timestamp);
END;
$$ LANGUAGE plpgsql;

-- ========== CANCEL BOOKING ==========
CREATE OR REPLACE PROCEDURE cancel_booking(
    p_ticket_number VARCHAR,
    p_book_id INT
)
AS $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM public.booking
        WHERE ticket_number = p_ticket_number
          AND book_id = p_book_id
    ) THEN
        RAISE EXCEPTION 'No booking found for ticket_number=% and book_id=%', p_ticket_number, p_book_id;
    END IF;

    DELETE FROM public.booking
    WHERE ticket_number = p_ticket_number
      AND book_id = p_book_id;
END;
$$ LANGUAGE plpgsql;


-- ========== ISSUE BOOK ==========
CREATE OR REPLACE PROCEDURE issue_book(
    p_ticket_number VARCHAR,
    p_inventory_number VARCHAR,
    p_expected_return_date DATE
)
AS $$
DECLARE
    v_book_id INT;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.reader WHERE ticket_number = p_ticket_number) THEN
        RAISE EXCEPTION 'Reader with ticket_number=% not found', p_ticket_number;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM public.book_instance WHERE inventory_number = p_inventory_number) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% not found', p_inventory_number;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.overdue_books_view
        WHERE reader_full_name = (SELECT r.last_name || ' ' || r.first_name FROM public.reader r WHERE r.ticket_number = p_ticket_number)
    ) THEN
        RAISE EXCEPTION 'Reader with ticket_number=% has overdue books', p_ticket_number;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM public.book_instance
        WHERE inventory_number = p_inventory_number
          AND status <> 'в наличии'
    ) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% is not available', p_inventory_number;
    END IF;

    SELECT book_id INTO v_book_id
    FROM public.book_instance
    WHERE inventory_number = p_inventory_number;

    IF EXISTS (
        SELECT 1
        FROM public.booking
        WHERE book_id = v_book_id
          AND ticket_number <> p_ticket_number
    ) THEN
        RAISE EXCEPTION 'Book instance with inventory_number=% is reserved by another reader', p_inventory_number;
    END IF;

    INSERT INTO public.issuance (ticket_number, inventory_number, expected_return_date)
    VALUES (p_ticket_number, p_inventory_number, p_expected_return_date);

    UPDATE public.book_instance
    SET status = 'выдана'
    WHERE inventory_number = p_inventory_number;
END;
$$ LANGUAGE plpgsql;


-- ========== LOCATIONS OF BOOK ==========
CREATE OR REPLACE FUNCTION get_book_locations(p_book_id INT)
    RETURNS TABLE (
                      inventory_number VARCHAR,
                      state book_state,
                      status book_status,
                      room_number INT,
                      shelf_number INT,
                      cell_number INT
                  )
AS $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.book WHERE id = p_book_id) THEN
        RAISE EXCEPTION 'Book with id=% not found', p_book_id;
    END IF;

    RETURN QUERY
        SELECT bi.inventory_number, bi.state, bi.status, bi.room_number, bi.shelf_number, bi.cell_number
        FROM public.book_instance bi
        WHERE bi.book_id = p_book_id
        ORDER BY
            CASE bi.state
                WHEN 'отличное' THEN 1
                WHEN 'хорошее' THEN 2
                WHEN 'удовлетворительное' THEN 3
                WHEN 'ветхое' THEN 4
                WHEN 'утеряна' THEN 5
                END;
END;
$$ LANGUAGE plpgsql;

-- ========== AVAILABLE BOOKS ==========
CREATE OR REPLACE VIEW available_books_view AS
SELECT
    b.id AS book_id,
    b.title AS book_title,
    a.last_name || ' ' || a.first_name AS author_full_name,
    ph.name AS publishing_house_name,
    bi.state AS book_state,
    COUNT(bi.inventory_number) AS available_count
FROM public.book_instance bi
         JOIN public.book b ON bi.book_id = b.id
         JOIN public.author a ON b.author_id = a.id
         JOIN public.publishing_house ph ON b.publishing_house_id = ph.id
         LEFT JOIN public.booking bk ON bk.book_id = b.id
WHERE bi.status = 'в наличии'
  AND (bk.booking_id IS NULL OR bk.ticket_number IS NULL)
GROUP BY b.id, b.title, a.last_name, a.first_name, ph.name, bi.state
ORDER BY b.title, bi.state;


-- ========== OVERDUE_1_YEAR ==========
CREATE OR REPLACE VIEW unreturned_over_1_year_view AS
SELECT
    r.last_name || ' ' || r.first_name AS reader_full_name,
    a.last_name || ' ' || a.first_name AS author_full_name,
    b.title AS book_title,
    bi.state AS book_state,
    i.issue_datetime AS issue_date,
    CURRENT_DATE - i.issue_datetime::date AS days_since_issue
FROM public.issuance i
         JOIN public.reader r ON i.ticket_number = r.ticket_number
         JOIN public.book_instance bi ON i.inventory_number = bi.inventory_number
         JOIN public.book b ON bi.book_id = b.id
         JOIN public.author a ON b.author_id = a.id
WHERE i.actual_return_date IS NULL
  AND i.issue_datetime <= current_date - INTERVAL '1 year';


-- ========== LOGS ==========
CREATE TABLE IF NOT EXISTS public.logs (
                                           id SERIAL PRIMARY KEY,
                                           log_datetime TIMESTAMP NOT NULL DEFAULT current_timestamp,
                                           log_context VARCHAR NOT NULL,
                                           log_content TEXT NOT NULL
);


-- ========== LOGGING TRIGGERS ==========

CREATE OR REPLACE FUNCTION log_dml_changes()
    RETURNS TRIGGER
    LANGUAGE plpgsql
AS $$
DECLARE
    v_action TEXT;
    v_content TEXT;
BEGIN
    IF TG_OP = 'INSERT' THEN
        v_action := 'INSERT';
        v_content := row_to_json(NEW)::text;
    ELSIF TG_OP = 'UPDATE' THEN
        v_action := 'UPDATE';
        v_content := 'OLD: ' || row_to_json(OLD)::text || ' -> NEW: ' || row_to_json(NEW)::text;
    ELSIF TG_OP = 'DELETE' THEN
        v_action := 'DELETE';
        v_content := row_to_json(OLD)::text;
    ELSE
        RETURN NULL;
    END IF;

    INSERT INTO public.logs (log_context, log_content)
    VALUES (TG_TABLE_NAME || ' ' || v_action, v_content);

    RETURN NULL;
END;
$$;

CREATE TRIGGER log_author_changes
    AFTER INSERT OR UPDATE OR DELETE ON public.author
    FOR EACH ROW EXECUTE FUNCTION log_dml_changes();

CREATE TRIGGER log_publishing_house_changes
    AFTER INSERT OR UPDATE OR DELETE ON public.publishing_house
    FOR EACH ROW EXECUTE FUNCTION log_dml_changes();

CREATE TRIGGER log_book_changes
    AFTER INSERT OR UPDATE OR DELETE ON public.book
    FOR EACH ROW EXECUTE FUNCTION log_dml_changes();

CREATE TRIGGER log_reader_changes
    AFTER INSERT OR UPDATE OR DELETE ON public.reader
    FOR EACH ROW EXECUTE FUNCTION log_dml_changes();

CREATE TRIGGER log_book_instance_changes
    AFTER INSERT OR UPDATE OR DELETE ON public.book_instance
    FOR EACH ROW EXECUTE FUNCTION log_dml_changes();

CREATE TRIGGER log_issuance_changes
    AFTER INSERT OR UPDATE OR DELETE ON public.issuance
    FOR EACH ROW EXECUTE FUNCTION log_dml_changes();

CREATE TRIGGER log_booking_changes
    AFTER INSERT OR UPDATE OR DELETE ON public.booking
    FOR EACH ROW EXECUTE FUNCTION log_dml_changes();



-- ========== DEMO DATA INSERTION ==========

-- Authors
INSERT INTO public.author (last_name, first_name) VALUES
                                                      ('Толстой', 'Лев'),
                                                      ('Пушкин', 'Александр'),
                                                      ('Достоевский', 'Фёдор'),
                                                      ('Булгаков', 'Михаил'),
                                                      ('Гоголь', 'Николай');

-- Publishing Houses
INSERT INTO public.publishing_house (name, city) VALUES
                                                     ('Азбука', 'Москва'),
                                                     ('Эксмо', 'Санкт-Петербург'),
                                                     ('Просвещение', 'Москва');

-- Books
INSERT INTO public.book (title, author_id, publishing_house_id, edition, publication_year, circulation) VALUES
                                                                                                            ('Война и мир', 1, 1, 'Первое', 1869, 1000),
                                                                                                            ('Преступление и наказание', 3, 2, 'Второе', 1866, 800),
                                                                                                            ('Мастер и Маргарита', 4, 2, 'Первое', 1967, 500),
                                                                                                            ('Евгений Онегин', 2, 3, 'Третье', 1833, 1200),
                                                                                                            ('Мёртвые души', 5, 1, 'Второе', 1842, 600);

-- Readers
INSERT INTO public.reader (ticket_number, last_name, first_name, birth_date, gender, registration_date) VALUES
                                                                                                            ('R001', 'Иванов', 'Иван', '1990-05-12', 'M', '2023-01-01'),
                                                                                                            ('R002', 'Петров', 'Пётр', '1985-08-20', 'M', '2023-02-15'),
                                                                                                            ('R003', 'Сидорова', 'Анна', '2000-12-30', 'F', '2023-03-10');

-- Book Instances
INSERT INTO public.book_instance (inventory_number, book_id, state, status, room_number, shelf_number, cell_number) VALUES
                                                                                                                        ('BI001', 1, 'отличное', 'в наличии', 101, 1, 1),
                                                                                                                        ('BI002', 1, 'хорошее', 'в наличии', 101, 1, 2),
                                                                                                                        ('BI003', 2, 'удовлетворительное', 'в наличии', 102, 2, 1),
                                                                                                                        ('BI004', 3, 'хорошее', 'в наличии', 103, 1, 1),
                                                                                                                        ('BI005', 4, 'отличное', 'в наличии', 104, 2, 2),
                                                                                                                        ('BI006', 5, 'ветхое', 'в наличии', 105, 3, 1);

-- Bookings
INSERT INTO public.booking (ticket_number, book_id, min_condition, booking_datetime) VALUES
    ('R002', 1, 'удовлетворительное', current_timestamp - interval '1 day');

-- Issuances
INSERT INTO public.issuance (ticket_number, inventory_number, issue_datetime, expected_return_date) VALUES
                                                                                                        ('R001', 'BI003', current_date - interval '10 day', current_date - interval '2 day'),
                                                                                                        ('R003', 'BI004', current_date - interval '5 day', current_date + interval '5 day'),
                                                                                                        ('R002', 'BI001', current_date - interval '15 day', current_date - interval '5 day'), -- overdue
                                                                                                        ('R001', 'BI002', current_date - interval '400 day', current_date - interval '390 day'); -- over 1 year

