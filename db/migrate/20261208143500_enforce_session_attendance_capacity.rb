class EnforceSessionAttendanceCapacity < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      CREATE FUNCTION enforce_session_attendance_capacity()
      RETURNS trigger
      LANGUAGE plpgsql
      AS $$
      DECLARE
        session_capacity integer;
      BEGIN
        SELECT capacity INTO session_capacity
        FROM sessions
        WHERE id = NEW.session_id
        FOR UPDATE;

        IF NOT FOUND THEN
          RETURN NEW;
        END IF;

        IF (
          SELECT COUNT(*)
          FROM session_attendances
          WHERE session_id = NEW.session_id AND id <> NEW.id
        ) >= session_capacity THEN
          RAISE EXCEPTION 'Session % is full', NEW.session_id
            USING ERRCODE = '23514', CONSTRAINT = 'session_attendances_capacity';
        END IF;

        RETURN NEW;
      END;
      $$;

      CREATE TRIGGER session_attendances_capacity
      BEFORE INSERT OR UPDATE OF session_id ON session_attendances
      FOR EACH ROW EXECUTE FUNCTION enforce_session_attendance_capacity();
    SQL
  end

  def down
    execute "DROP TRIGGER session_attendances_capacity ON session_attendances"
    execute "DROP FUNCTION enforce_session_attendance_capacity()"
  end
end
