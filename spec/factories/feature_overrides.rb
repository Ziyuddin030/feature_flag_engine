FactoryBot.define do
  factory :feature_override do
    feature { nil }
    level { "MyString" }
    subject_id { "MyString" }
    enabled { false }
  end
end
