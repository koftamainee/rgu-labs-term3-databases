-- ========== DEMONSTRATION OF TASKS ==========

-- Task 1: Authors
SELECT * FROM get_all_authors();

SELECT add_author('Чехов', 'Антон') AS new_author_id;
SELECT * FROM get_all_authors();

CALL update_author(1, 'Толстой', 'Лев Николаевич');
SELECT * FROM get_author_by_id(1);


CALL delete_author(6);
SELECT * FROM get_all_authors();

-- Task 2: Publishing Houses
SELECT * FROM get_all_publishing_houses();

SELECT add_publishing_house('АСТ', 'Москва') AS new_ph_id;
SELECT * FROM get_all_publishing_houses();

CALL update_publishing_house(1, 'Азбука', 'Санкт-Петербург');
SELECT * FROM get_publishing_house_by_id(1);

CALL delete_publishing_house(4);
SELECT * FROM get_all_publishing_houses();


-- Task 3: Books
SELECT * FROM get_all_books();

SELECT add_book('Анна Каренина', 1, 1, 'Первое', 1877, 900) AS new_book_id;
SELECT * FROM get_all_books();

CALL update_book(1, 'Война и мир', 1, 1, 'Второе', 1870, 1200);
SELECT * FROM get_book_by_id(1);

CALL delete_book(6);
SELECT * FROM get_all_books();


-- Task 4: Readers
SELECT * FROM get_all_readers();

SELECT add_reader('R004', 'Новиков', 'Сергей', '1995-03-05', 'M');
SELECT * FROM get_reader_by_ticket('R004');

CALL update_reader('R001', 'Иванов', 'Иван Иванович', '1990-05-12', 'M', '2023-01-01');
SELECT * FROM get_reader_by_ticket('R001');

CALL delete_reader('R004');
SELECT * FROM get_all_readers();


-- Task 5: Book Instances
SELECT * FROM get_all_book_instances();

CALL add_book_instance('BI007', 2, 'хорошее');
SELECT * FROM get_book_instance_by_inventory('BI007');

CALL update_book_instance('BI002', 1, 'отличное', 'в наличии', 101, 1, 2);
SELECT * FROM get_book_instance_by_inventory('BI002');

-- Delete a book instance without issuance or booking
CALL delete_book_instance('BI007');
SELECT * FROM get_all_book_instances();


-- Task 6: Issue Book
CALL issue_book('R003', 'BI003', (current_date + interval '7 day')::DATE);
SELECT * FROM issued_books_view;

-- Task 7: Return Book
CALL return_book('R002', 'BI001');
SELECT * FROM issued_books_view;


-- Task 8: Issued books view
SELECT * FROM issued_books_view;

-- Task 9: Overdue books view
SELECT * FROM overdue_books_view;


-- Task 10: Issue book blocked if reader has overdue
DO $$
    BEGIN
        BEGIN
            CALL issue_book('R001', 'BI003', current_date + interval '7 day');
        EXCEPTION WHEN OTHERS THEN
        -- blocked, do nothing
        END;
    END $$;
SELECT * FROM issued_books_view;


-- Task 11: Book instance (booking)
CALL book_instance('R002', 1);
SELECT * FROM public.booking WHERE ticket_number = 'R002';

-- Task 12: Cancel booking
CALL cancel_booking('R002', 1);
SELECT * FROM public.booking WHERE ticket_number = 'R002';


-- Task 13: Issue book blocked if reserved by another
CALL book_instance('R002', 1); -- R002 reserves BI001
DO $$
    BEGIN
        BEGIN
            CALL issue_book('R004', 'BI001', current_date + interval '7 day');
        EXCEPTION WHEN OTHERS THEN
        -- blocked, do nothing
        END;
    END $$;
SELECT * FROM issued_books_view;


-- Task 14: Locations of book
SELECT * FROM get_book_locations(1);

-- Task 15: Available books view
SELECT * FROM available_books_view;

-- Task 16: Unreturned over 1 year
SELECT * FROM unreturned_over_1_year_view;

-- Task 17: Logs table
SELECT * FROM public.logs LIMIT 10;

-- Task 18: Logging triggers demo
UPDATE public.author SET first_name = 'Александр' WHERE id = 2;
SELECT * FROM public.logs WHERE log_context LIKE 'author%';



BEGIN;

-- ==================== DISABLE FK CHECKS ====================
SET session_replication_role = 'replica';

-- ==================== DROP TRIGGERS ====================
DO $$
    DECLARE
        r RECORD;
    BEGIN
        FOR r IN
            SELECT trigger_name, event_object_table
            FROM information_schema.triggers
            WHERE trigger_schema = 'public'
            LOOP
                EXECUTE format('DROP TRIGGER IF EXISTS %I ON public.%I CASCADE;', r.trigger_name, r.event_object_table);
            END LOOP;
    END $$;

-- ==================== DROP VIEWS ====================
DO $$
    DECLARE
        r RECORD;
    BEGIN
        FOR r IN
            SELECT table_name
            FROM information_schema.views
            WHERE table_schema = 'public'
            LOOP
                EXECUTE format('DROP VIEW IF EXISTS public.%I CASCADE;', r.table_name);
            END LOOP;
    END $$;

-- ==================== DROP FUNCTIONS ====================
DO $$
    DECLARE
        r RECORD;
    BEGIN
        FOR r IN
            SELECT routine_name, routine_type
            FROM information_schema.routines
            WHERE routine_schema = 'public'
            LOOP
                IF r.routine_type = 'FUNCTION' THEN
                    EXECUTE format('DROP FUNCTION IF EXISTS public.%I CASCADE;', r.routine_name);
                ELSIF r.routine_type = 'PROCEDURE' THEN
                    EXECUTE format('DROP PROCEDURE IF EXISTS public.%I CASCADE;', r.routine_name);
                END IF;
            END LOOP;
    END $$;

-- ==================== DROP TABLES ====================
DO $$
    DECLARE
        r RECORD;
    BEGIN
        FOR r IN
            SELECT table_name
            FROM information_schema.tables
            WHERE table_schema = 'public'
              AND table_type = 'BASE TABLE'
            LOOP
                EXECUTE format('DROP TABLE IF EXISTS public.%I CASCADE;', r.table_name);
            END LOOP;
    END $$;

-- ==================== ENABLE FK CHECKS ====================
SET session_replication_role = 'origin';

COMMIT;
