class EvaluationContext
  attr_reader :user_id, :group_id, :region

  def initialize(user_id: nil, group_id: nil, region: nil)
    @user_id = user_id
    @group_id = group_id
    @region = region
  end
end
