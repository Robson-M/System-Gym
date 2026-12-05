FactoryBot.define do
  factory :user do
    sequence(:cpf) { |n| format("%011d", n) }
    password { "12345678" }
    password_confirmation { "12345678" }
    name_user { "Robson Mesquita Dos Santos" }
    phone_user { "00000000000" }
  end
end
