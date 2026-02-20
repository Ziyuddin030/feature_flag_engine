class FeatureFlagEvaluator
  def initialize(feature_repository:, override_repository:)
    @feature_repository = feature_repository
    @override_repository = override_repository
  end

  def enabled?(key:, context:)
    feature = @feature_repository.find_by_key(key)
    raise FeatureNotFoundError, "Feature #{key} not found" unless feature

    # 1️⃣ User override
    if context.user_id
      override = @override_repository.find(feature.id, :user, context.user_id)
      return override.enabled if override
    end

    # 2️⃣ Group override
    if context.group_id
      override = @override_repository.find(feature.id, :group, context.group_id)
      return override.enabled if override
    end

    # 3️⃣ Region override
    if context.region
      override = @override_repository.find(feature.id, :region, context.region)
      return override.enabled if override
    end

    # 4️⃣ Global default
    feature.enabled
  end
end
