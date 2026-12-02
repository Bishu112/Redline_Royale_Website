-- Additive, repeatable migration for account approval and contact messages.
-- Existing accounts default to active; new vendor registrations explicitly start pending.

SET @rr_users_status_sql = (
  SELECT IF(COUNT(*)=0,
    'ALTER TABLE users ADD COLUMN status ENUM(''active'',''inactive'') NOT NULL DEFAULT ''active''',
    'SELECT 1')
  FROM INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='users' AND COLUMN_NAME='status'
);
PREPARE rr_users_status_stmt FROM @rr_users_status_sql;
EXECUTE rr_users_status_stmt;
DEALLOCATE PREPARE rr_users_status_stmt;

SET @rr_vendor_status_sql = (
  SELECT IF(COUNT(*)=0,
    'ALTER TABLE vendor_profiles ADD COLUMN status ENUM(''pending'',''active'',''rejected'') NOT NULL DEFAULT ''active''',
    'SELECT 1')
  FROM INFORMATION_SCHEMA.COLUMNS
  WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='vendor_profiles' AND COLUMN_NAME='status'
);
PREPARE rr_vendor_status_stmt FROM @rr_vendor_status_sql;
EXECUTE rr_vendor_status_stmt;
DEALLOCATE PREPARE rr_vendor_status_stmt;

CREATE TABLE IF NOT EXISTS contact_messages (
  message_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(120) NOT NULL,
  email VARCHAR(190) NOT NULL,
  subject VARCHAR(180) NOT NULL,
  message TEXT NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;