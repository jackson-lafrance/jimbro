class CreateMemberDashboardSummaries < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      CREATE VIEW member_dashboard_summaries AS
      SELECT
        members.id AS member_id,
        COUNT(sessions.id) FILTER (
          WHERE sessions.genre = 'group'
            AND sessions.ends_at <= (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')
        ) AS past_group_classes,
        COUNT(sessions.id) FILTER (
          WHERE sessions.starts_at >= (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')
        ) AS upcoming_sessions
      FROM members
      LEFT JOIN session_attendances ON session_attendances.member_id = members.id
      LEFT JOIN sessions ON sessions.id = session_attendances.session_id
      GROUP BY members.id;
    SQL
  end

  def down
    execute "DROP VIEW member_dashboard_summaries"
  end
end
