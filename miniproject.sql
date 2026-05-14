CREATE DATABASE social_network;
USE social_network;

-- Chức năng 1: Hiển thị hồ sơ người dùng an toàn
CREATE VIEW view_user_info AS
SELECT user_id, username, email, created_at
FROM Users;

-- Chức năng 2: Báo cáo thống kê tương tác
CREATE VIEW view_post_statistics AS
SELECT p.post_id, u.username, p.content, p.created_at,
       COUNT(DISTINCT l.like_id) AS total_likes,
       COUNT(DISTINCT c.comment_id) AS total_comments
FROM Posts p
JOIN Users u ON p.user_id = u.user_id
LEFT JOIN Likes l ON p.post_id = l.post_id
LEFT JOIN Comments c ON p.post_id = c.post_id
WHERE p.is_deleted = FALSE
GROUP BY p.post_id, u.username, p.content, p.created_at;

-- Chức năng 3: Xử lý đăng ký tài khoản
DELIMITER //
CREATE PROCEDURE sp_add_user(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(100),
    IN p_email VARCHAR(100)
)
BEGIN
    IF EXISTS (SELECT 1 FROM Users WHERE email = p_email) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Email đã được sử dụng';
    ELSE
        INSERT INTO Users(username, password, email)
        VALUES (p_username, p_password, p_email);
    END IF;
END //
DELIMITER ;

-- Chức năng 4: Đăng bài viết và lấy mã định danh
DELIMITER //
CREATE PROCEDURE sp_create_post(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_new_post_id INT
)
BEGIN
    INSERT INTO Posts(user_id, content) VALUES (p_user_id, p_content);
    SET p_new_post_id = LAST_INSERT_ID();
END //
DELIMITER ;

-- Chức năng 5: Danh sách bạn bè phân trang
DELIMITER //
CREATE PROCEDURE sp_get_friends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT u.user_id, u.username, u.email, f.created_at
    FROM Friends f
    JOIN Users u ON f.friend_id = u.user_id
    WHERE f.user_id = p_user_id AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //
DELIMITER ;