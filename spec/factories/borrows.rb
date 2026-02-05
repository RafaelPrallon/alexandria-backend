FactoryBot.define do
  factory :borrow do
    association :user
    association :book
    due_date { Date.today + 7.days }

    trait :overdue do
      due_date { Date.today - 1.day }
    end

    trait :returned do
      return_date { Date.today }
    end

    trait :due_today do
      due_date { Date.today }
    end

    trait :due_in_future do
      due_date { Date.today + 14.days }
    end
  end
end
