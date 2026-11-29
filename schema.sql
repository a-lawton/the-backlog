-- Users (requesters or assignees)
CREATE TABLE "users" (
    "id" INTEGER,
    "first_name" TEXT NOT NULL,
    "last_name" TEXT NOT NULL,
    "title" TEXT NOT NULL CHECK("title" IN ('QA', 'Dev', 'Internal', 'External')),
    PRIMARY KEY("id")
);

-- Ticket requests
CREATE TABLE "tickets" (
    "id" INTEGER,
    "title" TEXT NOT NULL,
    "description" TEXT NOT NULL,
    "priority" TEXT NOT NULL CHECK("priority" IN ('Lowest', 'Low', 'Medium', 'High', 'Highest')),
    "ticket_type" TEXT NOT NULL CHECK("ticket_type" IN ('Bug', 'Idea')),
    "requester_id" INTEGER NOT NULL,
    "submission_date" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY("id"),
    FOREIGN KEY("requester_id") REFERENCES "users"("id")
);

-- Bug ticket submissions to be verified by QA
CREATE TABLE "bugs" (
    "ticket_id" INTEGER PRIMARY KEY,
    "is_verified" INTEGER NOT NULL CHECK("is_verified" IN (0,1)) DEFAULT 0,
    "assignee_id" INTEGER DEFAULT NULL,
    "verified_date" NUMERIC DEFAULT NULL,
    FOREIGN KEY("ticket_id") REFERENCES "tickets"("id"),
    FOREIGN KEY("assignee_id") REFERENCES "users"("id")
);

-- Sprint for verified bugs and submitted idea requests to be completed by Dev
CREATE TABLE "sprint" (
    "ticket_id" INTEGER PRIMARY KEY,
    "is_completed" INTEGER NOT NULL CHECK("is_completed" IN (0,1)) DEFAULT 0,
    "assignee_id" INTEGER DEFAULT NULL,
    "completed_date" NUMERIC DEFAULT NULL,
    FOREIGN KEY("ticket_id") REFERENCES "tickets"("id"),
    FOREIGN KEY("assignee_id") REFERENCES "users"("id")
);

--Automatically add record in bugs table when a ticket with type Bug is added to tickets
CREATE TRIGGER "bug_request"
AFTER INSERT ON "tickets"
WHEN NEW."ticket_type" = 'Bug'
BEGIN
    INSERT INTO "bugs" ("ticket_id")
    VALUES (NEW."id");
END;

--Automatically add record in sprint table when ticket with type = idea is added to tickets
CREATE TRIGGER "idea_request"
AFTER INSERT ON "tickets"
WHEN NEW."ticket_type" = 'Idea'
BEGIN
    INSERT INTO "sprint" ("ticket_id")
    VALUES (NEW."id");
END;

--Automatically add verified_date when bug ticket is set to 1 for is_verified and move to sprint table for dev work.
CREATE TRIGGER "add_verified_date"
AFTER UPDATE ON "bugs"
WHEN NEW."is_verified" = 1 AND OLD."is_verified" = 0
BEGIN
    UPDATE "bugs"
    SET "verified_date" = CURRENT_TIMESTAMP
    WHERE "ticket_id" = NEW."ticket_id";

    INSERT INTO "sprint" ("ticket_id")
    VALUES (NEW."ticket_id");
END;

--Automatically add completed_date when sprint ticket is set to 1 for is_completed
CREATE TRIGGER "add_completed_date"
AFTER UPDATE ON "sprint"
WHEN NEW."is_completed" = 1 AND OLD."is_completed" = 0
BEGIN
    UPDATE "sprint"
    SET "completed_date" = CURRENT_TIMESTAMP
    WHERE "ticket_id" = NEW."ticket_id";
END;

--Indexes
CREATE INDEX "is_verified_index" ON "bugs"("is_verified");
CREATE INDEX "is_completed_index" ON "sprint"("is_completed");
CREATE INDEX "ticket_requester_index" ON "tickets"("requester_id");
CREATE INDEX "ticket_type_index" ON "tickets"("ticket_type");
CREATE INDEX "bug_assignee_index" ON "bugs"("assignee_id");
CREATE INDEX "idea_assignee_index" ON "sprint"("assignee_id");

--View of completed tickets
CREATE VIEW "completed" AS
SELECT "sprint"."ticket_id", "tickets"."requester_id", "sprint"."assignee_id", "tickets"."submission_date", "sprint" ."completed_date" FROM "sprint"
INNER JOIN "tickets" ON "sprint"."ticket_id" = "tickets"."id"
WHERE "sprint"."is_completed" = 1;

--View of verified tickets
CREATE VIEW "verified" AS
SELECT "bugs"."ticket_id", "tickets"."requester_id", "bugs"."assignee_id", "tickets"."submission_date", "bugs" ."verified_date" FROM "bugs"
INNER JOIN "tickets" ON "bugs"."ticket_id" = "tickets"."id"
WHERE "bugs"."is_verified" = 1;

--View of remainder of work (todo from bugs and sprint backlog)
CREATE VIEW "todo" AS
SELECT "tickets"."id", "tickets"."ticket_type", "tickets"."requester_id", "bugs"."assignee_id", "tickets"."submission_date" FROM "tickets"
INNER JOIN "bugs" ON "tickets"."id" = "bugs"."ticket_id"
WHERE "bugs"."is_verified" = 0
UNION ALL
SELECT "tickets"."id", "tickets"."ticket_type", "tickets"."requester_id", "sprint"."assignee_id", "tickets"."submission_date" FROM "tickets"
INNER JOIN "sprint" ON "tickets"."id" = "sprint"."ticket_id"
WHERE "sprint"."is_completed" = 0;
