CREATE TABLE IF NOT EXISTS inventory 
    (item_id INTEGER PRIMARY KEY,
    stock INTEGER NOT NULL);

INSERT INTO inventory (item_id, stock)
VALUES
    (1, 10),
    (2, 20);
