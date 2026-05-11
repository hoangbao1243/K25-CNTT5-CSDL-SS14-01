CREATE DATABASE HospitalDB;
USE HospitalDB;

CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    patient_name VARCHAR(100),
    balance DECIMAL(18,2)
);
CREATE TABLE Patient_Invoices (
    invoice_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT,
    total_due DECIMAL(18,2)
);
INSERT INTO Wallets(patient_id, patient_name, balance)
VALUES
(1, 'Nguyen Van A', 5000000),
(2, 'Tran Thi B', 3000000);
INSERT INTO Patient_Invoices(patient_id, total_due)
VALUES
(1, 2000000),
(2, 1500000);
DELIMITER //
CREATE PROCEDURE PayHospitalFee_Old(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2)
)
BEGIN

    UPDATE Wallets
    SET balance = balance - p_amount
    WHERE patient_id = p_patient_id;

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Loi: He thong gap su co mang dot ngot!';

    UPDATE Patient_Invoices
    SET total_due = total_due - p_amount
    WHERE patient_id = p_patient_id;

END //
DELIMITER ;
CALL PayHospitalFee_Old(1, 500000);
SELECT * FROM Wallets;
SELECT * FROM Patient_Invoices;
DROP PROCEDURE IF EXISTS PayHospitalFee;
DELIMITER //
CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2)
)
BEGIN

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;

    UPDATE Wallets
    SET balance = balance - p_amount
    WHERE patient_id = p_patient_id;

    SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'Loi: He thong gap su co mang dot ngot!';
    UPDATE Patient_Invoices
    SET total_due = total_due - p_amount
    WHERE patient_id = p_patient_id;
    COMMIT;
END //
DELIMITER ;
CALL PayHospitalFee(1, 500000);
SELECT * FROM Wallets;
SELECT * FROM Patient_Invoices;