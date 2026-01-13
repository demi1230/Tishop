class CategoryAttribute < ApplicationRecord
  belongs_to :category
  has_many :product_specifications, dependent: :destroy

  validates :name, presence: true
  validates :is_required, inclusion: { in: [true, false] }
end
