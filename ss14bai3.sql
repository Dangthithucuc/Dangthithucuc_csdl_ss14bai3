
DROP PROCEDURE IF EXISTS IssueMedicine;

DELIMITER //

CREATE PROCEDURE IssueMedicine(
    IN p_patient_id INT, 
    IN p_medicine_id INT, 
    IN p_quantity INT,
    OUT p_status_message VARCHAR(255) 
)
BEGIN
    DECLARE v_stock_quantity INT;
    DECLARE v_unit_price DECIMAL(18,2);
    
   
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status_message = 'Lỗi: Hệ thống gặp sự cố không mong muốn.';
    END;

    START TRANSACTION;

   
    SELECT stock_quantity, unit_price INTO v_stock_quantity, v_unit_price 
    FROM Medicines WHERE medicine_id = p_medicine_id;

   
    IF v_stock_quantity < p_quantity THEN
        SET p_status_message = 'Lỗi: Số lượng tồn kho không đủ';
        ROLLBACK;
    ELSE
       
        UPDATE Medicines 
        SET stock_quantity = stock_quantity - p_quantity 
        WHERE medicine_id = p_medicine_id;

      
        UPDATE Patient_Invoices 
        SET total_due = total_due + (p_quantity * v_unit_price) 
        WHERE patient_id = p_patient_id;

        SET p_status_message = 'Đã cấp phát thành công';
        COMMIT;
    END IF;
END //

DELIMITER ;
SET @message = '';
CALL IssueMedicine(1, 101, 10, @message);
SELECT @message AS 'Status';

SET @message = '';
CALL IssueMedicine(1, 101, 100, @message);
SELECT @message AS 'Status'; 