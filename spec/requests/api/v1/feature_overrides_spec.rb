# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::FeatureOverrides", type: :request do
  describe "POST /api/v1/feature_overrides" do
    it "creates an override and returns 201" do
      feature = create(:feature, key: "ff1")

      post api_v1_feature_overrides_path, params: {
        feature_id: feature.id,
        feature_override: { level: "user", subject_id: "u1", enabled: true }
      }, as: :json

      expect(response).to have_http_status(:created)
      json = response.parsed_body
      expect(json["level"]).to eq("user")
      expect(json["subject_id"]).to eq("u1")
      expect(json["enabled"]).to eq(true)
      expect(feature.feature_overrides.count).to eq(1)
    end

    it "returns 404 when feature does not exist" do
      post api_v1_feature_overrides_path, params: {
        feature_id: 999_999,
        feature_override: { level: "user", subject_id: "u1", enabled: true }
      }, as: :json

      expect(response).to have_http_status(:not_found)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end

    it "returns 422 when override is invalid" do
      feature = create(:feature, key: "ff1")
      feature.feature_overrides.create!(
        level: "user", subject_id: "u1", enabled: false
      )

      post api_v1_feature_overrides_path, params: {
        feature_id: feature.id,
        feature_override: { level: "user", subject_id: "u1", enabled: true }
      }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end

    it "returns 400 or 422 when feature_override params are missing or invalid" do
      feature = create(:feature, key: "ff1")

      post api_v1_feature_overrides_path, params: { feature_id: feature.id }, as: :json

      expect(response).to have_http_status(:bad_request).or have_http_status(:unprocessable_content)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end
  end

  describe "DELETE /api/v1/feature_overrides/:id" do
    it "destroys the override and returns 204" do
      feature = create(:feature, key: "ff1")
      override = feature.feature_overrides.create!(
        level: "user", subject_id: "u1", enabled: true
      )

      delete api_v1_feature_override_path(override)

      expect(response).to have_http_status(:no_content)
      expect(response.body).to be_blank
      expect(FeatureOverride.find_by(id: override.id)).to be_nil
    end

    it "returns 404 when override does not exist" do
      delete api_v1_feature_override_path(id: 999_999)

      expect(response).to have_http_status(:not_found)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end
  end
end
