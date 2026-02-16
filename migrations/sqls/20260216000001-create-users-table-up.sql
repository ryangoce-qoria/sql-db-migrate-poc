-- Create Users table
CREATE TABLE Users (
    Id INT PRIMARY KEY IDENTITY(1,1),
    Username NVARCHAR(100) NOT NULL UNIQUE,
    Email NVARCHAR(255) NOT NULL UNIQUE,
    FirstName NVARCHAR(100),
    LastName NVARCHAR(100),
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);

-- Create index on Email
CREATE INDEX IX_Users_Email ON Users(Email);

-- Create index on Username
CREATE INDEX IX_Users_Username ON Users(Username);

-- Insert sample data
INSERT INTO Users (Username, Email, FirstName, LastName) VALUES
('john.doe', 'john.doe@example.com', 'John', 'Doe'),
('jane.smith', 'jane.smith@example.com', 'Jane', 'Smith'),
('bob.wilson', 'bob.wilson@example.com', 'Bob', 'Wilson');
