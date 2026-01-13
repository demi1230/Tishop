class ProductSpecification < ApplicationRecord
  belongs_to :product
  belongs_to :category_attribute

  validates :value, presence: true
end
