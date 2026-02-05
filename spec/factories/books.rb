FactoryBot.define do
  factory :book do
    sequence(:isbn) { |n| "978#{format('%010d', n)}" }
    title { "Clean Code" }
    author { "Robert C. Martin" }
    genre { "Programming" }
    total_copies { 3 }

    trait :with_multiple_copies do
      total_copies { 10 }
    end

    trait :single_copy do
      total_copies { 1 }
    end
  end
end
