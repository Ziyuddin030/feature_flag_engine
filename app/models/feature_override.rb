class FeatureOverride < ApplicationRecord
  LEVELS = %w[user group region].freeze

  belongs_to :feature

  validates :level, presence: true, inclusion: { in: LEVELS }
  validates :subject_id, presence: true
  validates :enabled, inclusion: { in: [ true, false ] }

  validates :subject_id,
            uniqueness: { scope: [ :feature_id, :level ] }
end
