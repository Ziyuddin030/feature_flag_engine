module Api
  module V1
    class FeatureOverridesController < ApplicationController
      def create
        feature = Feature.find(params[:feature_id])

        override = feature.feature_overrides.create!(override_params)

        render json: override, status: :created
      end

      def destroy
        override = FeatureOverride.find(params[:id])
        override.destroy

        head :no_content
      end

      private

      def override_params
        params.require(:feature_override)
              .permit(:level, :subject_id, :enabled)
      end
    end
  end
end
