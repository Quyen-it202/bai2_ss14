create database bai2_ss14;
use bai2_ss14;


CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);


CREATE TABLE Beds (
    bed_id INT PRIMARY KEY,
    dept_id INT NOT NULL,
    patient_id INT DEFAULT NULL, -- NULL nghĩa là giường trống
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);


INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');


INSERT INTO Departments (dept_id, dept_name) VALUES
(1, 'Khoa Ngoai'),
(2, 'Khoa Noi'),
(3, 'Khoa ICU');


INSERT INTO Beds (bed_id, dept_id, patient_id) VALUES
(101, 1, 1),    -- Bệnh nhân 1 đang nằm giường 101 Khoa Ngoại
(201, 2, NULL), -- Giường 201 Khoa Nội đang trống
(301, 3, 2);    -- Bệnh nhân 2 đang nằm ICU


DELIMITER //
CREATE PROCEDURE TransferBed(p_patient_id int, p_new_bed_id int)
begin

	update Beds set patient_id = NULL WHERE patient_id = p_patient_id;
	update Beds set	patient_id	= p_patient_id where bed_id = p_new_bed_id;
	
end //
DELIMITER ;

call TransferBed(1, 201);

-- Vi phạm tính Consistency (tính nhất quán), vì dữ liệu rơi vào trạng thái không hợp lệ: bệnh nhân không thuộc giường nào, phá vỡ ràng buộc bệnh nhân nào cũng phải có giường
drop procedure TransferBed;


DELIMITER //
CREATE PROCEDURE TransferBed(p_patient_id int, p_new_bed_id int)
begin
    declare exit handler for sqlexception
    begin
		rollback;
        signal sqlstate '45000' set message_text = 'Lỗi : chuyển giường thất bai';
	end;
    
    start transaction;
    if exists( select 1 from Beds where bed_id = p_new_bed_id and patient_id is not null)
        then signal sqlstate '45000' set message_text = 'Lỗi: giường đã có người';
	end if;
    
	update Beds set patient_id = NULL WHERE patient_id = p_patient_id;
	update Beds set	patient_id	= p_patient_id where bed_id = p_new_bed_id;
	commit;
end //
DELIMITER ;
call TransferBed(1, 101);
