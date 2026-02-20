# frozen_string_literal: true

require "rails_helper"

RSpec.describe "Api::V1::Features", type: :request do
  describe "GET /api/v1/features" do
    it "returns all features" do
      f1 = create(:feature, key: "ff1", enabled: true)
      f2 = create(:feature, key: "ff2", enabled: false)

      get api_v1_features_path

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json.size).to eq(2)
      keys = json.map { |h| h["key"] }.sort
      expect(keys).to eq(%w[ff1 ff2])
    end

    it "returns empty array when no features" do
      get api_v1_features_path

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq([])
    end
  end

  describe "POST /api/v1/features" do
    it "creates a feature and returns 201" do
      post api_v1_features_path, params: {
        feature: { key: "new_ff", enabled: true, description: "A feature" }
      }, as: :json

      expect(response).to have_http_status(:created)
      json = response.parsed_body
      expect(json["key"]).to eq("new_ff")
      expect(json["enabled"]).to eq(true)
      expect(json["description"]).to eq("A feature")
      expect(Feature.find_by(key: "new_ff")).to be_present
    end

    it "returns 422 when feature is invalid" do
      create(:feature, key: "taken")
      post api_v1_features_path, params: {
        feature: { key: "taken", enabled: true }
      }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end

    it "returns 400 when feature params are missing" do
      post api_v1_features_path, params: {}, as: :json

      expect(response).to have_http_status(:bad_request)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end
  end

  describe "PATCH/PUT /api/v1/features/:id" do
    it "updates a feature and returns 200" do
      feature = create(:feature, key: "old_key", enabled: false)

      patch api_v1_feature_path(feature), params: {
        feature: { key: "old_key", enabled: true, description: "Updated" }
      }, as: :json

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["enabled"]).to eq(true)
      expect(json["description"]).to eq("Updated")
      expect(feature.reload.enabled).to eq(true)
    end

    it "returns 404 when feature does not exist" do
      patch api_v1_feature_path(id: 999_999), params: {
        feature: { key: "x", enabled: true }
      }, as: :json

      expect(response).to have_http_status(:not_found)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end

    it "returns 422 when update is invalid" do
      feature = create(:feature, key: "ff_a", enabled: true)
      create(:feature, key: "ff_b")

      patch api_v1_feature_path(feature), params: {
        feature: { key: "ff_b", enabled: false }
      }, as: :json

      expect(response).to have_http_status(:unprocessable_content)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end

    it "returns 400 when feature params are missing" do
      feature = create(:feature, key: "ff")

      patch api_v1_feature_path(feature), params: {}, as: :json

      expect(response).to have_http_status(:bad_request)
      json = response.parsed_body
      expect(json["error"]).to be_present
    end
  end

  describe "POST /api/v1/feature_flags/evaluate" do
    it "returns enabled: true when feature is globally enabled and no overrides" do
      create(:feature, key: "global_on", enabled: true)

      post "/api/v1/feature_flags/evaluate", params: { key: "global_on" }, as: :json

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["enabled"]).to eq(true)
    end

    it "returns enabled: false when feature is globally disabled" do
      create(:feature, key: "global_off", enabled: false)

      post "/api/v1/feature_flags/evaluate", params: { key: "global_off" }, as: :json

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["enabled"]).to eq(false)
    end

    it "returns enabled according to user override when user_id given" do
      feature = create(:feature, key: "with_override", enabled: false)
      feature.feature_overrides.create!(
        level: "user", subject_id: "u1", enabled: true
      )

      post "/api/v1/feature_flags/evaluate",
           params: { key: "with_override", user_id: "u1" }, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["enabled"]).to eq(true)
    end

    it "returns enabled according to group override when group_id given" do
      feature = create(:feature, key: "group_ff", enabled: false)
      feature.feature_overrides.create!(
        level: "group", subject_id: "g1", enabled: true
      )

      post "/api/v1/feature_flags/evaluate",
           params: { key: "group_ff", group_id: "g1" }, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["enabled"]).to eq(true)
    end

    it "returns enabled according to region override when region given" do
      feature = create(:feature, key: "region_ff", enabled: false)
      feature.feature_overrides.create!(
        level: "region", subject_id: "eu", enabled: true
      )

      post "/api/v1/feature_flags/evaluate",
           params: { key: "region_ff", region: "eu" }, as: :json

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["enabled"]).to eq(true)
    end

    it "returns 404 when feature key does not exist" do
      post "/api/v1/feature_flags/evaluate", params: { key: "nonexistent" }, as: :json

      expect(response).to have_http_status(:not_found)
      json = response.parsed_body
      expect(json["error"]).to include("nonexistent")
    end
  end
end
