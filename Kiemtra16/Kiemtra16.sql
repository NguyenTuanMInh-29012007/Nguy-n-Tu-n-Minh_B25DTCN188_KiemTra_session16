CREATE DATABASE CarRentalManagement;
USE CarRentalManagement;

-- bảng Vehicles
CREATE TABLE Vehicles(
	vehicle_id VARCHAR(10) PRIMARY KEY,
    Vehicles_name VARCHAR(255) NOT NULL,
    Vehicles_type VARCHAR(50) NOT NULL,
    daily_rate INT CHECK(daily_rate > 0) NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'Avaiable'
);

-- bảng Clients
CREATE TABLE Clients(
	client_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    citizen_id VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    register_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- bảng Rentals
CREATE TABLE Rentals(
	rental_id VARCHAR(10) PRIMARY KEY,
    client_id VARCHAR(10) ,
    foreign key(client_id) references Clients(client_id),
    vehicle_id VARCHAR(10),
    foreign key(vehicle_id) references Vehicles(vehicle_id),
    start_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    expected_return_date DATETIME NOT NULL,
    total_amount DECIMAL(18,2) CHECK(total_amount >= 0) NOT NULL,
    `status` VARCHAR(20) DEFAULT 'Active'
);


-- bảng Payments
CREATE TABLE Payments(
	payment_id VARCHAR(10) PRIMARY KEY,
    rental_id VARCHAR(10),
    foreign key(rental_id) references Rentals(rental_id),
    payment_date DATE NOT NULL,
    amount DECIMAL(18,2) CHECK(amount>0) NOT NULL,
    method VARCHAR(10) NOT NULL
);

-- bảng Maintenance_Logs
CREATE TABLE Maintenance_Logs(
	log_id INT PRIMARY KEY auto_increment,
    vehicle_id VARCHAR(10),
    foreign key(vehicle_id) references Vehicles(vehicle_id),
    `description` VARCHAR(255),
    maintenance_date DATE NOT NULL,
    cost DECIMAL(18,2) CHECK(cost >= 0) DEFAULT 0
);


INSERT INTO Vehicles(vehicle_id, Vehicles_name, Vehicles_type, daily_rate, `status`)
VALUES
('V001', 'Toyota Vios', 'Sedan', 700000, 'Available'),
('V002', 'Hyundai Tucson', 'SUV', 1200000, 'Rented'),
('V003', 'Ford Transit', 'Van', 1800000, 'Available'),
('V004', 'Mazda CX5', 'SUV', 1300000, 'Maintenance'),
('V005', 'Kia Morning', 'Hatchback', 500000,'Available');

INSERT INTO Clients(client_id, full_name, citizen_id, phone_number, register_date)
VALUES
('C001', 'Nguyen Van An', '001199900001', '0901112223', '2024-01-15'),
('C002', 'Tran Thi Bich', '001198800002', '0988877766', '2024-06-20'),
('C003', 'Le Hoang Nam', '001200000003', '0903334445', '2025-03-10'),
('C004', 'Nguyen Minh Duc', '001199500004', '0355556667', '2023-12-05'),
('C005', 'Pham Thu Ha', '001200100005', '0779998881', '2026-01-01');

INSERT INTO Rentals(rental_id, client_id, vehicle_id, start_date, expected_return_date, total_amount, `status`)
VALUES 
('R001', 'C001', 'V002', '2025-01-10', '2025-01-15', 6000000, 'Active'),
('R002', 'C002', 'V001', '2025-02-05', '2025-02-08', 2100000, 'Completed'),
('R003', 'C003', 'V003', '2025-03-12', '2025-03-12', 5400000, 'Completed'),
('R004', 'C004', 'V005', '2024-12-20', '2024-12-22', 1000000, 'Completed'),
('R005', 'C005', 'V004', '2026-01-05', '2026-01-10', 6500000, 'Cancelled');

INSERT INTO Payments(payment_id, rental_id, payment_date, amount, method)
VALUES 
('P001', 'R002', '2025-02-08', 2100000, 'Cash'),
('P002', 'R003', '2025-03-15', 5400000, 'Transfer'),
('P003', 'R004', '2024-12-22', 1000000, 'Card'),
('P004', 'R001', '2025-01-10', 3000000, 'Transfer'),
('P005', 'R005', '2025-01-05', 2000000, 'Cash');

INSERT INTO Maintenance_Logs(log_id, vehicle_id, `description`, maintenance_date, cost)
VALUES
(1, 'V004', 'Bao duong dong co', '2025-12-01', 1500000),
(2, 'V001', 'Thay dau may', '2023-11-15', 300000),
(3, 'V003', 'Kiem tra phanh', '2024-05-20', 700000),
(4, 'V004', 'Ve sinh noi that', '2023-10-10', 200000),
(5, 'V002', 'Sua xdieu hoa', '2025-11-05', 900000);


-- Cau UPDATE: tăng giá thue theo ngày lên 10% các loại 'SUV'
UPDATE Vehicles
SET daily_rate = daily_rate * 1.1
WHERE Vehicles_type = 'SUV';

-- Câu DELETE : xóa các nhật ký bảo trì có chi phí dưới 500000 VNĐ và thực hiện trước ngày '2024-01-01'
DELETE FROM Maintenance_Logs
WHERE cost < 500000 AND maintenance_date < '2024-01-01';


-- Phần 2
-- Câu 1:Liệt kê danh sách các đơn thuê có ngày thuê trong quý 1 năm 2025.
-- Gợi ý: quý 1 năm 2025 tính từ '2025-01-01' đến '2025-03-31'.
SELECT * FROM Rentals
WHERE start_date BETWEEN '2025-01-01' AND '2025-03-31';

-- Câu 2: láya thông tin khách hàng : họ tên, phone 
-- Tên bắt đầu bằng chữ 'Nguyen'và Ngày đăng ký trước năm 2025.
SELECT full_name, phone_number
FROM Clients
WHERE full_name LIKE 'Nguyen%' AND YEAR(register_date) < 2025;

-- Câu 3: Sắp xếp danh sách hóa đơn Payments theo số tiền giảm dần, bỏ qua 2 bản ghi đầu tiên và lấy 4 bản ghi tiếp theo
SELECT * FROM Payments
ORDER BY amount DESC
LIMIT 4
OFFSET 2;


-- Phần 3
-- Câu 1: Sử dụng LEFT JOIN hiển thị danh sách tất cả các xe và thông tin đơn thuê nếu có: Tên xe, loại xe, ngày thuê, tổng tiền
SELECT v.Vehicles_name, v.Vehicles_type, r.start_date, r.total_amount
FROM Vehicles v
LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id;

-- Câu 2: Thống kê tổng số tiền đã thanh toán cho từng khách hàng.
-- Chỉ hiển thị những khách hàng có tổng chi trả > 20000000 VNĐ.
SELECT c.full_name, p.amount
FROM Clients c
JOIN Rentals r ON r.client_id = c.client_id
JOIN Payments p ON p.rental_id = r.rental_id
WHERE p.amount > 20000000;

-- Câu 3: Tìm loại xe được khách hàng thuê nhiều nhất Gồm: loại xe, số lượt thuê
SELECT v.Vehicles_type, COUNT(r.vehicle_id)
FROM Vehicles v
JOIN Rentals r ON v.vehicle_id = r.vehicle_id
GROUP BY v.Vehicles_type;

-- Phần 4: INDEX và VIEW
-- Câu 1: Tạo Composite Index tên idx_rental_dates trên bảng Rentals cho hai cột: start_date , expected_return_date
CREATE INDEX idx_rental_dates ON Rentals(start_date, expected_return_date);

-- Câu 2: Tạo View tên vw_vehicle_status_summary hiển thị: Tên xe, Loại xe, Tổng số lần đã được thuê, Tổng doanh thu mà xe đó mang lại
CREATE VIEW vw_vehicle_status_summary AS (
	SELECT v.Vehicles_name, v.Vehicles_type, COUNT(r.vehicle_id) as 'Tổng số lần được thuê', SUM(p.amount) as 'Tổng doanh thu'
    FROM Vehicles v
    LEFT JOIN Rentals r ON v.vehicle_id = r.vehicle_id
    LEFT JOIN Payments p ON p.rental_id = r.rental_id
    GROUP BY v.Vehicles_name, v.Vehicles_type
);

SELECT * FROM vw_vehicle_status_summary;


-- Phần 5: Trigger
-- Câu 1:Khi một bản ghi thanh toán mới được thêm vào bảng Payments, tự động:
-- Cập nhật trạng thái đơn thuê tương ứng trong bảng Rentals thành 'Completed'.
-- Cập nhật trạng thái xe tương ứng trong bảng Vehicles thành 'Available'.

DELIMITER //
CREATE TRIGGER trg_after_payment_insert
AFTER INSERT ON Payments
FOR EACH ROW
BEGIN 
	UPDATE Rentals 
    SET `status` = 'Completed'
    WHERE rental_id = NEW.rental_id;
    
    UPDATE Vehicles
    SET `status` = 'Available'
    WHERE vehicle_id = (SELECT vehicle_id FROM Rentals WHERE rental_id = NEW.rental_id);
END //
DELIMITER ;


-- Câu 2: Ngăn chặn việc xóa khách hàng nếu khách hàng đó đang có đơn thuê chưa hoàn tất.
-- Điều kiện chặn:
-- Khách hàng có đơn thuê Rentals.status = 'Active'.
-- Nếu vi phạm, dùng SIGNAL SQLSTATE '45000' với thông báo lỗi tùy ý.
DELIMITER //
CREATE TRIGGER trg_prevent_delete_active_client
BEFORE DELETE ON Rentals
FOR EACH ROW
BEGIN 
	IF OLD.status = 'Active' THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Lỗi không thể xóa đơn thuê có trạng thái đang hoạt động';
	END IF;
END //
DELIMITER ;


-- Phần 6
-- câu 1:
DELIMITER //
CREATE PROCEDURE sp_get_vehicle_availability(
	IN p_vehicle_id VARCHAR(10),
    OUT p_message VARCHAR(50)
)
BEGIN
	DECLARE v_status_vehicles VARCHAR(20);
    
    SELECT status INTO v_status_vehicles
    FROM Vehicles
    WHERE vehicle_id = p_vehicle_id;
    
    IF NOT EXISTS (
		SELECT 1
        FROM Vehicles
        WHERE vehicle_id = p_vehicle_id
    ) THEN 
		SET p_message = 'Vehicle not found';
    ELSE
		IF v_status_vehicles = 'Active' THEN
			SET p_message = 'Xe đang "Busy"';
		ELSE 
			SET p_message = 'READY GO...';
		END IF;
	END IF;
    
END //
DELIMITER ;

-- khong tồn tại
CALL sp_get_vehicle_availability('V006', @message);
SELECT @message;

-- ready go...
CALL sp_get_vehicle_availability('V002', @message);
SELECT @message;

-- xe bận
CALL sp_get_vehicle_availability('V001', @message);
SELECT @message;


-- Phần 6
-- câu 1:
DELIMITER //
CREATE PROCEDURE sp_create_rental_transaction (
	IN p_client_id VARCHAR(10),
	IN p_vehicle_id VARCHAR(10),
    IN p_rental_days INT,
    OUT p_message VARCHAR(50)
)
BEGIN
	DECLARE v_status_vehicle VARCHAR(20);
    DECLARE v_total_amount DECIMAL(18,2);
    DECLARE v_dailyRate INT;
    
    SELECT `status` INTO v_status_vehicle
    FROM Vehicles
    WHERE vehicle_id = p_vehicle_id;

	SELECT total_amount INTO v_total_amount
    FROM Rentals 
    WHERE client_id = p_client_id AND vehicle_id = p_vehicle_id;
    
    SELECT daily_rate INTO v_dailyRate
    FROM vehicles
    WHERE vehicle_id = p_vehicle_id;
    
	START TRANSACTION;
    -- ngày > 0
    IF p_rental_days > 0 THEN 
		SET p_message = 'Success';
	END IF;
    
    -- khách hàng có tồn tại hay không
    IF EXISTS (
		SELECT 1
        FROM Clients
        WHERE client_id = p_client_id
    ) THEN 
		SET p_message = 'Success';
	ELSE 
		SET p_message = 'Client not found';
	END IF;
    
    -- kiểm tra xe có tồn tại hay không
	IF EXISTS (
		SELECT 1
        FROM Vehicles
        WHERE vehicle_id = p_vehicle_id
    ) THEN 
		SET p_message = 'Success';
	ELSE 
		SET p_message = 'Vehicle not found';
	END IF;
    
    -- kiểm tra xe có trạng thái 'Available' không
    IF v_status_vehicle <> 'Available' THEN
		SET p_message = 'Vehicle not available';
	END IF;
    
    -- Tính tổng tiền 
    SET v_total_amount = p_rental_days * v_dailyRate;
    
    
    COMMIT;
    
END //
DELIMITER ;


SELECT * FROM Vehicles;
SELECT * FROM Clients;
SELECT * FROM Rentals;
SELECT * FROM Payments;
SELECT * FROM Maintenance_Logs;