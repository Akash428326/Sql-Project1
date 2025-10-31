/*
  # Event Planner Database Schema - PL/SQL Version

  ## Overview
  This file contains the complete database structure for the Event Planner application
  using PL/SQL (adapted for PostgreSQL/PL/pgSQL).

  ## 1. Tables
    - `events`
      - `event_id` (integer, primary key, auto-incrementing)
      - `event_name` (text, required) - Name of the event
      - `event_date` (date, required) - Date when the event occurs
      - `status` (text, required) - Event status: 'Pending' or 'Completed'
      - `created_at` (timestamptz) - Timestamp when event was created

  ## 2. Sequences
    - `event_seq` - Sequence for generating unique event IDs

  ## 3. Stored Procedures
    - `add_event(p_name, p_date, p_status)` - Inserts a new event into the events table
    - `get_upcoming_events()` - Returns all events ordered by date

  ## 4. Security
    - Row Level Security (RLS) enabled
    - Public access policies for demo purposes

  ## Usage Example:
    -- Add a new event
    SELECT add_event('Conference', '2025-11-15', 'Pending');

    -- Get all events
    SELECT * FROM get_upcoming_events();

    -- Query events directly
    SELECT * FROM events ORDER BY event_date;
*/

-- =============================================
-- 1. CREATE TABLE
-- =============================================
CREATE TABLE IF NOT EXISTS events (
  event_id INTEGER PRIMARY KEY,
  event_name TEXT NOT NULL,
  event_date DATE NOT NULL,
  status TEXT NOT NULL CHECK (status IN ('Pending', 'Completed')),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- =============================================
-- 2. CREATE SEQUENCE
-- =============================================
CREATE SEQUENCE IF NOT EXISTS event_seq START WITH 1 INCREMENT BY 1;

-- =============================================
-- 3. CREATE STORED PROCEDURE TO ADD EVENT
-- =============================================
CREATE OR REPLACE FUNCTION add_event(
  p_name TEXT,
  p_date DATE,
  p_status TEXT
)
RETURNS void
LANGUAGE plpgsql
AS $$
BEGIN
  -- Insert new event with next sequence value
  INSERT INTO events (event_id, event_name, event_date, status)
  VALUES (nextval('event_seq'), p_name, p_date, p_status);

  -- Optional: Could add logging or validation here
  RAISE NOTICE 'Event "%" added successfully with date %', p_name, p_date;
END;
$$;

-- =============================================
-- 4. CREATE FUNCTION TO GET UPCOMING EVENTS
-- =============================================
CREATE OR REPLACE FUNCTION get_upcoming_events()
RETURNS TABLE (
  event_id INTEGER,
  event_name TEXT,
  event_date DATE,
  status TEXT,
  created_at TIMESTAMPTZ
)
LANGUAGE plpgsql
AS $$
BEGIN
  -- Return all events ordered by date (upcoming first)
  RETURN QUERY
  SELECT e.event_id, e.event_name, e.event_date, e.status, e.created_at
  FROM events e
  ORDER BY e.event_date ASC, e.created_at DESC;
END;
$$;

-- =============================================
-- 5. ENABLE ROW LEVEL SECURITY
-- =============================================
ALTER TABLE events ENABLE ROW LEVEL SECURITY;

-- =============================================
-- 6. CREATE RLS POLICIES
-- =============================================

-- Policy for SELECT (viewing events)
CREATE POLICY "Anyone can view events"
  ON events
  FOR SELECT
  TO anon, authenticated
  USING (true);

-- Policy for INSERT (adding events)
CREATE POLICY "Anyone can add events"
  ON events
  FOR INSERT
  TO anon, authenticated
  WITH CHECK (true);

-- Policy for UPDATE (modifying events)
CREATE POLICY "Anyone can update events"
  ON events
  FOR UPDATE
  TO anon, authenticated
  USING (true)
  WITH CHECK (true);

-- Policy for DELETE (removing events)
CREATE POLICY "Anyone can delete events"
  ON events
  FOR DELETE
  TO anon, authenticated
  USING (true);

-- =============================================
-- 7. INSERT SAMPLE DATA
-- =============================================
INSERT INTO events (event_id, event_name, event_date, status)
SELECT nextval('event_seq'), 'Team Meeting', CURRENT_DATE + 3, 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM events WHERE event_name = 'Team Meeting');

INSERT INTO events (event_id, event_name, event_date, status)
SELECT nextval('event_seq'), 'Project Deadline', CURRENT_DATE + 7, 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM events WHERE event_name = 'Project Deadline');

INSERT INTO events (event_id, event_name, event_date, status)
SELECT nextval('event_seq'), 'Client Presentation', CURRENT_DATE + 10, 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM events WHERE event_name = 'Client Presentation');

INSERT INTO events (event_id, event_name, event_date, status)
SELECT nextval('event_seq'), 'Birthday Party', CURRENT_DATE + 15, 'Pending'
WHERE NOT EXISTS (SELECT 1 FROM events WHERE event_name = 'Birthday Party');

INSERT INTO events (event_id, event_name, event_date, status)
SELECT nextval('event_seq'), 'Quarterly Review', CURRENT_DATE - 5, 'Completed'
WHERE NOT EXISTS (SELECT 1 FROM events WHERE event_name = 'Quarterly Review');

-- =============================================
-- 8. ADDITIONAL HELPER QUERIES
-- =============================================

-- Query to get only pending events
-- SELECT * FROM events WHERE status = 'Pending' ORDER BY event_date;

-- Query to get only completed events
-- SELECT * FROM events WHERE status = 'Completed' ORDER BY event_date DESC;

-- Query to count events by status
-- SELECT status, COUNT(*) as count FROM events GROUP BY status;

-- Query to get events for current month
-- SELECT * FROM events
-- WHERE EXTRACT(MONTH FROM event_date) = EXTRACT(MONTH FROM CURRENT_DATE)
-- AND EXTRACT(YEAR FROM event_date) = EXTRACT(YEAR FROM CURRENT_DATE);
