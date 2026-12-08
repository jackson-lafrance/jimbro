class MemberDashboardSummary < ApplicationRecord
  self.primary_key = :member_id

  def readonly?
    true
  end
end
