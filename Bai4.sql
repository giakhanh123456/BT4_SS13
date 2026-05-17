DELIMITER //
CREATE TRIGGER PreventDoubleBookingInsert
BEFORE INSERT ON Appointments
FOR EACH ROW
BEGIN
    DECLARE Duplicate_Appointment INT DEFAULT 0;

    SELECT COUNT(*) INTO Duplicate_Appointment
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id 
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled';

    IF Duplicate_Appointment > 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //

DELIMITER ;

DELIMITER //
create trigger PreventDoubleBookingUpdate
BEFORE UPDATE ON Appointments
FOR EACH ROW
BEGIN
	DECLARE Duplicate_Appointment INT DEFAULT 0;

    SELECT COUNT(*) INTO Duplicate_Appointment
    FROM Appointments
    WHERE doctor_id = NEW.doctor_id 
      AND appointment_date = NEW.appointment_date
      AND status <> 'Cancelled'
      AND appointment_id <> NEW.appointment_id;

    IF Duplicate_Appointment > 0 THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Lỗi: Bác sĩ đã có lịch hẹn vào khung giờ này';
    END IF;
END //
DELIMITER ;

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) 
VALUES (201, 1, 101, '2026-06-15 14:00:00', 'Pending');

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) 
VALUES (202, 2, 101, '2026-06-10 08:30:00', 'Pending');

INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) 
VALUES (203, 3, 101, '2026-05-02 10:00:00', 'Pending');

UPDATE Appointments 
SET status = 'Completed' 
WHERE appointment_id = 104;