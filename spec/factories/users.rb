FactoryBot.define do
  factory :user do
    sequence(:email_address) { |n| "user#{n}@example.com" }
    password { "password123" }
    password_confirmation { "password123" }
    user_type { :member }

    trait :librarian do
      user_type { :librarian }
    end

    trait :admin do
      user_type { :admin }
    end

    trait :member do
      user_type { :member }
    end
  end
end
