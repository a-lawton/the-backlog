# The Backlog

By Aliya Lawton

Video overview: https://youtu.be/CmeTGyJJ1Ok

## Scope

The Backlog is a database designed to support ticket requests, both Ideas and Bugs, along with additional information about the ticket assignees, verification status and completion.

In scope:
* Users, including identifying information and title (QA, Dev, External, Internal).
* Tickets, including title, description, priority, ticket type (Bug or Idea), requester, and date of submission.
* Bugs, which includes all bug tickets, verification status, assigned QA, and date of verification.
* Sprint, which includes all idea and verified bug tickets, completed status, assigned Dev, and date of completion.

Out of scope:
* User's department and team relations
* Ticket types and projects that fall outside of Bug or Idea
* Linking related tickets to each other

## Functional Requirements

A user should be able to access all submitted Bug and Idea tickets and find information on the requester and the status of the ticket.

The database does not support user titles outside of QA, Dev, Internal or External in the MVP. Further development can extend these titles and add more nuance to teams and departments.

Additionally, records should not be deleted from the database, as this could disrupt the flow and integrity of the data. Foreign key constraints prevent certain deletions when related records exist, but they do not prevent all deletions.

## Representation

### Entities

The database includes the following entities:

#### Users

The `users` table includes:

* `id`, which specifies the unique ID for the users as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.
* `first_name`, which specifies the user's first name as `TEXT`.
* `last_name`, which specifies the user's last name as `TEXT`.
* `title`, which checks that the user is in one of four groups (QA, Dev, Internal, External) as `TEXT`.

#### Tickets

The `tickets` table includes:

* `id`, which specifies the unique ID for the ticket requests as an `INTEGER`. This column has the `PRIMARY KEY` constraint applied.
* `title`, which specifies the ticket title as `TEXT`. This column cannot be null.
* `description`, which specifies the ticket description as `TEXT`. This column also cannot be null.
* `priority`, which classifies the ticket's priority as `TEXT`. It can only be one of these 5 options: Lowest, Low, Medium, High, Highest.
* `ticket_type`, which outlines the ticket type and can only be a Bug or Idea request as `TEXT`.
* `requester_id`, which stores the ID of the requesting user as an `INTEGER`. It has a `FOREIGN KEY` constraint which references the `id` column in the `users` table and cannot be null.
* `submission_date`, which specifies the timestamp of when the request was submitted. It will default as the current timestamp and cannot be null.

#### Bugs

The `bugs` table includes:
* `ticket_id`, which stores the ID for the ticket as an `INTEGER` and has a `FOREIGN KEY` constraint that references the `id` column in the `tickets` table.
* `is_verified`, which stores the verification status as a boolean value of either 0 or 1 as an `INTEGER`. It cannot be null and will default as 0 (not verified).
* `assignee_id`, which specifies the ID of the user assigned to verify the ticket as an `INTEGER`. It will default as null and has a `FOREIGN KEY` constraint that references the `id` column in `users`.
* `verified_date`, which stores the verification date as `NUMERIC` and will default as null.

#### Sprint

The `sprint` table includes:
* `ticket_id`, which stores the ID for the ticket as an `INTEGER` and has a `FOREIGN KEY` constraint that references the `id` column in the `tickets` table.
* `is_completed` which stores the status of ticket completion as a boolean value of either 0 or 1 as an `INTEGER`. It cannot be null and will default as 0 (not completed).
* `assignee_id`, which specifies the ID of the user assigned to develop the ticket as an `INTEGER`. It will default as null and has a `FOREIGN KEY` constraint that references the `id` column in `users`.
* `completed_date` which stores the date the ticket was completed as `NUMERIC` and will default as null.

* I used Integers for primary keys, foreign keys, and for fields that required boolean values such as is_verified or is_completed(0 for false, 1 for true). I used Text for names, titles, descriptions, etc for the cases where I wanted more context or information to be able to be stored.
* I applied constraints to ensure that records are uniquely identified (primary keys) and to connect records between tables (foreign keys). I used NOT NULL to ensure that required fields aren't null and CHECK to ensure they contain expected values. Default values were used in cases where the user may not know what value to populate or we want to populate a certain value unless explicitly told otherwise.

### Relationships

The below entity relationship diagram describes the relationships among the entities in the database.
![Entity Relationship Diagram](EntityRelationshipDiagram.png)

* A user can submit zero to many tickets. A user might not have submitted a ticket yet, or they may submit multiple tickets over time. Each ticket is submitted by only one user and each ticket must have the requester_id referencing a user in the users table.

* A ticket can have zero or one associated bug record. When a ticket is created with the type of 'Bug', a trigger automatically creates a record in the bugs table. Tickets of type Idea do not receive a bug record. Each bug record is associated with only one ticket.

* A ticket can have zero or one associated sprint record. When a ticket with a type of 'Idea' is created, a trigger automatically creates a record in the sprint table. When a bug ticket is verified, a sprint record is created. Each sprint record is associated with only one ticket. A verified bug has records in both the bugs and sprint tables.

* A user can be assigned to zero to many bug records. A user may not have been assigned any bugs, or they may be responsible for verifying multiple bugs. Each bug record can have zero or one assigned user because assignee_id is optional and defaults to NULL. If a user is assigned, the assignee_id must reference an existing user in the users table.

* A user can be assigned to zero or many sprint records. A user may not have any development work assigned, or they may be assigned multiple tickets. Each sprint record can have zero or one assigned user because the assignee_id field defaults to NULL. If a user is assigned, the assignee_id must reference an existing user in the users table.

## Optimizations

I created six indexes on the following columns that I believed would be commonly used to gather useful information in the database.

* is_verified in the Bugs table to help queries that want to know more about the verification status (e.g. finding bugs that need to be verified).
* is_completed in the Sprint table to support queries that want to use the completion status, such as running a report on outstanding dev work.
* requester_id in the Tickets table to help retrieve tickets submitted by a certain user.
* ticket_type in the Tickets table to support queries that filter tickets based on type (Bug or Idea)
* assignee_id in the Bugs table to assist queries that want to search by the user (usually QA, but not enforced) who is assigned to verify the bug ticket
* assignee_id in the Sprint table to support queries that want to search by the user (usually Dev) who is assigned to develop the ticket.

## Limitations

* My database design doesn't represent tickets moving statuses outside of the happy path very well (for example, a bug ticket from verified to no longer verified). The current design uses separate tables for bug verification and sprint work, with boolean (Integer 0,1) fields to track if they are verified or completed yet. This works for the simple workflow of ticket submissions to development to deployment but doesn't support other statuses like More Info Needed, Closed, or Blocked. Attempting to move a ticket from Verified to Pending again leaves some bad, unintended data due to the automatic trigger that adds the ticket to the sprint once it's verified. If a bug ticket is set back to is_verified = 0 and then is re-verified (is_verified = 1), this could cause a primary key conflict when the trigger tries to insert that bug ticket into the sprint for a second time.

* Ticket statuses could be handled in one sprint table to support more statuses and information and to minimize unnecessary data duplication. I could utilize a Bug/Idea view instead. Another future improvement could be to have a journey record to track a ticket's status changes, who changed it and, optionally, why. This would significantly improve the visibility of a ticket's journey.

* The database doesn't enforce role-specific responsibilities, such as a QA only being able to be assigned to a bug ticket, or a Dev only being able to be assigned to a ticket in the sprint. This provides flexibility which is why it was the design choice but it could also allow bad data or assignments that shouldn't be occurring (Dev verifying a bug ticket).
