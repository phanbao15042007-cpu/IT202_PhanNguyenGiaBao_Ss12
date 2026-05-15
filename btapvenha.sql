CREATE DATABASE IF NOT EXISTS mini_social_network;
USE mini_social_network;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    is_deleted BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE likes (
    like_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE,
    UNIQUE(user_id, post_id)
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ON DELETE CASCADE
);

CREATE TABLE friends (
    user_id_1 INT NOT NULL,
    user_id_2 INT NOT NULL,
    status ENUM('pending', 'accepted', 'blocked') DEFAULT 'pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id_1, user_id_2),
    FOREIGN KEY (user_id_1) REFERENCES users(user_id) ON DELETE CASCADE,
    FOREIGN KEY (user_id_2) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE INDEX idx_posts_created_at ON posts(created_at);

CREATE OR REPLACE VIEW view_user_info AS
SELECT 
    user_id, 
    username, 
    email, 
    created_at
FROM users;

CREATE OR REPLACE VIEW view_post_statistics AS
SELECT 
    p.post_id,
    p.content,
    u.username AS author,
    COUNT(DISTINCT l.like_id) AS total_likes,
    COUNT(DISTINCT c.comment_id) AS total_comments,
    p.created_at
FROM posts p
JOIN users u ON p.user_id = u.user_id
LEFT JOIN likes l ON p.post_id = l.post_id
LEFT JOIN comments c ON p.post_id = c.post_id
WHERE p.is_deleted = FALSE
GROUP BY 
    p.post_id, 
    p.content, 
    u.username, 
    p.created_at;

DELIMITER //

CREATE PROCEDURE sp_add_user(
    IN p_username VARCHAR(50),
    IN p_password VARCHAR(255),
    IN p_email VARCHAR(100)
)
BEGIN
    IF EXISTS (SELECT 1 FROM users WHERE email = p_email) THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Email đã được sử dụng';
    ELSE
        INSERT INTO users (username, password, email)
        VALUES (p_username, p_password, p_email);
    END IF;
END //

CREATE PROCEDURE sp_create_post(
    IN p_user_id INT,
    IN p_content TEXT,
    OUT p_new_post_id INT
)
BEGIN
    INSERT INTO posts (user_id, content) 
    VALUES (p_user_id, p_content);
    
    SET p_new_post_id = LAST_INSERT_ID();
END //

CREATE PROCEDURE sp_get_friends(
    IN p_user_id INT,
    IN p_limit INT,
    IN p_offset INT
)
BEGIN
    SELECT 
        u.user_id, 
        u.username, 
        u.email,
        f.created_at AS friendship_date
    FROM friends f
    JOIN users u ON (u.user_id = f.user_id_1 OR u.user_id = f.user_id_2) AND u.user_id != p_user_id
    WHERE (f.user_id_1 = p_user_id OR f.user_id_2 = p_user_id)
      AND f.status = 'accepted'
    LIMIT p_limit OFFSET p_offset;
END //

DELIMITER ;

INSERT INTO users (username, email, password) VALUES
('nguyenvana', 'vana@gmail.com', 'hashed_pass_123'),
('tranthib', 'thib@gmail.com', 'hashed_pass_456'),
('lethic', 'thic@gmail.com', 'hashed_pass_789'),
('phamvand', 'vand@gmail.com', 'hashed_pass_012');

INSERT INTO posts (user_id, content, is_deleted) VALUES
(1, 'Hôm nay thời tiết đẹp quá!', FALSE),
(2, 'Vừa học xong một khóa học SQL rất hay.', FALSE),
(1, 'Đang tìm hiểu về Data Analysis.', FALSE),
(3, 'Bài viết này sẽ bị xóa.', TRUE); 

INSERT INTO likes (user_id, post_id) VALUES
(2, 1),
(3, 1),
(1, 2);

INSERT INTO comments (user_id, post_id, content) VALUES
(2, 1, 'Đồng ý luôn!'),
(3, 2, 'Share tài liệu với nhé bạn'),
(1, 2, 'Giỏi quá!');

INSERT INTO friends (user_id_1, user_id_2, status) VALUES
(1, 2, 'accepted'), 
(1, 3, 'accepted'), 
(2, 4, 'pending');