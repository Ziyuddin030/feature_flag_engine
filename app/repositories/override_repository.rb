class OverrideRepository
  def find(feature_id, level, subject_id)
    FeatureOverride.find_by(
      feature_id: feature_id,
      level: level.to_s,
      subject_id: subject_id
    )
  end
end
