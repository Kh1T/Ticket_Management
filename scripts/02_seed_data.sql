-- Ticket Management System - dummy data
-- Safe to run multiple times (existing rows are skipped).
-- Demo accounts:
--   admin / admin123
--   john  / john1234

USE ticket_db;

INSERT IGNORE INTO `user` (id, username, password_hash) VALUES
    (1, 'admin', '$2a$10$IG5362U2YimTZuUiE7trduKiKuFX1kjjtU4xNlrBQN8Hwa33JwYEG'),
    (2, 'john',  '$2a$10$k5h0G5kelxdBjvV0TrWYiORT.KhDHbVrGocheAiSXdOIZpuIE/DWu');

INSERT IGNORE INTO tickets (id, title, description, ticket_status, priority, status) VALUES
    (1, 'Login page returns 500 error', 'Users cannot log in after the latest deployment.', 'OPEN', 'HIGH', 1),
    (2, 'Password reset email not received', 'Customer reports that the reset email never arrives.', 'IN_PROGRESS', 'MEDIUM', 1),
    (3, 'Typo on dashboard header', 'The dashboard title says "Tikit" instead of "Ticket".', 'OPEN', 'LOW', 1),
    (4, 'Slow ticket list loading', 'Ticket list takes more than 10 seconds to load with 500 rows.', 'IN_PROGRESS', 'HIGH', 1),
    (5, 'Export to CSV fails', 'Clicking export returns an empty file.', 'OPEN', 'MEDIUM', 1),
    (6, 'Cannot update ticket priority', 'Changing priority from LOW to HIGH does not save.', 'CLOSED', 'MEDIUM', 1),
    (7, 'Add dark mode', 'Request to add a dark theme to the web interface.', 'OPEN', 'LOW', 1),
    (8, 'Duplicate notification emails', 'Each new ticket sends two identical emails.', 'CLOSED', 'HIGH', 1);
