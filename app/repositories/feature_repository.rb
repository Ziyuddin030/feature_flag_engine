class FeatureRepository
  def find_by_key(key)
    Feature.find_by(key: key)
  end
end
