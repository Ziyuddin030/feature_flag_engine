require 'rails_helper'

RSpec.describe FeatureOverride, type: :model do
  let(:feature) { Feature.create!(key: "test", enabled: false) }

  it "is valid with valid level" do
    override = feature.feature_overrides.new(
      level: "user",
      subject_id: "1",
      enabled: true
    )
    expect(override).to be_valid
  end

  it "rejects invalid level" do
    override = feature.feature_overrides.new(
      level: "invalid",
      subject_id: "1",
      enabled: true
    )
    expect(override).not_to be_valid
  end
end
