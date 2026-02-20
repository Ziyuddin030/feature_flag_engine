module Api
  module V1
    class FeaturesController < ApplicationController
      def index
        render json: Feature.all
      end

      def create
        feature = Feature.create!(feature_params)
        render json: feature, status: :created
      end

      def update
        feature = Feature.find(params[:id])
        feature.update!(feature_params)
        render json: feature
      end

      def evaluate
        context = EvaluationContext.new(
          user_id: params[:user_id],
          group_id: params[:group_id],
          region: params[:region]
        )

        evaluator = FeatureFlagEvaluator.new(
          feature_repository: FeatureRepository.new,
          override_repository: OverrideRepository.new
        )

        result = evaluator.enabled?(
          key: params[:key],
          context: context
        )

        render json: { enabled: result }
      end

      private

      def feature_params
        params.require(:feature)
              .permit(:key, :enabled, :description)
      end
    end
  end
end
