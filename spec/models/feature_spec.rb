require 'rails_helper'

RSpec.describe Feature, type: :model do
  it "is valid with valid attributes" do
    feature = Feature.new(key: "test_feature", enabled: true)
    expect(feature).to be_valid
  end

  it "requires unique key" do
    Feature.create!(key: "duplicate", enabled: true)
    duplicate = Feature.new(key: "duplicate", enabled: false)
    expect(duplicate).not_to be_valid
  end
end
