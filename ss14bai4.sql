use ss13;
DROP PROCEDURE IF EXISTS SecurePayment;
DELIMITER //
CREATE PROCEDURE SecurePayment(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_status VARCHAR(255)
)
BEGIN
    DECLARE v_current_balance DECIMAL(18,2);
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_status = 'Lỗi hệ thống: Giao dịch đã được hoàn tác an toàn.';
    END;
    START TRANSACTION;
    IF p_amount <= 0 THEN
        SET p_status = 'Lỗi: Số tiền thanh toán phải lớn hơn 0.';
        ROLLBACK;
    ELSE
        SELECT balance INTO v_current_balance FROM Wallets WHERE patient_id = p_patient_id;
        IF v_current_balance < p_amount THEN
            SET p_status = 'Lỗi: Số dư ví không đủ để thanh toán.';
            ROLLBACK;
        ELSE
        
            UPDATE Wallets SET balance = balance - p_amount WHERE patient_id = p_patient_id;
            UPDATE Patient_Invoices SET total_due = total_due - p_amount WHERE patient_id = p_patient_id;

            SET p_status = 'Thanh toán thành công. Cảm ơn quý khách!';
            COMMIT;
        END IF;
    END IF;
END //

DELIMITER ;
SET @msg1 = '';
CALL SecurePayment(1, 50000, @msg1);
SELECT @msg1 AS 'Ket_Qua_1';

SET @msg2 = '';
CALL SecurePayment(1, 10000000000, @msg2);
SELECT @msg2 AS 'Ket_Qua_2';

SET @msg3 = '';
CALL SecurePayment(1, -50000, @msg3);
SELECT @msg3 AS 'Ket_Qua_3';