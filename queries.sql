--Insert new users (QA, Dev, Internal, External stakeholders)
INSERT INTO "users" ("first_name", "last_name", "title")
VALUES
    ('Spencer', 'Reid', 'QA'),
    ('Aaron', 'Hotchner', 'Dev'),
    ('Derek', 'Morgan', 'QA'),
    ('Jennifer', 'Jareau', 'Dev'),
    ('Penelope', 'Garcia', 'Internal'),
    ('Emily', 'Prentiss', 'QA'),
    ('David', 'Rossi', 'Dev'),
    ('Jason', 'Gideon', 'External'),
    ('Luke', 'Alvez', 'Internal'),
    ('Tara', 'Lewis', 'External');

--Create a new Bug request
INSERT INTO "tickets" ("title", "description", "priority", "ticket_type", "requester_id")
VALUES
    ('Member unable to log in', 'When using the correct email address and password, a member is not able to log in through the app.', 'Highest', 'Bug', 1),
    ('Member cannot change their password', 'When a member is logged in, they are not able to change their password. They are met with an "oops something failed!" message.', 'High', 'Bug', 2),
    ('API is sending decrypted data', 'The member API is sending decrypted member information and storing in AWS. We need to encrypt before sending.', 'Highest', 'Bug', 4),
    ('Language column is mispelled in database', 'The language column found in "admins" needs to be corrected from "langruage" to "language".', 'Low', 'Bug', 9),
    ('Invoice is using PST instead of RST when applicable', 'Invoices are including PST instead of RST, even when RST is required for members', 'High', 'Bug', 10),
    ('Member is not receiving emails from us', 'Please investigate why member #1234 is not receiving any emails from our admin team.', 'Medium', 'Bug', 9),
    ('Submit button is not white-labelled', 'All submit buttons are not being white-labelled. Please correct across all sites.', 'Medium', 'Bug', 6);


-- Create a new Idea request
INSERT INTO "tickets" ("title", "description", "priority", "ticket_type", "requester_id")
VALUES
    ('Upgrade to Node 26.5', 'We should upgrade to Node 26.5 from Node 25', 'Medium', 'Idea', 2),
    ('Add support for Spanish', 'We have many spanish users. We should add support for spanish so they can use our site in the language they are most comfortable in.', 'Medium', 'Idea', 5),
    ('Add support for French', 'We have many french users. We should add support for french so they can use our site in the language they are most comfortable in.', 'Medium', 'Idea', 5),
    ('Add additional accessibility support', 'We should adhere to accessibility standards in our site for members. We should add additional accessibility information to support these users.', 'High', 'Idea', 10),
    ('Redesign Invoices', 'We have had many external complaints about the state of our invoices. We should do an overhaul of this feature to improve the design, add additional information and make it more useful for our admin users.', 'Highest', 'Idea', 1),
    ('Improve ticket requests database', 'We should track additional information in our ticket requests database, including team information, additional statuses like "more info needed" and "closed", and link related tickets together.', 'Low', 'Idea', 3);

--Assign ticket with title 'Submit button is not white-labelled' to QA- Emily Prentiss and switch it to verified
UPDATE "bugs"
SET "assignee_id" = 6, "is_verified" = 1
WHERE "ticket_id" = (
    SELECT "id" FROM "tickets" WHERE "title" = 'Submit button is not white-labelled'
);

--Assign tickets with id #2 & #3 to QA- Derek Morgan and switch it to verified.
UPDATE "bugs"
SET "assignee_id" = 3, "is_verified" = 1
WHERE "ticket_id" = 2 OR "ticket_id" = 3;

--Assign all unverified bugs relating to members to QA- Spencer Reid
UPDATE "bugs"
SET "assignee_id" = 1
WHERE "assignee_id" IS NULL AND "ticket_id" IN (
    SELECT "id" FROM "tickets"
    WHERE "title" LIKE 'Member%'
);

--Assign sprint tickets that start with 'Add' to Dev- Aaron Hotchner for development
UPDATE "sprint"
SET "assignee_id" = 2
WHERE "assignee_id" IS NULL AND "ticket_id" IN (
    SELECT "id" FROM "tickets"
    WHERE "title" LIKE 'Add%'
);

--Assign idea ticket 'Redesign Invoices' and 'Upgrade to Node 26.5' to Dev- Jennifer Jareau for development and mark as completed.
UPDATE "sprint"
SET "assignee_id" = 4, "is_completed" = 1
WHERE "assignee_id" IS NULL AND "ticket_id" IN (
    SELECT "id" FROM "tickets" WHERE "title" IN (
        'Redesign Invoices',
        'Upgrade to Node 26.5'
    )
);

--Assign verified bug ticket with title 'Submit button is not white-labelled' to Dev- David Rossi
UPDATE "sprint"
SET "assignee_id" = 7
WHERE "assignee_id" IS NULL AND "ticket_id" = (
    SELECT "id" FROM "tickets" WHERE "title" = 'Submit button is not white-labelled'
);

--Find all completed requests
SELECT * FROM "completed";

--Find all verified requests
SELECT * FROM "verified";

--Find all to do requests
SELECT * FROM "todo";

--Find the assignee_id with the most verified tickets
SELECT "assignee_id", COUNT("ticket_id") FROM "verified"
GROUP BY "assignee_id"
ORDER BY COUNT("ticket_id") DESC
LIMIT 1;

--Find the assignee_id with the largest amount of completed tickets
SELECT "assignee_id", COUNT("ticket_id") FROM "completed"
WHERE "assignee_id" IS NOT NULL
GROUP BY "assignee_id"
ORDER BY COUNT("ticket_id") DESC
LIMIT 1;

--Find the assignee_id with the most sprint requests assigned but not completed
SELECT "assignee_id", COUNT("ticket_id") FROM "sprint"
WHERE "assignee_id" IS NOT NULL AND is_completed = 0
GROUP BY "assignee_id"
ORDER BY COUNT("ticket_id") DESC
LIMIT 1;
