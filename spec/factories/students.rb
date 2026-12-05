FactoryBot.define do
  factory :student do
    name_student { "Claudinei Carvalho" }
    sequence(:cpf_student) { |n| format("%011d", n) }
    phone { "11988887777" }
    birth_date { Date.new(1990, 1, 1) }
    status { true }
    association :plan
  end
end
