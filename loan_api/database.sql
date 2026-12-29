CREATE TABLE users (
  uid INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  role VARCHAR(20) NOT NULL DEFAULT 'student' -- student, attendant or admin
);

-- one row for each logged in user, a session is valid for 24 hours
CREATE TABLE sessions (
  token VARCHAR(64) PRIMARY KEY,
  uid INT NOT NULL,
  expires_at DATETIME NOT NULL,
  FOREIGN KEY (uid) REFERENCES users(uid)
);

CREATE TABLE captchas (
  id VARCHAR(32) PRIMARY KEY,
  answer INT NOT NULL,
  expires_at DATETIME NOT NULL
);

-- codes sent by email to verify that the email address exists
CREATE TABLE email_codes (
  email VARCHAR(150) PRIMARY KEY,
  code VARCHAR(6) NOT NULL,
  attempts INT NOT NULL DEFAULT 0,
  expires_at DATETIME NOT NULL
);

CREATE TABLE categories (
  cid INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
);

-- capacity is the maximum number of units that can be placed in the lab
CREATE TABLE labs (
  lid INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  capacity INT NOT NULL
);

-- uid is the attendant that manages the equipment
CREATE TABLE equipment (
  eid INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  specs VARCHAR(500) NOT NULL,
  bay VARCHAR(50) NOT NULL,
  quantity INT NOT NULL,
  cid INT NOT NULL,
  lid INT NOT NULL,
  uid INT NOT NULL,
  FOREIGN KEY (cid) REFERENCES categories(cid),
  FOREIGN KEY (lid) REFERENCES labs(lid),
  FOREIGN KEY (uid) REFERENCES users(uid)
);

CREATE TABLE availability_windows (
  wid INT AUTO_INCREMENT PRIMARY KEY,
  eid INT NOT NULL,
  start_time DATETIME NOT NULL,
  end_time DATETIME NOT NULL,
  FOREIGN KEY (eid) REFERENCES equipment(eid)
);

-- status is reserved, active, returned or cancelled
CREATE TABLE loans (
  loan_id INT AUTO_INCREMENT PRIMARY KEY,
  eid INT NOT NULL,
  uid INT NOT NULL,
  start_time DATETIME NOT NULL,
  end_time DATETIME NOT NULL,
  status VARCHAR(20) NOT NULL DEFAULT 'reserved',
  FOREIGN KEY (eid) REFERENCES equipment(eid),
  FOREIGN KEY (uid) REFERENCES users(uid)
);

INSERT INTO categories (name) VALUES ('Electronics'), ('Robotics'), ('Fabrication'), ('Media');
INSERT INTO labs (name, capacity) VALUES ('Electronics Lab', 40), ('Robotics Lab', 20), ('Maker Space', 30), ('Media Studio', 25);
