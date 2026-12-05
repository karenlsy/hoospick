-- Draft schema based on milestone 1 tables
-- Double check exact casing/types with SHOW CREATE TABLE on hooeats-db

CREATE TABLE IF NOT EXISTS Account (
    username VARCHAR(50) NOT NULL,
    password VARCHAR(255) NOT NULL,
    displayname VARCHAR(100) NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    middle_name VARCHAR(50) NULL,
    last_name VARCHAR(50) NOT NULL,
    computing_ID VARCHAR(20) NULL,
    business_email VARCHAR(255) NULL,
    PRIMARY KEY (username),
    UNIQUE KEY (computing_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS UVAEmails (
    computing_ID VARCHAR(20) NOT NULL,
    UVA_email VARCHAR(255) NOT NULL,
    PRIMARY KEY (computing_ID),
    UNIQUE KEY (UVA_email),
    FOREIGN KEY (computing_ID) REFERENCES Account(computing_ID) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS AccountPhone (
    username VARCHAR(50) NOT NULL,
    phone_number VARCHAR(20) NOT NULL,
    PRIMARY KEY (username, phone_number),
    FOREIGN KEY (username) REFERENCES Account(username) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS Eatery (
    eatery_ID INT NOT NULL,
    name VARCHAR(150) NOT NULL,
    phone_number VARCHAR(20) NULL,
    hours_of_operation VARCHAR(255) NOT NULL,
    price_level VARCHAR(10) NOT NULL,
    type_of_cuisine VARCHAR(100) NOT NULL,
    distance_from_rotunda DECIMAL(5, 2) NOT NULL,
    street_address VARCHAR(255) NOT NULL,
    city_address VARCHAR(100) NOT NULL,
    zip_address VARCHAR(20) NOT NULL,
    PRIMARY KEY (eatery_ID)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS EateryWaysToOrder (
    eatery_ID INT NOT NULL,
    way_to_order VARCHAR(50) NOT NULL,
    PRIMARY KEY (eatery_ID, way_to_order),
    FOREIGN KEY (eatery_ID) REFERENCES Eatery(eatery_ID) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS MenuItem (
    eatery_ID INT NOT NULL,
    menu_item_ID INT NOT NULL,
    item_name VARCHAR(150) NOT NULL,
    price DECIMAL(8, 2) NOT NULL,
    description TEXT NOT NULL,
    PRIMARY KEY (eatery_ID, menu_item_ID),
    FOREIGN KEY (eatery_ID) REFERENCES Eatery(eatery_ID) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS EateryBestSellers (
    eatery_ID INT NOT NULL,
    menu_item_ID INT NOT NULL,
    PRIMARY KEY (eatery_ID, menu_item_ID),
    FOREIGN KEY (eatery_ID, menu_item_ID) REFERENCES MenuItem(eatery_ID, menu_item_ID) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS Review (
    eatery_ID INT NOT NULL,
    reviewer VARCHAR(50) NOT NULL,
    rating TINYINT NOT NULL,
    comments TEXT NULL,
    anonymity BOOLEAN NOT NULL DEFAULT FALSE,
    date DATE NOT NULL,
    PRIMARY KEY (eatery_ID, reviewer),
    FOREIGN KEY (eatery_ID) REFERENCES Eatery(eatery_ID) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (reviewer) REFERENCES Account(username) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS RecommendedItem (
    eatery_ID INT NOT NULL,
    reviewer VARCHAR(50) NOT NULL,
    menu_item_ID INT NOT NULL,
    PRIMARY KEY (eatery_ID, reviewer, menu_item_ID),
    FOREIGN KEY (eatery_ID, reviewer) REFERENCES Review(eatery_ID, reviewer) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (eatery_ID, menu_item_ID) REFERENCES MenuItem(eatery_ID, menu_item_ID) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS Writes (
    username VARCHAR(50) NOT NULL,
    eatery_ID INT NOT NULL,
    reviewer VARCHAR(50) NOT NULL,
    PRIMARY KEY (username, eatery_ID, reviewer),
    FOREIGN KEY (username) REFERENCES Account(username) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (eatery_ID, reviewer) REFERENCES Review(eatery_ID, reviewer) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS Manages (
    username VARCHAR(50) NOT NULL,
    eatery_ID INT NOT NULL,
    PRIMARY KEY (username, eatery_ID),
    FOREIGN KEY (username) REFERENCES Account(username) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (eatery_ID) REFERENCES Eatery(eatery_ID) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
