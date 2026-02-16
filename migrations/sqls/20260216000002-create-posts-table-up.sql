-- Create Posts table
CREATE TABLE Posts (
    Id INT PRIMARY KEY IDENTITY(1,1),
    UserId INT NOT NULL,
    Title NVARCHAR(255) NOT NULL,
    Content NVARCHAR(MAX),
    Status NVARCHAR(20) DEFAULT 'draft',
    CreatedAt DATETIME2 DEFAULT GETDATE(),
    UpdatedAt DATETIME2 DEFAULT GETDATE(),
    PublishedAt DATETIME2,
    CONSTRAINT FK_Posts_Users FOREIGN KEY (UserId) REFERENCES Users(Id) ON DELETE CASCADE
);

-- Create index on UserId
CREATE INDEX IX_Posts_UserId ON Posts(UserId);

-- Create index on Status
CREATE INDEX IX_Posts_Status ON Posts(Status);

-- Insert sample data
INSERT INTO Posts (UserId, Title, Content, Status, PublishedAt) VALUES
(1, 'My First Blog Post', 'This is the content of my first blog post. It contains interesting information.', 'published', GETDATE()),
(1, 'Another Great Post', 'More content here about various topics.', 'published', GETDATE()),
(2, 'Draft Post', 'This post is still being written...', 'draft', NULL),
(3, 'Technical Tutorial', 'Step-by-step guide on how to do something technical.', 'published', GETDATE());
