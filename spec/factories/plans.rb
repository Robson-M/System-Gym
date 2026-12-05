FactoryBot.define do
  factory :plan do
    active { true }
    duration_days { 30 }
    sequence(:name_plan) { |n| "Plano #{n}" }
    price { 100 }
  end
end
