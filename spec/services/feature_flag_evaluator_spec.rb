require 'rails_helper'

RSpec.describe FeatureFlagEvaluator do
  let!(:feature) { Feature.create!(key: "new_feature", enabled: false) }

  subject do
    described_class.new(
      feature_repository: FeatureRepository.new,
      override_repository: OverrideRepository.new
    )
  end

  describe "#enabled?" do
    it "returns global default when no overrides exist" do
      context = EvaluationContext.new

      expect(
        subject.enabled?(key: "new_feature", context: context)
      ).to eq(false)
    end

    it "raises FeatureNotFoundError when feature does not exist" do
      context = EvaluationContext.new

      expect {
        subject.enabled?(key: "unknown_feature", context: context)
      }.to raise_error(FeatureNotFoundError)
    end
  end
end
