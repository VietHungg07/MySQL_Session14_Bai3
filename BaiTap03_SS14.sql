USE session14_bt;

DELIMITER //
CREATE PROCEDURE DispenseMedicine(
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    OUT p_message VARCHAR(100)
)
BEGIN
    DECLARE v_stock INT;
    DECLARE v_price DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Loi: So luong ton kho khong du';
    END;
    START TRANSACTION;
    -- Lấy tồn kho và giá thuốc
    SELECT stock, price
    INTO v_stock, v_price
    FROM Medicines
    WHERE medicine_id = p_medicine_id;
    -- Kiểm tra tồn kho
    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000';
    END IF;
    -- Trừ kho
    UPDATE Medicines
    SET stock = stock - p_quantity
    WHERE medicine_id = p_medicine_id;
    -- Cộng công nợ
    UPDATE Patient_Invoices
    SET total_due = total_due + (p_quantity * v_price)
    WHERE patient_id = p_patient_id;

    COMMIT;

    SET p_message = 'Da cap phat thanh cong';

END //

DELIMITER ;
-- test
CALL DispenseMedicine(1, 1, 10, @msg);
SELECT @msg;

CALL DispenseMedicine(1, 2, 10, @msg);
SELECT @msg;