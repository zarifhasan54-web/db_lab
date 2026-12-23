-- Experiment 12: session variables, stored procedures and cursors.
-- Requires library_lab.books(book_id, title, price, stock).
-- No records are inserted, updated or deleted.
USE library_lab;

SET @book_id = 1;
SET @title = NULL, @price = NULL, @stock = NULL;
SELECT title, price, stock INTO @title, @price, @stock
FROM books WHERE book_id = @book_id;
SELECT @book_id AS book_id, @title AS title, @price AS price, @stock AS stock;

-- Create each routine once. Check names first; do not replace existing routines.
-- These routines have already been created on the tested local server.
SELECT ROUTINE_NAME FROM information_schema.ROUTINES
WHERE ROUTINE_SCHEMA = 'library_lab'
AND ROUTINE_NAME IN ('e12_book_lookup', 'e12_stock_summary');

DELIMITER //
CREATE PROCEDURE e12_book_lookup(IN p_book_id INT)
BEGIN
    DECLARE v_title VARCHAR(255);
    DECLARE v_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_found BOOLEAN DEFAULT TRUE;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = FALSE;
    SELECT title, price, stock INTO v_title, v_price, v_stock
    FROM books WHERE book_id = p_book_id;
    IF v_found THEN
        SELECT p_book_id AS book_id, v_title AS title,
               v_price AS price, v_stock AS stock;
    ELSE
        SELECT p_book_id AS book_id, 'Book not found' AS message;
    END IF;
END //

CREATE PROCEDURE e12_stock_summary()
BEGIN
    DECLARE done BOOLEAN DEFAULT FALSE;
    DECLARE v_stock INT;
    DECLARE v_titles INT DEFAULT 0;
    DECLARE v_copies BIGINT DEFAULT 0;
    DECLARE cur CURSOR FOR SELECT stock FROM books ORDER BY book_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET done = TRUE;
    OPEN cur;
    read_books: LOOP
        FETCH cur INTO v_stock;
        IF done THEN LEAVE read_books; END IF;
        SET v_titles = v_titles + 1;
        SET v_copies = v_copies + COALESCE(v_stock,0);
    END LOOP;
    CLOSE cur;
    SELECT v_titles AS number_of_titles, v_copies AS total_copies;
END //
DELIMITER ;

-- Repeat these calls for verification without recreating the routines.
CALL e12_book_lookup(1);
CALL e12_book_lookup(999);
CALL e12_stock_summary();
SELECT COUNT(*) AS number_of_titles,
       COALESCE(SUM(stock),0) AS total_copies FROM books;
